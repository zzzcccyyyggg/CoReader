import Foundation
import SwiftData

@MainActor
final class SwiftDataTimelineRepository: TimelineRepository {
    private let database: LocalDatabase

    init(database: LocalDatabase) {
        self.database = database
    }

    func recordEvent(_ draft: ReadingEventDraft) throws -> ReadingEventEntity {
        let event = ReadingEventEntity(
            relationId: draft.relationId,
            sharedBookId: draft.sharedBookId,
            bookAssetId: draft.bookAssetId,
            userId: draft.userId,
            type: draft.type,
            chapterId: draft.chapterId,
            paragraphId: draft.paragraphId,
            relatedAnnotationId: draft.relatedAnnotationId,
            relatedReplyId: draft.relatedReplyId,
            previewText: draft.previewText
        )
        database.modelContext.insert(event)
        try database.save()
        return event
    }

    func fetchEvents(sharedBookId: String?) throws -> [ReadingEventEntity] {
        if let sharedBookId {
            let descriptor = FetchDescriptor<ReadingEventEntity>(
                predicate: #Predicate { event in
                    event.sharedBookId == sharedBookId
                },
                sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
            )
            return try database.modelContext.fetch(descriptor)
        }

        let descriptor = FetchDescriptor<ReadingEventEntity>(
            sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
        )
        return try database.modelContext.fetch(descriptor)
    }
}
