import Combine
import Foundation

struct AnnotationThreadViewData: Identifiable {
    let id: String
    let annotation: AnnotationEntity
    let replies: [AnnotationReplyEntity]
}

@MainActor
final class AnnotationViewModel: ObservableObject {
    @Published private(set) var threads: [AnnotationThreadViewData] = []
    @Published var replyDraftText: String = ""
    @Published var replyTargetAnnotationId: String?
    @Published var errorMessage: String?

    private let userRepository: any UserRepository
    private let relationRepository: any RelationRepository
    private let annotationRepository: any AnnotationRepository
    private let timelineRepository: any TimelineRepository
    private let notificationRepository: any NotificationRepository

    init(
        userRepository: any UserRepository,
        relationRepository: any RelationRepository,
        annotationRepository: any AnnotationRepository,
        timelineRepository: any TimelineRepository,
        notificationRepository: any NotificationRepository
    ) {
        self.userRepository = userRepository
        self.relationRepository = relationRepository
        self.annotationRepository = annotationRepository
        self.timelineRepository = timelineRepository
        self.notificationRepository = notificationRepository
    }

    func load(context: ParagraphContext) {
        do {
            let annotations = try annotationRepository.fetchAnnotations(paragraphId: context.paragraphId, includeDeleted: false)
            threads = try annotations.map { annotation in
                let replies = try annotationRepository.fetchReplies(annotationId: annotation.id, includeDeleted: false)
                if annotation.sharedBookId != nil {
                    try? annotationRepository.markAnnotationAsRead(id: annotation.id)
                }
                return AnnotationThreadViewData(id: annotation.id, annotation: annotation, replies: replies)
            }
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func createHighlight(context: ParagraphContext) {
        createAnnotation(
            draft: AnnotationDraft(
                userId: currentUserId(),
                bookAssetId: context.bookAssetId,
                sharedBookId: context.sharedBookId,
                chapterId: context.chapterId,
                paragraphId: context.paragraphId,
                type: .highlight,
                visibility: .private,
                body: "Highlight"
            ),
            eventType: nil,
            previewText: nil
        )
    }

    func createPrivateNote(text: String, context: ParagraphContext) {
        createAnnotation(
            draft: AnnotationDraft(
                userId: currentUserId(),
                bookAssetId: context.bookAssetId,
                sharedBookId: context.sharedBookId,
                chapterId: context.chapterId,
                paragraphId: context.paragraphId,
                type: .privateNote,
                visibility: .private,
                body: text
            ),
            eventType: nil,
            previewText: nil
        )
    }

    func createSharedMessage(text: String, context: ParagraphContext) {
        createAnnotation(
            draft: AnnotationDraft(
                userId: currentUserId(),
                bookAssetId: context.bookAssetId,
                sharedBookId: context.sharedBookId,
                chapterId: context.chapterId,
                paragraphId: context.paragraphId,
                type: .sharedMessage,
                visibility: .shared,
                body: text
            ),
            eventType: .annotationCreated,
            previewText: text
        )
    }

    func createReply(text: String, annotationId: String, context: ParagraphContext) {
        do {
            let userId = currentUserId()
            let reply = try annotationRepository.createReply(
                AnnotationReplyDraft(
                    annotationId: annotationId,
                    userId: userId,
                    body: text
                )
            )

            if let sharedBookId = context.sharedBookId {
                let relationId = try relationRepository.fetchCurrentRelation()?.id
                try timelineRepository.recordEvent(
                    ReadingEventDraft(
                        relationId: relationId,
                        sharedBookId: sharedBookId,
                        bookAssetId: context.bookAssetId,
                        userId: userId,
                        type: .annotationReplied,
                        chapterId: context.chapterId,
                        paragraphId: context.paragraphId,
                        relatedAnnotationId: annotationId,
                        relatedReplyId: reply.id,
                        previewText: text
                    )
                )
            }

            replyDraftText = ""
            replyTargetAnnotationId = nil
            load(context: context)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func createAnnotation(
        draft: AnnotationDraft,
        eventType: ReadingEventType?,
        previewText: String?
    ) {
        do {
            let annotation = try annotationRepository.createAnnotation(draft)
            if let sharedBookId = draft.sharedBookId, let eventType {
                let relationId = try relationRepository.fetchCurrentRelation()?.id
                try timelineRepository.recordEvent(
                    ReadingEventDraft(
                        relationId: relationId,
                        sharedBookId: sharedBookId,
                        bookAssetId: draft.bookAssetId,
                        userId: draft.userId,
                        type: eventType,
                        chapterId: draft.chapterId,
                        paragraphId: draft.paragraphId,
                        relatedAnnotationId: annotation.id,
                        relatedReplyId: nil,
                        previewText: previewText ?? annotation.body
                    )
                )
            }
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func currentUserId() -> String {
        (try? userRepository.ensureCurrentUserSeed().id) ?? "local-user"
    }
}
