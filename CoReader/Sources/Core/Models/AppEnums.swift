import Foundation

enum SyncState: String, Codable, CaseIterable, Identifiable {
    case localOnly
    case pendingUpload
    case synced
    case modified
    case deleted

    var id: String { rawValue }
}

enum RelationStatus: String, Codable, CaseIterable, Identifiable {
    case none
    case pending
    case active

    var id: String { rawValue }
}

enum BookFormat: String, Codable, CaseIterable, Identifiable {
    case txt

    var id: String { rawValue }
}

enum BookParseStatus: String, Codable, CaseIterable, Identifiable {
    case pending
    case parsing
    case parsed
    case failed

    var id: String { rawValue }
}

enum SharedBookStatus: String, Codable, CaseIterable, Identifiable {
    case active
    case archived

    var id: String { rawValue }
}

enum AnnotationType: String, Codable, CaseIterable, Identifiable {
    case highlight
    case privateNote
    case sharedMessage

    var id: String { rawValue }
}

enum AnnotationVisibility: String, Codable, CaseIterable, Identifiable {
    case `private`
    case shared

    var id: String { rawValue }
}

enum ReadingEventType: String, Codable, CaseIterable, Identifiable {
    case sharedBookCreated
    case progressUpdated
    case chapterCompleted
    case annotationCreated
    case annotationReplied

    var id: String { rawValue }
}

enum NotificationType: String, Codable, CaseIterable, Identifiable {
    case newMessage
    case reply
    case readingReminder

    var id: String { rawValue }
}

enum LibrarySegment: String, CaseIterable, Identifiable {
    case shared = "Shared"
    case personal = "Personal"

    var id: String { rawValue }
}

enum ReaderBackgroundTheme: String, Codable, CaseIterable, Identifiable {
    case paper
    case mist
    case night

    var id: String { rawValue }
}
