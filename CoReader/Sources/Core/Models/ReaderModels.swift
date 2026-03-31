import Foundation

struct ReaderLaunchContext: Hashable {
    let bookAssetId: String
    let sharedBookId: String?
}

struct ReaderPosition: Codable, Hashable {
    let bookAssetId: String
    let sharedBookId: String?
    let chapterId: String
    let paragraphId: String?
    let paragraphIndex: Int
}

struct ReaderParagraphViewData: Identifiable, Hashable {
    let id: String
    let chapterId: String
    let index: Int
    let text: String
    let hasPartnerActivity: Bool
    let highlightCount: Int
    let sharedMessageCount: Int
}

struct ReaderDisplayState: Equatable {
    var bookTitle: String = ""
    var chapterTitle: String = ""
    var progressText: String = ""
    var partnerProgressText: String?
    var paragraphs: [ReaderParagraphViewData] = []
    var currentPosition: ReaderPosition?
}

struct ParagraphContext: Identifiable, Hashable {
    let bookAssetId: String
    let sharedBookId: String?
    let chapterId: String
    let paragraphId: String
    let paragraphIndex: Int
    let paragraphText: String

    var id: String { paragraphId }
}
