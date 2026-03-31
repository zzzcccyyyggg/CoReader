import Foundation
import SwiftData

@MainActor
final class SwiftDataNotificationRepository: NotificationRepository {
    private let database: LocalDatabase

    init(database: LocalDatabase) {
        self.database = database
    }

    func createNotification(_ draft: NotificationRecordDraft) throws -> NotificationRecordEntity {
        let record = NotificationRecordEntity(
            userId: draft.userId,
            type: draft.type,
            title: draft.title,
            body: draft.body,
            relatedSharedBookId: draft.relatedSharedBookId,
            relatedAnnotationId: draft.relatedAnnotationId
        )
        database.modelContext.insert(record)
        try database.save()
        return record
    }

    func fetchUnreadNotifications(userId: String) throws -> [NotificationRecordEntity] {
        let descriptor = FetchDescriptor<NotificationRecordEntity>(
            predicate: #Predicate { record in
                record.userId == userId && record.isRead == false
            },
            sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
        )
        return try database.modelContext.fetch(descriptor)
    }

    func markNotificationAsRead(id: String) throws {
        let descriptor = FetchDescriptor<NotificationRecordEntity>(
            predicate: #Predicate { record in
                record.id == id
            }
        )
        guard let record = try database.modelContext.fetch(descriptor).first else {
            throw RepositoryError.notFound
        }
        record.isRead = true
        record.updatedAt = .now
        record.syncState = .modified
        try database.save()
    }
}
