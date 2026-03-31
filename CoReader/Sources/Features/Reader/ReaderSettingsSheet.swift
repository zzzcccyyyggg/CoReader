import SwiftUI

struct ReaderSettingsSheet: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var settingsStore: AppSettingsStore

    var body: some View {
        NavigationStack {
            Form {
                Section("Typography") {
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
                }

                Section("Theme") {
                    Picker("Background", selection: Binding(
                        get: { settingsStore.readerSettings.theme },
                        set: { settingsStore.readerSettings.theme = $0 }
                    )) {
                        ForEach(ReaderBackgroundTheme.allCases) { theme in
                            Text(theme.rawValue.capitalized).tag(theme)
                        }
                    }
                }
            }
            .navigationTitle("Reader Settings")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}
