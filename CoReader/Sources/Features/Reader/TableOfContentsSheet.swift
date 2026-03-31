import SwiftUI

struct TableOfContentsSheet: View {
    @Environment(\.dismiss) private var dismiss

    let chapters: [BookChapterEntity]
    let onSelectChapter: (BookChapterEntity) -> Void

    var body: some View {
        NavigationStack {
            List(chapters) { chapter in
                Button {
                    onSelectChapter(chapter)
                    dismiss()
                } label: {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(chapter.title)
                            .foregroundStyle(.primary)
                        Text("\(chapter.paragraphCount) paragraphs")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .navigationTitle("Contents")
        }
    }
}
