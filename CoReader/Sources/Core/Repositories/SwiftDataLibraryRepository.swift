import Foundation
import SwiftData

@MainActor
final class SwiftDataLibraryRepository: LibraryRepository {
    private let database: LocalDatabase

    init(database: LocalDatabase) {
        self.database = database
    }

    func fetchPersonalBooks(for userId: String) throws -> [BookAssetEntity] {
        let descriptor = FetchDescriptor<BookAssetEntity>(
            predicate: #Predicate { book in
                book.ownerUserId == userId && book.isDeleted == false
            },
            sortBy: [SortDescriptor(\.updatedAt, order: .reverse)]
        )
        return try database.modelContext.fetch(descriptor)
    }

    func fetchBookAsset(id: String) throws -> BookAssetEntity? {
        let descriptor = FetchDescriptor<BookAssetEntity>(
            predicate: #Predicate { book in
                book.id == id
            }
        )
        return try database.modelContext.fetch(descriptor).first
    }

    func createBookAsset(_ draft: BookAssetDraft) throws -> BookAssetEntity {
        let book = BookAssetEntity(
            ownerUserId: draft.ownerUserId,
            title: draft.title,
            authorName: draft.authorName,
            importedFileName: draft.importedFileName,
            localFilePath: draft.localFilePath,
            format: draft.format
        )
        database.modelContext.insert(book)
        try database.save()
        return book
    }

    func updateParseStatus(bookAssetId: String, status: BookParseStatus, errorMessage: String?) throws {
        guard let book = try fetchBookAsset(id: bookAssetId) else {
            throw RepositoryError.notFound
        }

        book.parseStatus = status
        book.parseErrorMessage = errorMessage
        book.updatedAt = .now
        book.syncState = .modified
        try database.save()
    }

    func saveParsedContent(bookAssetId: String, parsedBook: ParsedBookResult) throws {
        guard let book = try fetchBookAsset(id: bookAssetId) else {
            throw RepositoryError.notFound
        }

        let chapterDescriptor = FetchDescriptor<BookChapterEntity>(
            predicate: #Predicate { chapter in
                chapter.bookAssetId == bookAssetId
            }
        )
        let paragraphDescriptor = FetchDescriptor<BookParagraphEntity>(
            predicate: #Predicate { paragraph in
                paragraph.bookAssetId == bookAssetId
            }
        )

        let existingChapters = try database.modelContext.fetch(chapterDescriptor)
        let existingParagraphs = try database.modelContext.fetch(paragraphDescriptor)
        existingChapters.forEach { database.modelContext.delete($0) }
        existingParagraphs.forEach { database.modelContext.delete($0) }

        for chapter in parsedBook.chapters {
            let chapterEntity = BookChapterEntity(
                id: chapter.id,
                bookAssetId: bookAssetId,
                index: chapter.index,
                title: chapter.title,
                textOffset: chapter.textOffset,
                startParagraphIndex: chapter.paragraphs.first?.index ?? 0,
                paragraphCount: chapter.paragraphs.count
            )
            database.modelContext.insert(chapterEntity)

            for paragraph in chapter.paragraphs {
                let paragraphEntity = BookParagraphEntity(
                    id: paragraph.id,
                    bookAssetId: bookAssetId,
                    chapterId: chapter.id,
                    index: paragraph.index,
                    chapterIndex: paragraph.chapterIndex,
                    text: paragraph.text,
                    textOffset: paragraph.textOffset
                )
                database.modelContext.insert(paragraphEntity)
            }
        }

        book.chapterCount = parsedBook.chapters.count
        book.paragraphCount = parsedBook.totalParagraphCount
        book.parseStatus = .parsed
        book.parseErrorMessage = nil
        book.updatedAt = .now
        book.syncState = .modified
        try database.save()
    }

    func fetchChapters(bookAssetId: String) throws -> [BookChapterEntity] {
        let descriptor = FetchDescriptor<BookChapterEntity>(
            predicate: #Predicate { chapter in
                chapter.bookAssetId == bookAssetId
            },
            sortBy: [SortDescriptor(\.index)]
        )
        return try database.modelContext.fetch(descriptor)
    }

    func fetchParagraphs(bookAssetId: String, chapterId: String?) throws -> [BookParagraphEntity] {
        if let chapterId {
            let descriptor = FetchDescriptor<BookParagraphEntity>(
                predicate: #Predicate { paragraph in
                    paragraph.bookAssetId == bookAssetId && paragraph.chapterId == chapterId
                },
                sortBy: [SortDescriptor(\.index)]
            )
            return try database.modelContext.fetch(descriptor)
        }

        let descriptor = FetchDescriptor<BookParagraphEntity>(
            predicate: #Predicate { paragraph in
                paragraph.bookAssetId == bookAssetId
            },
            sortBy: [SortDescriptor(\.index)]
        )
        return try database.modelContext.fetch(descriptor)
    }
}
