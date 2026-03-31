import Foundation
import SwiftData

@MainActor
final class SwiftDataSharedBookRepository: SharedBookRepository {
    private let database: LocalDatabase

    init(database: LocalDatabase) {
        self.database = database
    }

    func fetchSharedBooks(relationId: String) throws -> [SharedBookEntity] {
        let descriptor = FetchDescriptor<SharedBookEntity>(
            predicate: #Predicate { sharedBook in
                sharedBook.relationId == relationId
            },
            sortBy: [SortDescriptor(\.updatedAt, order: .reverse)]
        )
        return try database.modelContext.fetch(descriptor)
    }

    func fetchSharedBook(id: String) throws -> SharedBookEntity? {
        let descriptor = FetchDescriptor<SharedBookEntity>(
            predicate: #Predicate { sharedBook in
                sharedBook.id == id
            }
        )
        return try database.modelContext.fetch(descriptor).first
    }

    func fetchSharedBook(bookAssetId: String, relationId: String) throws -> SharedBookEntity? {
        let descriptor = FetchDescriptor<SharedBookEntity>(
            predicate: #Predicate { sharedBook in
                sharedBook.bookAssetId == bookAssetId && sharedBook.relationId == relationId
            }
        )
        return try database.modelContext.fetch(descriptor).first
    }

    func createSharedBook(_ draft: SharedBookDraft) throws -> SharedBookEntity {
        if let existing = try fetchSharedBook(bookAssetId: draft.bookAssetId, relationId: draft.relationId) {
            existing.updatedAt = .now
            return existing
        }

        let sharedBook = SharedBookEntity(
            relationId: draft.relationId,
            bookAssetId: draft.bookAssetId,
            createdByUserId: draft.createdByUserId,
            titleSnapshot: draft.titleSnapshot,
            lastActivityAt: .now
        )
        database.modelContext.insert(sharedBook)
        try database.save()
        return sharedBook
    }
}
