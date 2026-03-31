import SwiftUI

struct ProfileView: View {
    @EnvironmentObject private var settingsStore: AppSettingsStore

    @StateObject private var viewModel: ProfileViewModel
    @StateObject private var relationViewModel: RelationViewModel

    init(viewModel: ProfileViewModel, relationViewModel: RelationViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
        _relationViewModel = StateObject(wrappedValue: relationViewModel)
    }

    var body: some View {
        Form {
            Section("Profile") {
                TextField("Display name", text: $viewModel.displayName)
                Button("Save Name") {
                    viewModel.saveDisplayName()
                }
            }

            Section("Relation") {
                Text(relationViewModel.relationStatusText)
                    .foregroundStyle(.secondary)

                if !relationViewModel.currentInviteCode.isEmpty {
                    LabeledContent("Invite Code", value: relationViewModel.currentInviteCode)
                }

                TextField("Partner name", text: $relationViewModel.partnerName)
                TextField("Invite code", text: $relationViewModel.inviteCodeInput)
                    .textInputAutocapitalization(.characters)

                Button("Generate Invite Code") {
                    relationViewModel.generateInviteCode()
                }

                Button("Join Relation") {
                    relationViewModel.bindRelation()
                }
            }

            Section("Reader Preferences") {
                VStack(alignment: .leading) {
                    Text("Font Size: \(Int(settingsStore.readerSettings.fontSize))")
                    Slider(
                        value: Binding(
                            get: { settingsStore.readerSettings.fontSize },
                            set: { settingsStore.readerSettings.fontSize = $0 }
                        ),
                        in: 14...28
                    )
                }

                VStack(alignment: .leading) {
                    Text("Line Spacing: \(Int(settingsStore.readerSettings.lineSpacing))")
                    Slider(
                        value: Binding(
                            get: { settingsStore.readerSettings.lineSpacing },
                            set: { settingsStore.readerSettings.lineSpacing = $0 }
                        ),
                        in: 4...16
                    )
                }

                Picker("Theme", selection: Binding(
                    get: { settingsStore.readerSettings.theme },
                    set: { settingsStore.readerSettings.theme = $0 }
                )) {
                    ForEach(ReaderBackgroundTheme.allCases) { theme in
                        Text(theme.rawValue.capitalized).tag(theme)
                    }
                }
            }

            Section("Notifications") {
                Toggle("New shared message", isOn: Binding(
                    get: { settingsStore.notificationSettings.notifyOnNewMessage },
                    set: { settingsStore.notificationSettings.notifyOnNewMessage = $0 }
                ))
                Toggle("Reply received", isOn: Binding(
                    get: { settingsStore.notificationSettings.notifyOnReply },
                    set: { settingsStore.notificationSettings.notifyOnReply = $0 }
                ))
                Toggle("Reading reminder", isOn: Binding(
                    get: { settingsStore.notificationSettings.notifyOnReadingReminder },
                    set: { settingsStore.notificationSettings.notifyOnReadingReminder = $0 }
                ))
            }

            Section("Privacy Defaults") {
                Toggle("Prefer private notes", isOn: Binding(
                    get: { settingsStore.privacyDefaults.preferPrivateNotes },
                    set: { settingsStore.privacyDefaults.preferPrivateNotes = $0 }
                ))
                Toggle("Auto-mark shared notes as read", isOn: Binding(
                    get: { settingsStore.privacyDefaults.markSharedMessagesAsReadAutomatically },
                    set: { settingsStore.privacyDefaults.markSharedMessagesAsReadAutomatically = $0 }
                ))
            }
        }
        .navigationTitle("Profile")
        .task {
            viewModel.load()
            relationViewModel.load()
        }
        .alert("Profile Notice", isPresented: alertBinding) {
            Button("OK") {
                viewModel.errorMessage = nil
                relationViewModel.errorMessage = nil
            }
        } message: {
            Text(viewModel.errorMessage ?? relationViewModel.errorMessage ?? "")
        }
    }

    private var alertBinding: Binding<Bool> {
        Binding(
            get: { viewModel.errorMessage != nil || relationViewModel.errorMessage != nil },
            set: { if !$0 { viewModel.errorMessage = nil; relationViewModel.errorMessage = nil } }
        )
    }
}
