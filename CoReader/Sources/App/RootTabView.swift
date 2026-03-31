import SwiftUI

struct RootTabView: View {
    @EnvironmentObject private var appEnvironment: AppEnvironment

    @State private var selectedTab: AppTab = .home
    @StateObject private var homeRouter = RouterPath()
    @StateObject private var libraryRouter = RouterPath()
    @StateObject private var sharedRouter = RouterPath()
    @StateObject private var profileRouter = RouterPath()

    var body: some View {
        TabView(selection: $selectedTab) {
            navigationRoot(tab: .home, router: homeRouter)
            navigationRoot(tab: .library, router: libraryRouter)
            navigationRoot(tab: .shared, router: sharedRouter)
            navigationRoot(tab: .profile, router: profileRouter)
        }
    }

    private func navigationRoot(tab: AppTab, router: RouterPath) -> some View {
        NavigationStack(
            path: Binding(
                get: { router.path },
                set: { router.path = $0 }
            )
        ) {
            rootView(for: tab)
                .navigationDestination(for: Route.self) { route in
                    destinationView(for: route)
                }
                .sheet(item: Binding(
                    get: { router.presentedSheet },
                    set: { router.presentedSheet = $0 }
                )) { sheet in
                    switch sheet {
                    case .relationFlow:
                        RelationQuickSheet(
                            viewModel: RelationViewModel(
                                userRepository: appEnvironment.userRepository,
                                relationRepository: appEnvironment.relationRepository
                            )
                        )
                    }
                }
        }
        .environmentObject(router)
        .tabItem { tab.label }
        .tag(tab)
    }

    @ViewBuilder
    private func rootView(for tab: AppTab) -> some View {
        switch tab {
        case .home:
            HomeView(
                viewModel: HomeViewModel(
                    userRepository: appEnvironment.userRepository,
                    relationRepository: appEnvironment.relationRepository,
                    libraryRepository: appEnvironment.libraryRepository,
                    sharedBookRepository: appEnvironment.sharedBookRepository,
                    readingProgressRepository: appEnvironment.readingProgressRepository,
                    timelineRepository: appEnvironment.timelineRepository,
                    notificationRepository: appEnvironment.notificationRepository
                )
            )
        case .library:
            LibraryView(
                viewModel: LibraryViewModel(
                    userRepository: appEnvironment.userRepository,
                    relationRepository: appEnvironment.relationRepository,
                    libraryRepository: appEnvironment.libraryRepository,
                    sharedBookRepository: appEnvironment.sharedBookRepository,
                    readingProgressRepository: appEnvironment.readingProgressRepository
                ),
                importViewModel: ImportBookViewModel(
                    userRepository: appEnvironment.userRepository,
                    libraryRepository: appEnvironment.libraryRepository,
                    documentImportService: appEnvironment.documentImportService,
                    parserService: appEnvironment.parserService
                )
            )
        case .shared:
            SharedTimelineView(
                viewModel: SharedTimelineViewModel(
                    sharedBookId: nil,
                    libraryRepository: appEnvironment.libraryRepository,
                    sharedBookRepository: appEnvironment.sharedBookRepository,
                    timelineRepository: appEnvironment.timelineRepository
                )
            )
        case .profile:
            ProfileView(
                viewModel: ProfileViewModel(
                    userRepository: appEnvironment.userRepository,
                    settingsStore: appEnvironment.settingsStore
                ),
                relationViewModel: RelationViewModel(
                    userRepository: appEnvironment.userRepository,
                    relationRepository: appEnvironment.relationRepository
                )
            )
        }
    }

    @ViewBuilder
    private func destinationView(for route: Route) -> some View {
        switch route {
        case .bookDetail(let bookAssetId):
            BookDetailView(
                viewModel: BookDetailViewModel(
                    bookAssetId: bookAssetId,
                    userRepository: appEnvironment.userRepository,
                    relationRepository: appEnvironment.relationRepository,
                    libraryRepository: appEnvironment.libraryRepository,
                    sharedBookRepository: appEnvironment.sharedBookRepository,
                    readingProgressRepository: appEnvironment.readingProgressRepository,
                    timelineRepository: appEnvironment.timelineRepository,
                    parserService: appEnvironment.parserService
                )
            )
        case .reader(let launchContext):
            ReaderView(
                viewModel: ReaderViewModel(
                    launchContext: launchContext,
                    userRepository: appEnvironment.userRepository,
                    relationRepository: appEnvironment.relationRepository,
                    libraryRepository: appEnvironment.libraryRepository,
                    sharedBookRepository: appEnvironment.sharedBookRepository,
                    readingProgressRepository: appEnvironment.readingProgressRepository,
                    annotationRepository: appEnvironment.annotationRepository,
                    timelineRepository: appEnvironment.timelineRepository
                )
            )
        case .timeline(let sharedBookId):
            SharedTimelineView(
                viewModel: SharedTimelineViewModel(
                    sharedBookId: sharedBookId,
                    libraryRepository: appEnvironment.libraryRepository,
                    sharedBookRepository: appEnvironment.sharedBookRepository,
                    timelineRepository: appEnvironment.timelineRepository
                )
            )
        }
    }
}
