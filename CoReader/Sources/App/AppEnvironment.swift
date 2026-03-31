import SwiftData
import SwiftUI

@MainActor
final class AppEnvironment: ObservableObject {
    let modelContainer: ModelContainer
    let database: LocalDatabase

    let userRepository: any UserRepository
    let relationRepository: any RelationRepository
    let libraryRepository: any LibraryRepository
    let sharedBookRepository: any SharedBookRepository
    let readingProgressRepository: any ReadingProgressRepository
    let annotationRepository: any AnnotationRepository
    let timelineRepository: any TimelineRepository
    let notificationRepository: any NotificationRepository

    let documentImportService: DocumentImportService
    let parserService: TXTParserService
    let settingsStore: AppSettingsStore

    @Published private(set) var currentUser: UserProfileEntity?
    @Published private(set) var currentRelation: RelationEntity?

    init(inMemory: Bool = false) {
        do {
            let container = try ModelContainerFactory.make(inMemory: inMemory)
            self.modelContainer = container
            let database = LocalDatabase(modelContainer: container)
            self.database = database

            let userRepository = SwiftDataUserRepository(database: database)
            let relationRepository = SwiftDataRelationRepository(database: database)
            let libraryRepository = SwiftDataLibraryRepository(database: database)
            let sharedBookRepository = SwiftDataSharedBookRepository(database: database)
            let readingProgressRepository = SwiftDataReadingProgressRepository(database: database)
            let annotationRepository = SwiftDataAnnotationRepository(database: database)
            let timelineRepository = SwiftDataTimelineRepository(database: database)
            let notificationRepository = SwiftDataNotificationRepository(database: database)

            self.userRepository = userRepository
            self.relationRepository = relationRepository
            self.libraryRepository = libraryRepository
            self.sharedBookRepository = sharedBookRepository
            self.readingProgressRepository = readingProgressRepository
            self.annotationRepository = annotationRepository
            self.timelineRepository = timelineRepository
            self.notificationRepository = notificationRepository

            self.documentImportService = DocumentImportService()
            self.parserService = TXTParserService()
            self.settingsStore = AppSettingsStore()

            refreshSessionState()
        } catch {
            fatalError("Failed to initialize app environment: \(error.localizedDescription)")
        }
    }

    func refreshSessionState() {
        currentUser = try? userRepository.ensureCurrentUserSeed()
        currentRelation = try? relationRepository.fetchCurrentRelation()
    }
}
