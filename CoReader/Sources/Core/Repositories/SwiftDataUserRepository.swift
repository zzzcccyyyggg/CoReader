import Foundation
import SwiftData

@MainActor
final class SwiftDataUserRepository: UserRepository {
    private let database: LocalDatabase

    init(database: LocalDatabase) {
        self.database = database
    }

    func ensureCurrentUserSeed() throws -> UserProfileEntity {
        if let current = try? fetchCurrentUser() {
            return current
        }

        let user = UserProfileEntity(displayName: "You", isCurrentUser: true)
        database.modelContext.insert(user)
        try database.save()
        return user
    }

    func fetchCurrentUser() throws -> UserProfileEntity {
        let descriptor = FetchDescriptor<UserProfileEntity>(
            predicate: #Predicate { profile in
                profile.isCurrentUser == true
            }
        )

        guard let user = try database.modelContext.fetch(descriptor).first else {
            throw RepositoryError.notFound
        }
        return user
    }

    func fetchUser(id: String) throws -> UserProfileEntity? {
        let descriptor = FetchDescriptor<UserProfileEntity>(
            predicate: #Predicate { profile in
                profile.id == id
            }
        )
        return try database.modelContext.fetch(descriptor).first
    }

    func updateDisplayName(_ displayName: String) throws -> UserProfileEntity {
        let trimmed = displayName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else {
            return try fetchCurrentUser()
        }

        let user = try fetchCurrentUser()
        user.displayName = trimmed
        user.updatedAt = .now
        user.syncState = .modified
        try database.save()
        return user
    }
}
