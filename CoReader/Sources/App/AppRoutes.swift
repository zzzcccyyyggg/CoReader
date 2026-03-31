import SwiftUI

enum AppTab: String, CaseIterable, Hashable, Identifiable {
    case home
    case library
    case shared
    case profile

    var id: String { rawValue }

    @ViewBuilder
    var label: some View {
        switch self {
        case .home:
            Label("Home", systemImage: "house")
        case .library:
            Label("Library", systemImage: "books.vertical")
        case .shared:
            Label("Shared", systemImage: "heart.text.square")
        case .profile:
            Label("Profile", systemImage: "person.crop.circle")
        }
    }
}

enum Route: Hashable {
    case bookDetail(String)
    case reader(ReaderLaunchContext)
    case timeline(String?)
}

enum SheetDestination: String, Identifiable {
    case relationFlow

    var id: String { rawValue }
}

@MainActor
final class RouterPath: ObservableObject {
    @Published var path: [Route] = []
    @Published var presentedSheet: SheetDestination?

    func navigate(to route: Route) {
        path.append(route)
    }
}
