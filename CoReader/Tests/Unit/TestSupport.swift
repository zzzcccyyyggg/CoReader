import Foundation
@testable import CoReaderApp

@MainActor
struct TestContext {
    let database: LocalDatabase
    let userRepository: SwiftDataUserRepository
    let relationRepository: SwiftDataRelationRepository
    let libraryRepository: SwiftDataLibraryRepository
    let sharedBookRepository: SwiftDataSharedBookRepository
    let readingProgressRepository: SwiftDataReadingProgressRepository
    let annotationRepository: SwiftDataAnnotationRepository
    let timelineRepository: SwiftDataTimelineRepository
    let notificationRepository: SwiftDataNotificationRepository
    let parserService = TXTParserService()

    static func make() throws -> TestContext {
        let container = try ModelContainerFactory.make(inMemory: true)
        let database = LocalDatabase(modelContainer: container)
        return TestContext(
            database: database,
            userRepository: SwiftDataUserRepository(database: database),
            relationRepository: SwiftDataRelationRepository(database: database),
            libraryRepository: SwiftDataLibraryRepository(database: database),
            sharedBookRepository: SwiftDataSharedBookRepository(database: database),
            readingProgressRepository: SwiftDataReadingProgressRepository(database: database),
            annotationRepository: SwiftDataAnnotationRepository(database: database),
            timelineRepository: SwiftDataTimelineRepository(database: database),
            notificationRepository: SwiftDataNotificationRepository(database: database)
        )
    }

    func seedCurrentUser() throws -> UserProfileEntity {
        try userRepository.ensureCurrentUserSeed()
    }

    func seedActiveRelation(inviteCode: String = "ABC123", partnerName: String = "Partner") throws -> RelationEntity {
        let user = try seedCurrentUser()
        return try relationRepository.bindRelation(ownerUserId: user.id, inviteCode: inviteCode, partnerDisplayName: partnerName)
    }

    func createBook(title: String = "Sample Book", content: String) throws -> BookAssetEntity {
        let user = try seedCurrentUser()
        let book = try libraryRepository.createBookAsset(
            BookAssetDraft(
                ownerUserId: user.id,
                title: title,
                authorName: nil,
                importedFileName: "\(title).txt",
                localFilePath: "/tmp/\(title).txt",
                format: .txt
            )
        )
        let parsedBook = parserService.parse(content: content, title: title)
        try libraryRepository.saveParsedContent(bookAssetId: book.id, parsedBook: parsedBook)
        return book
    }
}
