import Foundation
import SwiftData

@MainActor
final class SwiftDataReadingProgressRepository: ReadingProgressRepository {
    private let database: LocalDatabase

    init(database: LocalDatabase) {
        self.database = database
    }

    func fetchProgress(bookAssetId: String, userId: String) throws -> ReadingProgressEntity? {
        let descriptor = FetchDescriptor<ReadingProgressEntity>(
            predicate: #Predicate { progress in
                progress.bookAssetId == bookAssetId && progress.userId == userId
            }
        )
        return try database.modelContext.fetch(descriptor).first
    }

    func fetchProgress(sharedBookId: String, userId: String) throws -> ReadingProgressEntity? {
        let descriptor = FetchDescriptor<ReadingProgressEntity>(
            predicate: #Predicate { progress in
                progress.sharedBookId == sharedBookId && progress.userId == userId
            }
        )
        return try database.modelContext.fetch(descriptor).first
    }

    func fetchLatestProgress(userId: String) throws -> ReadingProgressEntity? {
        let descriptor = FetchDescriptor<ReadingProgressEntity>(
            predicate: #Predicate { progress in
                progress.userId == userId
            },
            sortBy: [SortDescriptor(\.lastReadAt, order: .reverse)]
        )
        return try database.modelContext.fetch(descriptor).first
    }

    func upsertProgress(_ input: ReadingProgressInput) throws -> ReadingProgressEntity {
        let existing: ReadingProgressEntity?
        if let sharedBookId = input.sharedBookId {
            existing = try fetchProgress(sharedBookId: sharedBookId, userId: input.userId)
        } else if let bookAssetId = input.bookAssetId {
            existing = try fetchProgress(bookAssetId: bookAssetId, userId: input.userId)
        } else {
            throw RepositoryError.invalidState("Reading progress requires either a bookAssetId or sharedBookId.")
        }

        let progress = existing ?? ReadingProgressEntity(
            userId: input.userId,
            bookAssetId: input.bookAssetId,
            sharedBookId: input.sharedBookId,
            chapterId: input.chapterId,
            paragraphId: input.paragraphId,
            paragraphIndex: input.paragraphIndex,
            progressFraction: input.progressFraction,
            lastReadAt: input.lastReadAt
        )

        if progress.modelContext == nil {
            database.modelContext.insert(progress)
        }

        progress.bookAssetId = input.bookAssetId
        progress.sharedBookId = input.sharedBookId
        progress.chapterId = input.chapterId
        progress.paragraphId = input.paragraphId
        progress.paragraphIndex = input.paragraphIndex
        progress.progressFraction = input.progressFraction
        progress.lastReadAt = input.lastReadAt
        progress.updatedAt = .now
        progress.syncState = existing == nil ? .localOnly : .modified

        try database.save()
        return progress
    }
}
