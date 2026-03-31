import SwiftUI

enum ParagraphComposerAction: String, CaseIterable, Identifiable {
    case highlight = "Highlight"
    case privateNote = "Private Note"
    case sharedMessage = "Shared Message"

    var id: String { rawValue }
}

struct ParagraphActionSheet: View {
    @Environment(\.dismiss) private var dismiss

    let context: ParagraphContext
    let onSubmit: (ParagraphComposerAction, String) -> Void

    @State private var selectedAction: ParagraphComposerAction = .highlight
    @State private var textDraft: String = ""

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 16) {
                Text(context.paragraphText)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(5)

                Picker("Action", selection: $selectedAction) {
                    ForEach(ParagraphComposerAction.allCases) { action in
                        Text(action.rawValue).tag(action)
                    }
                }
                .pickerStyle(.segmented)

                if selectedAction != .highlight {
                    TextEditor(text: $textDraft)
                        .frame(minHeight: 140)
                        .padding(8)
                        .background(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .fill(Color(uiColor: .secondarySystemBackground))
                        )
                }

                Spacer()
            }
            .padding()
            .navigationTitle("Paragraph Actions")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") {
                        onSubmit(selectedAction, textDraft.trimmingCharacters(in: .whitespacesAndNewlines))
                        dismiss()
                    }
                    .disabled(selectedAction != .highlight && textDraft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
        }
    }
}
