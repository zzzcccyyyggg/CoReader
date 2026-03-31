import Foundation

struct BookAssetDraft {
    var ownerUserId: String
    var title: String
    var authorName: String?
    var importedFileName: String
    var localFilePath: String
    var format: BookFormat
}

struct SharedBookDraft {
    var relationId: String
    var bookAssetId: String
    var createdByUserId: String
    var titleSnapshot: String
}

struct ReadingProgressInput {
    var userId: String
    var bookAssetId: String?
    var sharedBookId: String?
    var chapterId: String
    var paragraphId: String?
    var paragraphIndex: Int
    var progressFraction: Double
    var lastReadAt: Date
}

struct AnnotationDraft {
    var userId: String
    var bookAssetId: String
    var sharedBookId: String?
    var chapterId: String
    var paragraphId: String
    var type: AnnotationType
    var visibility: AnnotationVisibility
    var body: String
}

struct AnnotationReplyDraft {
    var annotationId: String
    var userId: String
    var body: String
}

struct ReadingEventDraft {
    var relationId: String?
    var sharedBookId: String?
    var bookAssetId: String?
    var userId: String
    var type: ReadingEventType
    var chapterId: String?
    var paragraphId: String?
    var relatedAnnotationId: String?
    var relatedReplyId: String?
    var previewText: String
}

struct NotificationRecordDraft {
    var userId: String
    var type: NotificationType
    var title: String
    var body: String
    var relatedSharedBookId: String?
    var relatedAnnotationId: String?
}

struct ReaderSettings: Codable, Equatable {
    var fontSize: Double = 18
    var lineSpacing: Double = 8
    var theme: ReaderBackgroundTheme = .paper
}

struct NotificationSettings: Codable, Equatable {
    var notifyOnNewMessage: Bool = true
    var notifyOnReply: Bool = true
    var notifyOnReadingReminder: Bool = false
}

struct PrivacyDefaults: Codable, Equatable {
    var preferPrivateNotes: Bool = true
    var markSharedMessagesAsReadAutomatically: Bool = true
}
