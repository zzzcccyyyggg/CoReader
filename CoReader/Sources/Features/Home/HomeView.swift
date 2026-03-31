import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var router: RouterPath
    @StateObject private var viewModel: HomeViewModel

    init(viewModel: HomeViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                if let continueReading = viewModel.continueReading {
                    Button {
                        router.navigate(to: .reader(continueReading.context))
                    } label: {
                        HomeCard(
                            title: "Continue Reading",
                            subtitle: continueReading.title,
                            body: continueReading.subtitle,
                            accent: .blue
                        )
                    }
                    .buttonStyle(.plain)
                }

                if let latestActivity = viewModel.latestActivity {
                    Button {
                        if let sharedBookId = latestActivity.sharedBookId {
                            router.navigate(to: .timeline(sharedBookId))
                        } else if let bookAssetId = latestActivity.bookAssetId {
                            router.navigate(to: .bookDetail(bookAssetId))
                        }
                    } label: {
                        HomeCard(
                            title: "Latest Activity",
                            subtitle: latestActivity.title,
                            body: latestActivity.subtitle,
                            accent: .pink
                        )
                    }
                    .buttonStyle(.plain)
                }

                if let unreadSummary = viewModel.unreadSummaryText {
                    HomeCard(
                        title: "Unread Shared Notes",
                        subtitle: "A quiet nudge",
                        body: unreadSummary,
                        accent: .orange
                    )
                }

                HomeCard(
                    title: "This Week",
                    subtitle: "Shared Reading Summary",
                    body: viewModel.weeklySummaryText,
                    accent: .green
                )

                if !viewModel.hasActiveRelation {
                    EmptyStateView(
                        title: "No active relation yet",
                        message: "When you are ready, create a private invite and turn solo reading into a shared space.",
                        buttonTitle: "Set Up Relation"
                    ) {
                        router.presentedSheet = .relationFlow
                    }
                }
            }
            .padding()
        }
        .navigationTitle("Home")
        .task { viewModel.load() }
        .refreshable { viewModel.load() }
        .alert("Something went wrong", isPresented: alertBinding) {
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

private struct HomeCard: View {
    let title: String
    let subtitle: String
    let body: String
    let accent: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title.uppercased())
                .font(.caption)
                .foregroundStyle(accent)

            Text(subtitle)
                .font(.headline)

            Text(body)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(accent.opacity(0.08))
        )
    }
}
