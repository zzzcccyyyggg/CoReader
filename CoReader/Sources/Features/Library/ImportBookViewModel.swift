import Combine
import Foundation

@MainActor
final class ImportBookViewModel: ObservableObject {
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var lastImportedBookId: String?

    private let userRepository: any UserRepository
    private let libraryRepository: any LibraryRepository
    private let documentImportService: DocumentImportService
    private let parserService: TXTParserService

    init(
        userRepository: any UserRepository,
        libraryRepository: any LibraryRepository,
        documentImportService: DocumentImportService,
        parserService: TXTParserService
    ) {
        self.userRepository = userRepository
        self.libraryRepository = libraryRepository
        self.documentImportService = documentImportService
        self.parserService = parserService
    }

    func importDocument(from url: URL) {
        isLoading = true
        errorMessage = nil
        lastImportedBookId = nil

        do {
            let user = try userRepository.ensureCurrentUserSeed()
            let importedDocument = try documentImportService.importTextDocument(from: url)
            let book = try libraryRepository.createBookAsset(
                BookAssetDraft(
                    ownerUserId: user.id,
                    title: importedDocument.suggestedTitle,
                    authorName: nil,
                    importedFileName: importedDocument.originalFileName,
                    localFilePath: importedDocument.localFilePath,
                    format: .txt
                )
            )

            try libraryRepository.updateParseStatus(bookAssetId: book.id, status: .parsing, errorMessage: nil)
            let parsedBook = parserService.parse(content: importedDocument.rawContent, title: importedDocument.suggestedTitle)
            try libraryRepository.saveParsedContent(bookAssetId: book.id, parsedBook: parsedBook)
            lastImportedBookId = book.id
        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }
}
