import Combine
import Foundation

@MainActor
final class BookDetailViewModel: ObservableObject {
    @Published private(set) var book: BookAssetEntity?
    @Published private(set) var selfProgressText: String = "Not started"
    @Published private(set) var partnerProgressText: String?
    @Published private(set) var sharedBookId: String?
    @Published private(set) var recentActivityText: String = "Shared activity will appear after the first interaction."
    @Published var errorMessage: String?

    let bookAssetId: String

    private let userRepository: any UserRepository
    private let relationRepository: any RelationRepository
    private let libraryRepository: any LibraryRepository
    private let sharedBookRepository: any SharedBookRepository
    private let readingProgressRepository: any ReadingProgressRepository
    private let timelineRepository: any TimelineRepository
    private let parserService: TXTParserService

    init(
        bookAssetId: String,
        userRepository: any UserRepository,
        relationRepository: any RelationRepository,
        libraryRepository: any LibraryRepository,
        sharedBookRepository: any SharedBookRepository,
        readingProgressRepository: any ReadingProgressRepository,
        timelineRepository: any TimelineRepository,
        parserService: TXTParserService
    ) {
        self.bookAssetId = bookAssetId
        self.userRepository = userRepository
        self.relationRepository = relationRepository
        self.libraryRepository = libraryRepository
        self.sharedBookRepository = sharedBookRepository
        self.readingProgressRepository = readingProgressRepository
        self.timelineRepository = timelineRepository
        self.parserService = parserService
    }

    func load() {
        do {
            let user = try userRepository.ensureCurrentUserSeed()
            guard let book = try libraryRepository.fetchBookAsset(id: bookAssetId) else {
                throw RepositoryError.notFound
            }
            self.book = book

            let personalProgress = try readingProgressRepository.fetchProgress(bookAssetId: book.id, userId: user.id)
            selfProgressText = progressText(for: personalProgress?.progressFraction)

            if let relation = try relationRepository.fetchCurrentRelation(), relation.status == .active {
                let sharedBook = try sharedBookRepository.fetchSharedBook(bookAssetId: book.id, relationId: relation.id)
                sharedBookId = sharedBook?.id

                if let sharedBookId, let partnerUserId = relation.partnerUserId {
                    let partnerProgress = try readingProgressRepository.fetchProgress(sharedBookId: sharedBookId, userId: partnerUserId)
                    partnerProgressText = partnerProgress.map { "Partner: \(progressText(for: $0.progressFraction))" } ?? "Partner has not started yet."
                    recentActivityText = try timelineRepository.fetchEvents(sharedBookId: sharedBookId).first?.previewText ?? recentActivityText
                } else {
                    partnerProgressText = nil
                }
            } else {
                sharedBookId = nil
                partnerProgressText = nil
            }

            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func createSharedReading() {
        do {
            let user = try userRepository.ensureCurrentUserSeed()
            guard let relation = try relationRepository.fetchCurrentRelation(), relation.status == .active else {
                throw RepositoryError.invalidState("Create or join a relation before starting shared reading.")
            }
            guard let book else {
                throw RepositoryError.notFound
            }

            let sharedBook = try sharedBookRepository.createSharedBook(
                SharedBookDraft(
                    relationId: relation.id,
                    bookAssetId: book.id,
                    createdByUserId: user.id,
                    titleSnapshot: book.title
                )
            )
            sharedBookId = sharedBook.id
            try timelineRepository.recordEvent(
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
                    previewText: "\(user.displayName) opened shared reading for \(book.title)."
                )
            )
            recentActivityText = "Shared reading is ready."
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func retryParse() {
        do {
            guard let book else { throw RepositoryError.notFound }
            let url = URL(fileURLWithPath: book.localFilePath)
            let rawContent = try String(contentsOf: url, encoding: .utf8)
            try libraryRepository.updateParseStatus(bookAssetId: book.id, status: .parsing, errorMessage: nil)
            let parsedBook = parserService.parse(content: rawContent, title: book.title)
            try libraryRepository.saveParsedContent(bookAssetId: book.id, parsedBook: parsedBook)
            load()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func progressText(for fraction: Double?) -> String {
        guard let fraction else { return "Not started" }
        return "\(Int((fraction * 100).rounded()))% read"
    }
}
