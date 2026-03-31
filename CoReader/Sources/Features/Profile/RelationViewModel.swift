import Combine
import Foundation

@MainActor
final class RelationViewModel: ObservableObject {
    @Published private(set) var relationStatusText: String = "No relation yet"
    @Published private(set) var currentInviteCode: String = ""
    @Published var partnerName: String = "Partner"
    @Published var inviteCodeInput: String = ""
    @Published var errorMessage: String?

    private let userRepository: any UserRepository
    private let relationRepository: any RelationRepository

    init(
        userRepository: any UserRepository,
        relationRepository: any RelationRepository
    ) {
        self.userRepository = userRepository
        self.relationRepository = relationRepository
    }

    func load() {
        do {
            if let relation = try relationRepository.fetchCurrentRelation() {
                relationStatusText = relation.status == .active ? "Active with \(relation.partnerDisplayName)" : "Invite ready"
                currentInviteCode = relation.inviteCode
                if !relation.partnerDisplayName.isEmpty {
                    partnerName = relation.partnerDisplayName
                }
            } else {
                relationStatusText = "No relation yet"
                currentInviteCode = ""
            }
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func generateInviteCode() {
        do {
            let user = try userRepository.ensureCurrentUserSeed()
            currentInviteCode = try relationRepository.generateInviteCode(for: user.id)
            relationStatusText = "Invite ready"
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func bindRelation() {
        do {
            let user = try userRepository.ensureCurrentUserSeed()
            let code = inviteCodeInput.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? currentInviteCode : inviteCodeInput
            guard !code.isEmpty else {
                throw RepositoryError.invalidState("Generate or enter an invite code first.")
            }
            let relation = try relationRepository.bindRelation(
                ownerUserId: user.id,
                inviteCode: code,
                partnerDisplayName: partnerName
            )
            relationStatusText = "Active with \(relation.partnerDisplayName)"
            currentInviteCode = relation.inviteCode
            inviteCodeInput = ""
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
