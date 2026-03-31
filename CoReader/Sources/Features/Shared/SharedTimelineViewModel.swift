import Combine
import Foundation

struct TimelineItemViewData: Identifiable {
    let id: String
    let title: String
    let subtitle: String
    let bookAssetId: String?
    let sharedBookId: String?
    let date: Date
}

struct TimelineDayGroup: Identifiable {
    let id: String
    let title: String
    let items: [TimelineItemViewData]
}

@MainActor
final class SharedTimelineViewModel: ObservableObject {
    @Published private(set) var groups: [TimelineDayGroup] = []
    @Published var errorMessage: String?

    private let sharedBookId: String?
    private let libraryRepository: any LibraryRepository
    private let sharedBookRepository: any SharedBookRepository
    private let timelineRepository: any TimelineRepository

    init(
        sharedBookId: String?,
        libraryRepository: any LibraryRepository,
        sharedBookRepository: any SharedBookRepository,
        timelineRepository: any TimelineRepository
    ) {
        self.sharedBookId = sharedBookId
        self.libraryRepository = libraryRepository
        self.sharedBookRepository = sharedBookRepository
        self.timelineRepository = timelineRepository
    }

    func load() {
        do {
            let events = try timelineRepository.fetchEvents(sharedBookId: sharedBookId)
            let items = try events.map { event in
                TimelineItemViewData(
                    id: event.id,
                    title: try title(for: event),
                    subtitle: displayText(for: event),
                    bookAssetId: event.bookAssetId ?? sharedBookBookId(for: event.sharedBookId),
                    sharedBookId: event.sharedBookId,
                    date: event.createdAt
                )
            }

            let formatter = DateFormatter()
            formatter.dateStyle = .medium
            formatter.timeStyle = .none

            let grouped = Dictionary(grouping: items) { formatter.string(from: $0.date) }
            let orderedKeys = grouped.keys.sorted { lhs, rhs in
                guard
                    let leftDate = formatter.date(from: lhs),
                    let rightDate = formatter.date(from: rhs)
                else { return lhs > rhs }
                return leftDate > rightDate
            }

            groups = orderedKeys.map { key in
                TimelineDayGroup(
                    id: key,
                    title: key,
                    items: grouped[key]?.sorted(by: { $0.date > $1.date }) ?? []
                )
            }
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func title(for event: ReadingEventEntity) throws -> String {
        if let bookAssetId = event.bookAssetId,
           let book = try libraryRepository.fetchBookAsset(id: bookAssetId) {
            return book.title
        }

        if let sharedBookId = event.sharedBookId,
           let sharedBook = try sharedBookRepository.fetchSharedBook(id: sharedBookId) {
            return sharedBook.titleSnapshot
        }

        return "Shared Reading"
    }

    private func displayText(for event: ReadingEventEntity) -> String {
        switch event.type {
        case .sharedBookCreated:
            return "Opened a shared book."
        case .progressUpdated:
            return event.previewText
        case .chapterCompleted:
            return "Completed a chapter."
        case .annotationCreated:
            return event.previewText
        case .annotationReplied:
            return event.previewText
        }
    }

    private func sharedBookBookId(for sharedBookId: String?) -> String? {
        guard let sharedBookId else { return nil }
        do {
            return try sharedBookRepository.fetchSharedBook(id: sharedBookId)?.bookAssetId
        } catch {
            return nil
        }
    }
}
