import Combine
import Foundation

@MainActor
final class ProfileViewModel: ObservableObject {
    @Published var displayName: String = ""
    @Published private(set) var relationSummary: String = "No active relation"
    @Published var errorMessage: String?

    private let userRepository: any UserRepository
    private let settingsStore: AppSettingsStore

    init(
        userRepository: any UserRepository,
        settingsStore: AppSettingsStore
    ) {
        self.userRepository = userRepository
        self.settingsStore = settingsStore
    }

    var currentReaderSettings: ReaderSettings {
        settingsStore.readerSettings
    }

    func load() {
        do {
            let user = try userRepository.ensureCurrentUserSeed()
            displayName = user.displayName
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func saveDisplayName() {
        do {
            let updatedUser = try userRepository.updateDisplayName(displayName)
            displayName = updatedUser.displayName
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
