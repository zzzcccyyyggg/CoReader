import Combine
import Foundation

@MainActor
final class AppSettingsStore: ObservableObject {
    @Published var readerSettings: ReaderSettings {
        didSet { persist(readerSettings, forKey: Keys.readerSettings) }
    }

    @Published var notificationSettings: NotificationSettings {
        didSet { persist(notificationSettings, forKey: Keys.notificationSettings) }
    }

    @Published var privacyDefaults: PrivacyDefaults {
        didSet { persist(privacyDefaults, forKey: Keys.privacyDefaults) }
    }

    private let userDefaults: UserDefaults

    init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
        self.readerSettings = Self.load(ReaderSettings.self, from: userDefaults, key: Keys.readerSettings) ?? ReaderSettings()
        self.notificationSettings = Self.load(NotificationSettings.self, from: userDefaults, key: Keys.notificationSettings) ?? NotificationSettings()
        self.privacyDefaults = Self.load(PrivacyDefaults.self, from: userDefaults, key: Keys.privacyDefaults) ?? PrivacyDefaults()
    }

    private func persist<T: Encodable>(_ value: T, forKey key: String) {
        guard let data = try? JSONEncoder().encode(value) else { return }
        userDefaults.set(data, forKey: key)
    }

    private static func load<T: Decodable>(_ type: T.Type, from userDefaults: UserDefaults, key: String) -> T? {
        guard let data = userDefaults.data(forKey: key) else { return nil }
        return try? JSONDecoder().decode(type, from: data)
    }
}

private enum Keys {
    static let readerSettings = "readerSettings"
    static let notificationSettings = "notificationSettings"
    static let privacyDefaults = "privacyDefaults"
}
