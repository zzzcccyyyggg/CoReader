import SwiftUI

struct AnnotationDetailSheet: View {
    @Environment(\.dismiss) private var dismiss

    let context: ParagraphContext
    let onChanged: () -> Void

    @StateObject private var viewModel: AnnotationViewModel

    init(
        viewModel: AnnotationViewModel,
        context: ParagraphContext,
        onChanged: @escaping () -> Void
    ) {
        self.context = context
        self.onChanged = onChanged
        _viewModel = StateObject(wrappedValue: viewModel)
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        Text(context.paragraphText)
                            .font(.body)
                            .padding()
                            .background(
                                RoundedRectangle(cornerRadius: 16, style: .continuous)
                                    .fill(Color(uiColor: .secondarySystemBackground))
                            )

                        if viewModel.threads.isEmpty {
                            EmptyStateView(
                                title: "No notes yet",
                                message: "This paragraph is ready for a quiet note or a shared message."
                            )
                        } else {
                            ForEach(viewModel.threads) { thread in
                                VStack(alignment: .leading, spacing: 10) {
                                    Text(thread.annotation.type.rawValue)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)

                                    Text(thread.annotation.body)
                                        .font(.body)

                                    Text(thread.annotation.createdAt.formatted(date: .abbreviated, time: .shortened))
                                        .font(.caption)
                                        .foregroundStyle(.secondary)

                                    ForEach(thread.replies) { reply in
                                        VStack(alignment: .leading, spacing: 4) {
                                            Text(reply.body)
                                                .font(.subheadline)
                                            Text(reply.createdAt.formatted(date: .omitted, time: .shortened))
                                                .font(.caption2)
                                                .foregroundStyle(.secondary)
                                        }
                                        .padding(.leading, 12)
                                    }

                                    Button("Reply") {
                                        viewModel.replyTargetAnnotationId = thread.annotation.id
                                    }
                                    .font(.caption.weight(.medium))
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding()
                                .background(
                                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                                        .fill(Color(uiColor: .secondarySystemBackground))
                                )
                            }
                        }
                    }
                    .padding()
                }

                if let replyTargetAnnotationId = viewModel.replyTargetAnnotationId {
                    VStack(spacing: 8) {
                        TextField("Write a reply", text: $viewModel.replyDraftText, axis: .vertical)
                            .textFieldStyle(.roundedBorder)
                        HStack {
                            Button("Cancel") {
                                viewModel.replyTargetAnnotationId = nil
                                viewModel.replyDraftText = ""
                            }
                            Spacer()
                            Button("Send Reply") {
                                viewModel.createReply(
                                    text: viewModel.replyDraftText.trimmingCharacters(in: .whitespacesAndNewlines),
                                    annotationId: replyTargetAnnotationId,
                                    context: context
                                )
                                onChanged()
                            }
                            .disabled(viewModel.replyDraftText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                        }
                    }
                    .padding()
                    .background(.ultraThinMaterial)
                }
            }
            .navigationTitle("Paragraph Notes")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
            .task { viewModel.load(context: context) }
            .alert("Annotation Notice", isPresented: alertBinding) {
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
