import SwiftUI

struct BookDetailView: View {
    @EnvironmentObject private var router: RouterPath
    @StateObject private var viewModel: BookDetailViewModel

    init(viewModel: BookDetailViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                if let book = viewModel.book {
                    DetailCard(title: "Book", body: book.title, secondary: parseStateText(for: book))
                    DetailCard(title: "Your Progress", body: viewModel.selfProgressText, secondary: book.paragraphCount > 0 ? "\(book.paragraphCount) paragraphs ready" : "Waiting for parsing")

                    if let partnerProgressText = viewModel.partnerProgressText {
                        DetailCard(title: "Partner Progress", body: partnerProgressText, secondary: viewModel.recentActivityText)
                    }

                    Button("Continue Reading") {
                        router.navigate(
                            to: .reader(
                                ReaderLaunchContext(
                                    bookAssetId: book.id,
                                    sharedBookId: viewModel.sharedBookId
                                )
                            )
                        )
                    }
                    .buttonStyle(.borderedProminent)

                    if viewModel.sharedBookId == nil {
                        Button("Start Shared Reading") {
                            viewModel.createSharedReading()
                        }
                        .buttonStyle(.bordered)
                    } else if let sharedBookId = viewModel.sharedBookId {
                        Button("View Timeline") {
                            router.navigate(to: .timeline(sharedBookId))
                        }
                        .buttonStyle(.bordered)
                    }

                    if book.parseStatus == .failed {
                        Button("Retry Parse") {
                            viewModel.retryParse()
                        }
                        .buttonStyle(.bordered)
                    }
                }
            }
            .padding()
        }
        .navigationTitle(viewModel.book?.title ?? "Book")
        .task { viewModel.load() }
        .alert("Book Detail Notice", isPresented: alertBinding) {
            Button("OK") { viewModel.errorMessage = nil }
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
    }

    private func parseStateText(for book: BookAssetEntity) -> String {
        switch book.parseStatus {
        case .pending:
            return "Ready to parse"
        case .parsing:
            return "Parsing in progress"
        case .parsed:
            return "Parsed successfully"
        case .failed:
            return book.parseErrorMessage ?? "Parsing failed"
        }
    }

    private var alertBinding: Binding<Bool> {
        Binding(
            get: { viewModel.errorMessage != nil },
            set: { if !$0 { viewModel.errorMessage = nil } }
        )
    }
}

private struct DetailCard: View {
    let title: String
    let body: String
    let secondary: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title.uppercased())
                .font(.caption)
                .foregroundStyle(.secondary)

            Text(body)
                .font(.headline)

            Text(secondary)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color(uiColor: .secondarySystemBackground))
        )
    }
}
