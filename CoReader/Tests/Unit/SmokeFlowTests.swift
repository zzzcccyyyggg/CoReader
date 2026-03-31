import XCTest
@testable import CoReaderApp

@MainActor
final class SmokeFlowTests: XCTestCase {
    func testPrimaryFlowCreatesTimelineEvents() throws {
        let context = try TestContext.make()
        let importService = DocumentImportService()
        let user = try context.seedCurrentUser()
        let relation = try context.seedActiveRelation()

        let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent("smoke-book.txt")
        try "Chapter 1\n\nFirst paragraph.\n\nSecond paragraph.".write(to: tempURL, atomically: true, encoding: .utf8)

        let imported = try importService.importTextDocument(from: tempURL)
        let book = try context.libraryRepository.createBookAsset(
            BookAssetDraft(
                ownerUserId: user.id,
                title: imported.suggestedTitle,
                authorName: nil,
                importedFileName: imported.originalFileName,
                localFilePath: imported.localFilePath,
                format: .txt
            )
        )
        let parsedBook = context.parserService.parse(content: imported.rawContent, title: imported.suggestedTitle)
        try context.libraryRepository.saveParsedContent(bookAssetId: book.id, parsedBook: parsedBook)

        let sharedBook = try context.sharedBookRepository.createSharedBook(
            SharedBookDraft(
                relationId: relation.id,
                bookAssetId: book.id,
                createdByUserId: user.id,
                titleSnapshot: book.title
            )
        )
        try context.timelineRepository.recordEvent(
            ReadingEventDraft(
                relationId: relation.id,
                sharedBookId: sharedBook.id,
                bookAssetId: book.id,
                userId: user.id,
                type: .sharedBookCreated,
                chapterId: nil,
                paragraphId: nil,
                relatedAnnotationId: nil,
                relatedReplyId: nil,
                previewText: "Shared book created."
            )
        )

        let readerViewModel = ReaderViewModel(
            launchContext: ReaderLaunchContext(bookAssetId: book.id, sharedBookId: sharedBook.id),
            userRepository: context.userRepository,
            relationRepository: context.relationRepository,
            libraryRepository: context.libraryRepository,
            sharedBookRepository: context.sharedBookRepository,
            readingProgressRepository: context.readingProgressRepository,
            annotationRepository: context.annotationRepository,
            timelineRepository: context.timelineRepository
        )
        readerViewModel.load()
        let firstParagraph = try XCTUnwrap(readerViewModel.displayState.paragraphs.first)
        readerViewModel.markParagraphVisible(firstParagraph)

        let annotationViewModel = AnnotationViewModel(
            userRepository: context.userRepository,
            relationRepository: context.relationRepository,
            annotationRepository: context.annotationRepository,
            timelineRepository: context.timelineRepository,
            notificationRepository: context.notificationRepository
        )

        let paragraphContext = ParagraphContext(
            bookAssetId: book.id,
            sharedBookId: sharedBook.id,
            chapterId: firstParagraph.chapterId,
            paragraphId: firstParagraph.id,
            paragraphIndex: firstParagraph.index,
            paragraphText: firstParagraph.text
        )

        annotationViewModel.createSharedMessage(text: "Shared note", context: paragraphContext)
        annotationViewModel.load(context: paragraphContext)
        let createdThread = try XCTUnwrap(annotationViewModel.threads.first)
        annotationViewModel.createReply(text: "Reply note", annotationId: createdThread.annotation.id, context: paragraphContext)

        let events = try context.timelineRepository.fetchEvents(sharedBookId: sharedBook.id)

        XCTAssertTrue(events.contains(where: { $0.type == .sharedBookCreated }))
        XCTAssertTrue(events.contains(where: { $0.type == .progressUpdated }))
        XCTAssertTrue(events.contains(where: { $0.type == .annotationCreated }))
        XCTAssertTrue(events.contains(where: { $0.type == .annotationReplied }))
    }
}
