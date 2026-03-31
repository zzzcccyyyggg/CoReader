import SwiftUI

struct RelationQuickSheet: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel: RelationViewModel

    init(viewModel: RelationViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Status") {
                    Text(viewModel.relationStatusText)
                        .foregroundStyle(.secondary)
                }

                Section("Invite") {
                    if !viewModel.currentInviteCode.isEmpty {
                        LabeledContent("Code", value: viewModel.currentInviteCode)
                    }
                    Button("Generate Invite Code") {
                        viewModel.generateInviteCode()
                    }
                }

                Section("Join") {
                    TextField("Partner name", text: $viewModel.partnerName)
                    TextField("Invite code", text: $viewModel.inviteCodeInput)
                        .textInputAutocapitalization(.characters)
                    Button("Join Relation") {
                        viewModel.bindRelation()
                    }
                }
            }
            .navigationTitle("Relation")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
            .task { viewModel.load() }
            .alert("Relation Notice", isPresented: alertBinding) {
                Button("OK") { viewModel.errorMessage = nil }
            } message: {
                Text(viewModel.errorMessage ?? "")
            }
        }
    }

    private var alertBinding: Binding<Bool> {
        Binding(
            get: { viewModel.errorMessage != nil },
            set: { if !$0 { viewModel.errorMessage = nil } }
        )
    }
}
