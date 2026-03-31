import Combine
import Foundation

struct LibraryBookCard: Identifiable, Hashable {
    let id: String
    let bookAssetId: String
    let sharedBookId: String?
    let title: String
    let subtitle: String
    let progressText: String
    let parseStatus: BookParseStatus
}

@MainActor
final class LibraryViewModel: ObservableObject {
    @Published var selectedSegment: LibrarySegment = .personal
    @Published private(set) var personalBooks: [LibraryBookCard] = []
    @Published private(set) var sharedBooks: [LibraryBookCard] = []
    @Published var errorMessage: String?

    private let userRepository: any UserRepository
    private let relationRepository: any RelationRepository
    private let libraryRepository: any LibraryRepository
    private let sharedBookRepository: any SharedBookRepository
    private let readingProgressRepository: any ReadingProgressRepository

    init(
        userRepository: any UserRepository,
        relationRepository: any RelationRepository,
        libraryRepository: any LibraryRepository,
        sharedBookRepository: any SharedBookRepository,
        readingProgressRepository: any ReadingProgressRepository
    ) {
        self.userRepository = userRepository
        self.relationRepository = relationRepository
        self.libraryRepository = libraryRepository
        self.sharedBookRepository = sharedBookRepository
        self.readingProgressRepository = readingProgressRepository
    }

    func load() {
        do {
            let user = try userRepository.ensureCurrentUserSeed()
            let personalBooks = try libraryRepository.fetchPersonalBooks(for: user.id)
            self.personalBooks = try personalBooks.map { book in
                let progress = try readingProgressRepository.fetchProgress(bookAssetId: book.id, userId: user.id)
                return LibraryBookCard(
                    id: book.id,
                    bookAssetId: book.id,
                    sharedBookId: nil,
                    title: book.title,
                    subtitle: "\(book.chapterCount) chapters • \(book.paragraphCount) paragraphs",
                    progressText: progressText(for: progress?.progressFraction),
                    parseStatus: book.parseStatus
                )
            }

            if let relation = try relationRepository.fetchCurrentRelation(), relation.status == .active {
                let sharedBooks = try sharedBookRepository.fetchSharedBooks(relationId: relation.id)
                self.sharedBooks = try sharedBooks.compactMap { sharedBook in
                    guard let book = try libraryRepository.fetchBookAsset(id: sharedBook.bookAssetId) else { return nil }
                    let progress = try readingProgressRepository.fetchProgress(sharedBookId: sharedBook.id, userId: user.id)
                    return LibraryBookCard(
                        id: sharedBook.id,
                        bookAssetId: book.id,
                        sharedBookId: sharedBook.id,
                        title: sharedBook.titleSnapshot,
                        subtitle: "Shared reading space",
                        progressText: progressText(for: progress?.progressFraction),
                        parseStatus: book.parseStatus
                    )
                }
            } else {
                sharedBooks = []
            }

            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func progressText(for fraction: Double?) -> String {
        guard let fraction else { return "Not started" }
        return "\(Int((fraction * 100).rounded()))% read"
    }
}
