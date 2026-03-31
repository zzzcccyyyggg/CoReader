import Combine
import Foundation

struct ContinueReadingCardModel: Equatable {
    let title: String
    let subtitle: String
    let context: ReaderLaunchContext
}

struct LatestActivityCardModel: Equatable {
    let title: String
    let subtitle: String
    let sharedBookId: String?
    let bookAssetId: String?
}

@MainActor
final class HomeViewModel: ObservableObject {
    @Published private(set) var continueReading: ContinueReadingCardModel?
    @Published private(set) var latestActivity: LatestActivityCardModel?
    @Published private(set) var unreadSummaryText: String?
    @Published private(set) var weeklySummaryText: String = "Shared moments will appear once you start reading together."
    @Published private(set) var hasActiveRelation = false
    @Published private(set) var activeSharedBookId: String?
    @Published var errorMessage: String?

    private let userRepository: any UserRepository
    private let relationRepository: any RelationRepository
    private let libraryRepository: any LibraryRepository
    private let sharedBookRepository: any SharedBookRepository
    private let readingProgressRepository: any ReadingProgressRepository
    private let timelineRepository: any TimelineRepository
    private let notificationRepository: any NotificationRepository

    init(
        userRepository: any UserRepository,
        relationRepository: any RelationRepository,
        libraryRepository: any LibraryRepository,
        sharedBookRepository: any SharedBookRepository,
        readingProgressRepository: any ReadingProgressRepository,
        timelineRepository: any TimelineRepository,
        notificationRepository: any NotificationRepository
    ) {
        self.userRepository = userRepository
        self.relationRepository = relationRepository
        self.libraryRepository = libraryRepository
        self.sharedBookRepository = sharedBookRepository
        self.readingProgressRepository = readingProgressRepository
        self.timelineRepository = timelineRepository
        self.notificationRepository = notificationRepository
    }

    func load() {
        do {
            let user = try userRepository.ensureCurrentUserSeed()
            let relation = try relationRepository.fetchCurrentRelation()
            hasActiveRelation = relation?.status == .active

            if let relation, relation.status == .active {
                let sharedBooks = try sharedBookRepository.fetchSharedBooks(relationId: relation.id)
                activeSharedBookId = sharedBooks.first?.id
                weeklySummaryText = makeWeeklySummaryText(sharedBooks: sharedBooks)
            } else {
                activeSharedBookId = nil
                weeklySummaryText = "Add a private relation when you are ready to turn solo reading into a shared memory."
            }

            if let progress = try readingProgressRepository.fetchLatestProgress(userId: user.id) {
                let title = try titleForProgress(progress)
                let fallbackBookId: String
                if let sharedBookId = progress.sharedBookId,
                   let sharedBook = try sharedBookRepository.fetchSharedBook(id: sharedBookId) {
                    fallbackBookId = sharedBook.bookAssetId
                } else {
                    fallbackBookId = ""
                }
                continueReading = ContinueReadingCardModel(
                    title: title,
                    subtitle: "Resume from paragraph \(progress.paragraphIndex + 1)",
                    context: ReaderLaunchContext(
                        bookAssetId: progress.bookAssetId ?? fallbackBookId,
                        sharedBookId: progress.sharedBookId
                    )
                )
            } else {
                continueReading = nil
            }

            let latestEvent = try timelineRepository.fetchEvents(sharedBookId: activeSharedBookId).first
            if let latestEvent {
                latestActivity = LatestActivityCardModel(
                    title: try titleForEvent(latestEvent),
                    subtitle: latestEvent.previewText,
                    sharedBookId: latestEvent.sharedBookId,
                    bookAssetId: latestEvent.bookAssetId
                )
            } else {
                latestActivity = nil
            }

            let unreadCount = try notificationRepository.fetchUnreadNotifications(userId: user.id).count
            unreadSummaryText = unreadCount == 0 ? nil : "\(unreadCount) shared updates are waiting for you."
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func makeWeeklySummaryText(sharedBooks: [SharedBookEntity]) -> String {
        let activeCount = sharedBooks.filter { $0.status == .active }.count
        switch activeCount {
        case 0:
            return "No shared books yet. Turn one of your personal books into a reading space for two."
        case 1:
            return "You have 1 shared book open this week."
        default:
            return "You have \(activeCount) shared books open this week."
        }
    }

    private func titleForProgress(_ progress: ReadingProgressEntity) throws -> String {
        if let bookAssetId = progress.bookAssetId,
           let book = try libraryRepository.fetchBookAsset(id: bookAssetId) {
            return book.title
        }

        if let sharedBookId = progress.sharedBookId,
           let sharedBook = try sharedBookRepository.fetchSharedBook(id: sharedBookId),
           let book = try libraryRepository.fetchBookAsset(id: sharedBook.bookAssetId) {
            return book.title
        }

        return "Continue Reading"
    }

    private func titleForEvent(_ event: ReadingEventEntity) throws -> String {
        if let bookAssetId = event.bookAssetId,
           let book = try libraryRepository.fetchBookAsset(id: bookAssetId) {
            return book.title
        }

        if let sharedBookId = event.sharedBookId,
           let sharedBook = try sharedBookRepository.fetchSharedBook(id: sharedBookId),
           let book = try libraryRepository.fetchBookAsset(id: sharedBook.bookAssetId) {
            return book.title
        }

        return "Shared Activity"
    }
}
