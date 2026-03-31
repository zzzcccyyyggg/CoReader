import SwiftUI

struct ReaderView: View {
    @EnvironmentObject private var appEnvironment: AppEnvironment
    @EnvironmentObject private var settingsStore: AppSettingsStore

    @StateObject private var viewModel: ReaderViewModel

    init(viewModel: ReaderViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }

    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text(viewModel.displayState.chapterTitle)
                        .font(.title3.weight(.semibold))

                    HStack {
                        Text(viewModel.displayState.progressText)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        Spacer()
                        if let partnerProgressText = viewModel.displayState.partnerProgressText {
                            Text(partnerProgressText)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }

                    LazyVStack(alignment: .leading, spacing: 18) {
                        ForEach(viewModel.displayState.paragraphs) { paragraph in
                            ParagraphRow(
                                paragraph: paragraph,
                                fontSize: settingsStore.readerSettings.fontSize,
                                lineSpacing: settingsStore.readerSettings.lineSpacing
                            )
                            .id(paragraph.id)
                            .onAppear {
                                viewModel.markParagraphVisible(paragraph)
                            }
                            .onTapGesture {
                                if paragraph.sharedMessageCount > 0 {
                                    viewModel.openAnnotationDetail(for: paragraph)
                                }
                            }
                            .onLongPressGesture {
                                viewModel.openParagraphActions(for: paragraph)
                            }
                        }
                    }
                }
                .padding()
            }
            .background(readerBackground)
            .navigationTitle(viewModel.displayState.bookTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItemGroup(placement: .topBarTrailing) {
                    Button {
                        viewModel.isShowingTableOfContents = true
                    } label: {
                        Image(systemName: "list.bullet")
                    }

                    Button {
                        viewModel.isShowingSettings = true
                    } label: {
                        Image(systemName: "textformat.size")
                    }
                }
            }
            .task {
                viewModel.loadIfNeeded()
                scrollToCurrentPosition(with: proxy)
            }
            .onChange(of: viewModel.displayState.currentPosition?.paragraphId) { _ in
                scrollToCurrentPosition(with: proxy)
            }
            .sheet(isPresented: $viewModel.isShowingTableOfContents) {
                TableOfContentsSheet(chapters: viewModel.chapters) { chapter in
                    viewModel.jumpToChapter(chapter)
                }
            }
            .sheet(isPresented: $viewModel.isShowingSettings) {
                ReaderSettingsSheet()
            }
            .sheet(item: $viewModel.selectedParagraphContext) { context in
                ParagraphActionSheet(context: context) { action, text in
                    let annotationViewModel = makeAnnotationViewModel()
                    switch action {
                    case .highlight:
                        annotationViewModel.createHighlight(context: context)
                    case .privateNote:
                        annotationViewModel.createPrivateNote(text: text, context: context)
                        viewModel.annotationDetailContext = context
                    case .sharedMessage:
                        annotationViewModel.createSharedMessage(text: text, context: context)
                        viewModel.annotationDetailContext = context
                    }
                    viewModel.refreshCurrentChapter()
                }
            }
            .sheet(item: $viewModel.annotationDetailContext) { context in
                AnnotationDetailSheet(
                    viewModel: makeAnnotationViewModel(),
                    context: context
                ) {
                    viewModel.refreshCurrentChapter()
                }
            }
            .alert("Reader Notice", isPresented: alertBinding) {
                Button("OK") { viewModel.errorMessage = nil }
            } message: {
                Text(viewModel.errorMessage ?? "")
            }
        }
    }

    private var readerBackground: Color {
        switch settingsStore.readerSettings.theme {
        case .paper:
            return Color(red: 0.98, green: 0.96, blue: 0.91)
        case .mist:
            return Color(red: 0.92, green: 0.95, blue: 0.96)
        case .night:
            return Color(red: 0.10, green: 0.12, blue: 0.16)
        }
    }

    private var alertBinding: Binding<Bool> {
        Binding(
            get: { viewModel.errorMessage != nil },
            set: { if !$0 { viewModel.errorMessage = nil } }
        )
    }

    private func scrollToCurrentPosition(with proxy: ScrollViewProxy) {
        guard let paragraphId = viewModel.displayState.currentPosition?.paragraphId else { return }
        DispatchQueue.main.async {
            withAnimation {
                proxy.scrollTo(paragraphId, anchor: .center)
            }
        }
    }

    private func makeAnnotationViewModel() -> AnnotationViewModel {
        AnnotationViewModel(
            userRepository: appEnvironment.userRepository,
            relationRepository: appEnvironment.relationRepository,
            annotationRepository: appEnvironment.annotationRepository,
            timelineRepository: appEnvironment.timelineRepository,
            notificationRepository: appEnvironment.notificationRepository
        )
    }
}

private struct ParagraphRow: View {
    let paragraph: ReaderParagraphViewData
    let fontSize: Double
    let lineSpacing: Double

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(paragraph.text)
                .font(.system(size: fontSize))
                .lineSpacing(lineSpacing)
                .foregroundStyle(.primary)

            HStack(spacing: 10) {
                if paragraph.hasPartnerActivity {
                    Label("Partner", systemImage: "heart.text.square.fill")
                        .font(.caption)
                        .foregroundStyle(.pink)
                }

                if paragraph.highlightCount > 0 {
                    Label("\(paragraph.highlightCount)", systemImage: "highlighter")
                        .font(.caption)
                        .foregroundStyle(.yellow)
                }

                if paragraph.sharedMessageCount > 0 {
                    Label("\(paragraph.sharedMessageCount)", systemImage: "message")
                        .font(.caption)
                        .foregroundStyle(.blue)
                }
            }
        }
        .padding(.vertical, 8)
        .contentShape(Rectangle())
    }
}
