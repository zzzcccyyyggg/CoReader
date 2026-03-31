import SwiftUI
import UniformTypeIdentifiers

struct LibraryView: View {
    @EnvironmentObject private var router: RouterPath

    @StateObject private var viewModel: LibraryViewModel
    @StateObject private var importViewModel: ImportBookViewModel
    @State private var isShowingImporter = false

    init(viewModel: LibraryViewModel, importViewModel: ImportBookViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
        _importViewModel = StateObject(wrappedValue: importViewModel)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                Picker("Shelf", selection: $viewModel.selectedSegment) {
                    ForEach(LibrarySegment.allCases) { segment in
                        Text(segment.rawValue).tag(segment)
                    }
                }
                .pickerStyle(.segmented)

                if activeBooks.isEmpty {
                    EmptyStateView(
                        title: emptyStateTitle,
                        message: emptyStateMessage,
                        buttonTitle: viewModel.selectedSegment == .personal ? "Import TXT Book" : nil
                    ) {
                        isShowingImporter = true
                    }
                } else {
                    LazyVStack(spacing: 12) {
                        ForEach(activeBooks) { book in
                            Button {
                                router.navigate(to: .bookDetail(book.bookAssetId))
                            } label: {
                                BookCardView(book: book)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
            .padding()
        }
        .navigationTitle("Library")
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Import") {
                    isShowingImporter = true
                }
            }
        }
        .fileImporter(isPresented: $isShowingImporter, allowedContentTypes: [.plainText]) { result in
            switch result {
            case .success(let url):
                importViewModel.importDocument(from: url)
                viewModel.load()
                if let bookId = importViewModel.lastImportedBookId {
                    router.navigate(to: .bookDetail(bookId))
                }
            case .failure(let error):
                importViewModel.errorMessage = error.localizedDescription
            }
        }
        .task { viewModel.load() }
        .refreshable { viewModel.load() }
        .overlay {
            if importViewModel.isLoading {
                ProgressView("Importing book...")
                    .padding()
                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 14))
            }
        }
        .alert("Library Notice", isPresented: alertBinding) {
            Button("OK") {
                viewModel.errorMessage = nil
                importViewModel.errorMessage = nil
            }
        } message: {
            Text(viewModel.errorMessage ?? importViewModel.errorMessage ?? "")
        }
    }

    private var activeBooks: [LibraryBookCard] {
        viewModel.selectedSegment == .personal ? viewModel.personalBooks : viewModel.sharedBooks
    }

    private var emptyStateTitle: String {
        viewModel.selectedSegment == .personal ? "Your shelf is still quiet" : "Shared memories start small"
    }

    private var emptyStateMessage: String {
        viewModel.selectedSegment == .personal
            ? "Import a txt book from Files to build your personal shelf."
            : "Create a relation and share one of your personal books to begin reading together."
    }

    private var alertBinding: Binding<Bool> {
        Binding(
            get: { viewModel.errorMessage != nil || importViewModel.errorMessage != nil },
            set: { if !$0 { viewModel.errorMessage = nil; importViewModel.errorMessage = nil } }
        )
    }
}

private struct BookCardView: View {
    let book: LibraryBookCard

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(book.title)
                .font(.headline)
                .foregroundStyle(.primary)

            Text(book.subtitle)
                .font(.subheadline)
                .foregroundStyle(.secondary)

            HStack {
                Text(book.progressText)
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Spacer()

                Text(book.parseStatus.rawValue.capitalized)
                    .font(.caption.weight(.medium))
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(.secondary.opacity(0.12), in: Capsule())
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color(uiColor: .secondarySystemBackground))
        )
    }
}
