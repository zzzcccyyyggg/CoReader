import XCTest
@testable import CoReaderApp

@MainActor
final class ReadingProgressRepositoryTests: XCTestCase {
    func testCreatesProgressWhenNoneExists() throws {
        let context = try TestContext.make()
        let user = try context.seedCurrentUser()
        let book = try context.createBook(content: "Hello\n\nWorld")
        let relation = try context.seedActiveRelation()
        let sharedBook = try context.sharedBookRepository.createSharedBook(
            SharedBookDraft(
                relationId: relation.id,
                bookAssetId: book.id,
                createdByUserId: user.id,
                titleSnapshot: book.title
            )
        )

        let progress = try context.readingProgressRepository.upsertProgress(
            ReadingProgressInput(
                userId: user.id,
                bookAssetId: nil,
                sharedBookId: sharedBook.id,
                chapterId: "chapter-1",
                paragraphId: "paragraph-1",
                paragraphIndex: 0,
                progressFraction: 0.25,
                lastReadAt: .now
            )
        )

        XCTAssertEqual(progress.sharedBookId, sharedBook.id)
        XCTAssertEqual(progress.progressFraction, 0.25)
    }

    func testUpdatesExistingProgressForSameSharedBookAndUser() throws {
        let context = try TestContext.make()
        let user = try context.seedCurrentUser()
        let book = try context.createBook(content: "Hello\n\nWorld")
        let relation = try context.seedActiveRelation()
        let sharedBook = try context.sharedBookRepository.createSharedBook(
            SharedBookDraft(
                relationId: relation.id,
                bookAssetId: book.id,
                createdByUserId: user.id,
                titleSnapshot: book.title
            )
        )

        _ = try context.readingProgressRepository.upsertProgress(
            ReadingProgressInput(
                userId: user.id,
                bookAssetId: nil,
                sharedBookId: sharedBook.id,
                chapterId: "chapter-1",
                paragraphId: "paragraph-1",
                paragraphIndex: 0,
                progressFraction: 0.10,
                lastReadAt: .now
            )
        )

        let updated = try context.readingProgressRepository.upsertProgress(
            ReadingProgressInput(
                userId: user.id,
                bookAssetId: nil,
                sharedBookId: sharedBook.id,
                chapterId: "chapter-2",
                paragraphId: "paragraph-8",
                paragraphIndex: 8,
                progressFraction: 0.80,
                lastReadAt: .now
            )
        )

        let fetched = try context.readingProgressRepository.fetchProgress(sharedBookId: sharedBook.id, userId: user.id)

        XCTAssertEqual(updated.id, fetched?.id)
        XCTAssertEqual(fetched?.paragraphIndex, 8)
        XCTAssertEqual(fetched?.progressFraction, 0.80)
    }

    func testSupportsRestoreFlowForReaderReopening() throws {
        let context = try TestContext.make()
        let user = try context.seedCurrentUser()
        let book = try context.createBook(content: "A\n\nB\n\nC")

        _ = try context.readingProgressRepository.upsertProgress(
            ReadingProgressInput(
                userId: user.id,
                bookAssetId: book.id,
                sharedBookId: nil,
                chapterId: "chapter-1",
                paragraphId: "paragraph-2",
                paragraphIndex: 2,
                progressFraction: 0.66,
                lastReadAt: .now
            )
        )

        let restored = try context.readingProgressRepository.fetchProgress(bookAssetId: book.id, userId: user.id)

        XCTAssertEqual(restored?.paragraphId, "paragraph-2")
        XCTAssertEqual(restored?.paragraphIndex, 2)
    }
}
