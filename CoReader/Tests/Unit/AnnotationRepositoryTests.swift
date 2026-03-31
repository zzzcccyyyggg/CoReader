import XCTest
@testable import CoReaderApp

@MainActor
final class AnnotationRepositoryTests: XCTestCase {
    func testCreateHighlightAnnotation() throws {
        let context = try TestContext.make()
        let user = try context.seedCurrentUser()
        let book = try context.createBook(content: "One\n\nTwo")
        let paragraph = try XCTUnwrap(try context.libraryRepository.fetchParagraphs(bookAssetId: book.id, chapterId: nil).first)

        let annotation = try context.annotationRepository.createAnnotation(
            AnnotationDraft(
                userId: user.id,
                bookAssetId: book.id,
                sharedBookId: nil,
                chapterId: paragraph.chapterId,
                paragraphId: paragraph.id,
                type: .highlight,
                visibility: .private,
                body: "Highlight"
            )
        )

        XCTAssertEqual(annotation.type, .highlight)
    }

    func testCreatePrivateNoteAndSharedMessage() throws {
        let context = try TestContext.make()
        let user = try context.seedCurrentUser()
        let relation = try context.seedActiveRelation()
        let book = try context.createBook(content: "One\n\nTwo")
        let paragraph = try XCTUnwrap(try context.libraryRepository.fetchParagraphs(bookAssetId: book.id, chapterId: nil).first)
        let sharedBook = try context.sharedBookRepository.createSharedBook(
            SharedBookDraft(
                relationId: relation.id,
                bookAssetId: book.id,
                createdByUserId: user.id,
                titleSnapshot: book.title
            )
        )

        let privateNote = try context.annotationRepository.createAnnotation(
            AnnotationDraft(
                userId: user.id,
                bookAssetId: book.id,
                sharedBookId: nil,
                chapterId: paragraph.chapterId,
                paragraphId: paragraph.id,
                type: .privateNote,
                visibility: .private,
                body: "Private"
            )
        )
        let sharedMessage = try context.annotationRepository.createAnnotation(
            AnnotationDraft(
                userId: user.id,
                bookAssetId: book.id,
                sharedBookId: sharedBook.id,
                chapterId: paragraph.chapterId,
                paragraphId: paragraph.id,
                type: .sharedMessage,
                visibility: .shared,
                body: "Shared"
            )
        )

        XCTAssertEqual(privateNote.visibility, .private)
        XCTAssertEqual(sharedMessage.visibility, .shared)
    }

    func testCreateReplySoftDeleteAndMarkRead() throws {
        let context = try TestContext.make()
        let user = try context.seedCurrentUser()
        let book = try context.createBook(content: "One\n\nTwo")
        let paragraph = try XCTUnwrap(try context.libraryRepository.fetchParagraphs(bookAssetId: book.id, chapterId: nil).first)
        let annotation = try context.annotationRepository.createAnnotation(
            AnnotationDraft(
                userId: user.id,
                bookAssetId: book.id,
                sharedBookId: nil,
                chapterId: paragraph.chapterId,
                paragraphId: paragraph.id,
                type: .sharedMessage,
                visibility: .shared,
                body: "Shared"
            )
        )

        let reply = try context.annotationRepository.createReply(
            AnnotationReplyDraft(
                annotationId: annotation.id,
                userId: user.id,
                body: "Reply"
            )
        )

        try context.annotationRepository.markAnnotationAsRead(id: annotation.id)
        try context.annotationRepository.softDeleteReply(id: reply.id)
        try context.annotationRepository.softDeleteAnnotation(id: annotation.id)

        let fetchedAnnotation = try XCTUnwrap(try context.annotationRepository.fetchAnnotations(paragraphId: paragraph.id, includeDeleted: true).first)
        let fetchedReply = try XCTUnwrap(try context.annotationRepository.fetchReplies(annotationId: annotation.id, includeDeleted: true).first)

        XCTAssertTrue(fetchedAnnotation.isRead)
        XCTAssertTrue(fetchedAnnotation.isDeleted)
        XCTAssertTrue(fetchedReply.isDeleted)
    }
}
