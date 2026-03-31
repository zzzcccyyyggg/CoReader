import SwiftUI

struct SharedTimelineView: View {
    @EnvironmentObject private var router: RouterPath
    @StateObject private var viewModel: SharedTimelineViewModel

    init(viewModel: SharedTimelineViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }

    var body: some View {
        ScrollView {
            if viewModel.groups.isEmpty {
                EmptyStateView(
                    title: "No shared memories yet",
                    message: "Shared memories start from the first interaction. Leave a note, reply, or make progress together to begin."
                )
                .padding()
            } else {
                LazyVStack(alignment: .leading, spacing: 18) {
                    ForEach(viewModel.groups) { group in
                        VStack(alignment: .leading, spacing: 10) {
                            Text(group.title)
                                .font(.headline)

                            ForEach(group.items) { item in
                                Button {
                                    if let bookAssetId = item.bookAssetId {
                                        router.navigate(
                                            to: .reader(
                                                ReaderLaunchContext(
                                                    bookAssetId: bookAssetId,
                                                    sharedBookId: item.sharedBookId
                                                )
                                            )
                                        )
                                    }
                                } label: {
                                    VStack(alignment: .leading, spacing: 6) {
                                        Text(item.title)
                                            .font(.subheadline.weight(.semibold))
                                            .foregroundStyle(.primary)
                                        Text(item.subtitle)
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding()
                                    .background(
                                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                                            .fill(Color(uiColor: .secondarySystemBackground))
                                    )
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
                .padding()
            }
        }
        .navigationTitle("Shared")
        .task { viewModel.load() }
        .refreshable { viewModel.load() }
        .alert("Timeline Notice", isPresented: alertBinding) {
            Button("OK") { viewModel.errorMessage = nil }
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
    }

    private var alertBinding: Binding<Bool> {
        Binding(
            get: { viewModel.errorMessage != nil },
            set: { if !$0 { viewModel.errorMessage = nil } }
        )
    }
}
