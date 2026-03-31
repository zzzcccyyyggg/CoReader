import Foundation
import SwiftData

@MainActor
final class SwiftDataRelationRepository: RelationRepository {
    private let database: LocalDatabase

    init(database: LocalDatabase) {
        self.database = database
    }

    func fetchCurrentRelation() throws -> RelationEntity? {
        let descriptor = FetchDescriptor<RelationEntity>(
            sortBy: [SortDescriptor(\.updatedAt, order: .reverse)]
        )
        return try database.modelContext.fetch(descriptor).first
    }

    func generateInviteCode(for userId: String) throws -> String {
        let inviteCode = Self.makeInviteCode()
        if let relation = try fetchCurrentRelation() {
            relation.ownerUserId = userId
            relation.inviteCode = inviteCode
            relation.status = .pending
            relation.updatedAt = .now
            relation.syncState = .modified
        } else {
            let relation = RelationEntity(
                ownerUserId: userId,
                inviteCode: inviteCode,
                partnerDisplayName: "",
                status: .pending
            )
            database.modelContext.insert(relation)
        }

        try database.save()
        return inviteCode
    }

    func bindRelation(ownerUserId: String, inviteCode: String, partnerDisplayName: String) throws -> RelationEntity {
        let relation = try fetchCurrentRelation() ?? RelationEntity(
            ownerUserId: ownerUserId,
            inviteCode: inviteCode,
            partnerDisplayName: partnerDisplayName,
            status: .active
        )

        if relation.modelContext == nil {
            database.modelContext.insert(relation)
        }

        relation.ownerUserId = ownerUserId
        relation.inviteCode = inviteCode
        relation.partnerDisplayName = partnerDisplayName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "Partner" : partnerDisplayName
        relation.partnerUserId = relation.partnerUserId ?? "partner-\(inviteCode.lowercased())"
        relation.status = .active
        relation.updatedAt = .now
        relation.syncState = .modified

        if let partnerUserId = relation.partnerUserId, try fetchPartnerUser(id: partnerUserId) == nil {
            let partner = UserProfileEntity(id: partnerUserId, displayName: relation.partnerDisplayName, isCurrentUser: false)
            database.modelContext.insert(partner)
        }

        try database.save()
        return relation
    }

    private func fetchPartnerUser(id: String) throws -> UserProfileEntity? {
        let descriptor = FetchDescriptor<UserProfileEntity>(
            predicate: #Predicate { profile in
                profile.id == id
            }
        )
        return try database.modelContext.fetch(descriptor).first
    }

    private static func makeInviteCode() -> String {
        let characters = Array("ABCDEFGHJKLMNPQRSTUVWXYZ23456789")
        return String((0..<6).map { _ in characters.randomElement() ?? "A" })
    }
}
