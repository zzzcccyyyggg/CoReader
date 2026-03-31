import Combine
import Foundation

@MainActor
final class ReaderViewModel: ObservableObject {
    @Published private(set) var displayState = ReaderDisplayState()
    @Published private(set) var chapters: [BookChapterEntity] = []
    @Published var selectedParagraphContext: ParagraphContext?
    @Published var annotationDetailContext: ParagraphContext?
    @Published var isShowingTableOfContents = false
    @Published var isShowingSettings = false
    @Published var errorMessage: String?

    private let launchContext: ReaderLaunchContext
    private let userRepository: any UserRepository
    private let relationRepository: any RelationRepository
    private let libraryRepository: any LibraryRepository
    private let sharedBookRepository: any SharedBookRepository
    private let readingProgressRepository: any ReadingProgressRepository
    private let annotationRepository: any AnnotationRepository
    private let timelineRepository: any TimelineRepository

    private var currentBook: BookAssetEntity?
    private var currentUserId: String = ""
    private var currentRelationId: String?
    private var partnerUserId: String?
    private var currentChapterId: String?
    private var totalParagraphCount: Int = 1
    private var lastRecordedParagraphIndex: Int = -1
    private var completedChapterIds: Set<String> = []
    private var hasLoaded = false

    init(
        launchContext: ReaderLaunchContext,
        userRepository: any UserRepository,
        relationRepository: any RelationRepository,
        libraryRepository: any LibraryRepository,
        sharedBookRepository: any SharedBookRepository,
        readingProgressRepository: any ReadingProgressRepository,
        annotationRepository: any AnnotationRepository,
        timelineRepository: any TimelineRepository
    ) {
        self.launchContext = launchContext
        self.userRepository = userRepository
        self.relationRepository = relationRepository
        self.libraryRepository = libraryRepository
        self.sharedBookRepository = sharedBookRepository
        self.readingProgressRepository = readingProgressRepository
        self.annotationRepository = annotationRepository
        self.timelineRepository = timelineRepository
    }

    func loadIfNeeded() {
        guard !hasLoaded else { return }
        load()
    }

