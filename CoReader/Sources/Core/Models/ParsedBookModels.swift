import Foundation

struct ParsedParagraph: Identifiable, Hashable {
    let id: String
    let chapterIndex: Int
    let index: Int
    let text: String
    let textOffset: Int
}

struct ParsedChapter: Identifiable, Hashable {
    let id: String
    let index: Int
    let title: String
    let textOffset: Int
    let paragraphs: [ParsedParagraph]
}

struct ParsedBookResult: Hashable {
    let title: String
    let chapters: [ParsedChapter]
    let totalParagraphCount: Int
    let detectedHeadings: Bool
}