    func load() {
        do {
            let user = try userRepository.ensureCurrentUserSeed()
            currentUserId = user.id

            if let relation = try relationRepository.fetchCurrentRelation(), relation.status == .active {
                currentRelationId = relation.id
                partnerUserId = relation.partnerUserId
            } else {
                currentRelationId = nil
                partnerUserId = nil
            }

            guard let book = try libraryRepository.fetchBookAsset(id: launchContext.bookAssetId) else {
                throw RepositoryError.notFound
            }

            currentBook = book
            totalParagraphCount = max(book.paragraphCount, 1)
            chapters = try libraryRepository.fetchChapters(bookAssetId: book.id)

            let progress = try currentProgress()
            lastRecordedParagraphIndex = progress?.paragraphIndex ?? -1

            let targetChapterId = progress?.chapterId ?? chapters.first?.id
            guard let targetChapterId else {
                displayState = ReaderDisplayState(
                    bookTitle: book.title,
                    chapterTitle: "No chapters yet",
                    progressText: "0% read",
                    partnerProgressText: nil,
                    paragraphs: [],
                    currentPosition: nil
                )
                hasLoaded = true
                return
            }

            try loadChapter(chapterId: targetChapterId, preferredParagraphId: progress?.paragraphId, preferredParagraphIndex: progress?.paragraphIndex)
            hasLoaded = true
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func jumpToChapter(_ chapter: BookChapterEntity) {
        do {
            try loadChapter(chapterId: chapter.id, preferredParagraphId: nil, preferredParagraphIndex: nil)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func refreshCurrentChapter() {
        guard let currentChapterId else { return }
        do {
            try loadChapter(
                chapterId: currentChapterId,
                preferredParagraphId: displayState.currentPosition?.paragraphId,
                preferredParagraphIndex: displayState.currentPosition?.paragraphIndex
            )
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func openParagraphActions(for paragraph: ReaderParagraphViewData) {
        selectedParagraphContext = makeContext(for: paragraph)
    }

    func openAnnotationDetail(for paragraph: ReaderParagraphViewData) {
        annotationDetailContext = makeContext(for: paragraph)
    }

    func markParagraphVisible(_ paragraph: ReaderParagraphViewData) {
        guard paragraph.index > lastRecordedParagraphIndex else { return }
        guard let currentBook else { return }

        do {
            let progressFraction = min(Double(paragraph.index + 1) / Double(totalParagraphCount), 1)
            let position = ReaderPosition(
                bookAssetId: currentBook.id,
                sharedBookId: launchContext.sharedBookId,
                chapterId: paragraph.chapterId,
                paragraphId: paragraph.id,
                paragraphIndex: paragraph.index
            )

            _ = try readingProgressRepository.upsertProgress(
                ReadingProgressInput(
                    userId: currentUserId,
                    bookAssetId: launchContext.sharedBookId == nil ? currentBook.id : nil,
                    sharedBookId: launchContext.sharedBookId,
                    chapterId: paragraph.chapterId,
                    paragraphId: paragraph.id,
                    paragraphIndex: paragraph.index,
                    progressFraction: progressFraction,
                    lastReadAt: .now
                )
            )

            lastRecordedParagraphIndex = paragraph.index
            displayState.currentPosition = position
            displayState.progressText = "\(Int((progressFraction * 100).rounded()))% read"

            if launchContext.sharedBookId != nil {
                try recordEvent(
                    type: .progressUpdated,
                    chapterId: paragraph.chapterId,
                    paragraphId: paragraph.id,
                    previewText: "Reached paragraph \(paragraph.index + 1) in \(displayState.chapterTitle)."
                )

                if let chapter = chapters.first(where: { $0.id == paragraph.chapterId }),
                   !completedChapterIds.contains(chapter.id),
                   paragraph.index >= chapter.startParagraphIndex + chapter.paragraphCount - 1 {
                    completedChapterIds.insert(chapter.id)
                    try recordEvent(
                        type: .chapterCompleted,
                        chapterId: chapter.id,
                        paragraphId: paragraph.id,
                        previewText: "Finished \(chapter.title)."
                    )
                }
            }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func loadChapter(chapterId: String, preferredParagraphId: String?, preferredParagraphIndex: Int?) throws {
        guard let currentBook else { throw RepositoryError.notFound }
        let paragraphs = try libraryRepository.fetchParagraphs(bookAssetId: currentBook.id, chapterId: chapterId)
        let chapter = chapters.first(where: { $0.id == chapterId })

        let paragraphViewData = paragraphs.map { paragraph -> ReaderParagraphViewData in
            let annotations = (try? annotationRepository.fetchAnnotations(paragraphId: paragraph.id, includeDeleted: false)) ?? []
            let highlightCount = annotations.filter { $0.type == .highlight }.count
            let sharedMessageCount = annotations.filter { $0.type == .sharedMessage }.count
            let hasPartnerActivity = partnerUserId.map { partnerId in
                annotations.contains(where: { $0.userId == partnerId })
            } ?? false

            return ReaderParagraphViewData(
                id: paragraph.id,
                chapterId: paragraph.chapterId,
                index: paragraph.index,
                text: paragraph.text,
                hasPartnerActivity: hasPartnerActivity,
                highlightCount: highlightCount,
                sharedMessageCount: sharedMessageCount
            )
        }

        let partnerProgressText: String?
        if let sharedBookId = launchContext.sharedBookId, let partnerUserId {
            let partnerProgress = try readingProgressRepository.fetchProgress(sharedBookId: sharedBookId, userId: partnerUserId)
            partnerProgressText = partnerProgress.map { "Partner at \(Int(($0.progressFraction * 100).rounded()))%" } ?? "Partner has not started yet."
        } else {
            partnerProgressText = nil
        }

        let position = ReaderPosition(
            bookAssetId: currentBook.id,
            sharedBookId: launchContext.sharedBookId,
            chapterId: chapterId,
            paragraphId: preferredParagraphId ?? paragraphViewData.first?.id,
            paragraphIndex: preferredParagraphIndex ?? paragraphViewData.first?.index ?? 0
        )

        currentChapterId = chapterId
        displayState = ReaderDisplayState(
            bookTitle: currentBook.title,
            chapterTitle: chapter?.title ?? "Reading",
            progressText: progressText(),
            partnerProgressText: partnerProgressText,
            paragraphs: paragraphViewData,
            currentPosition: position
        )
    }

    private func currentProgress() throws -> ReadingProgressEntity? {
        if let sharedBookId = launchContext.sharedBookId {
            return try readingProgressRepository.fetchProgress(sharedBookId: sharedBookId, userId: currentUserId)
        }
        return try readingProgressRepository.fetchProgress(bookAssetId: launchContext.bookAssetId, userId: currentUserId)
    }

    private func progressText() -> String {
        guard lastRecordedParagraphIndex >= 0 else { return "Not started" }
        let progressFraction = min(Double(lastRecordedParagraphIndex + 1) / Double(totalParagraphCount), 1)
        return "\(Int((progressFraction * 100).rounded()))% read"
    }

    private func makeContext(for paragraph: ReaderParagraphViewData) -> ParagraphContext {
        ParagraphContext(
            bookAssetId: launchContext.bookAssetId,
            sharedBookId: launchContext.sharedBookId,
            chapterId: paragraph.chapterId,
            paragraphId: paragraph.id,
            paragraphIndex: paragraph.index,
            paragraphText: paragraph.text
        )
    }

    private func recordEvent(type: ReadingEventType, chapterId: String?, paragraphId: String?, previewText: String) throws {
        try timelineRepository.recordEvent(
            ReadingEventDraft(
                relationId: currentRelationId,
                sharedBookId: launchContext.sharedBookId,
                bookAssetId: launchContext.bookAssetId,
                userId: currentUserId,
                type: type,
                chapterId: chapterId,
                paragraphId: paragraphId,
                relatedAnnotationId: nil,
                relatedReplyId: nil,
                previewText: previewText
            )
        )
    }
}
