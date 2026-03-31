import Foundation
import SwiftData

@Model
final class AnnotationEntity {
    @Attribute(.unique) var id: String
    var userId: String
    var bookAssetId: String
    var sharedBookId: String?
    var chapterId: String
    var paragraphId: String
    var typeRaw: String
    var visibilityRaw: String
    var body: String
    var isDeleted: Bool
    var isRead: Bool
    var remoteId: String?
    var syncStateRaw: String
    var createdAt: Date
    var updatedAt: Date
    var lastSyncedAt: Date?

    init(
        id: String = UUID().uuidString,
        userId: String,
        bookAssetId: String,
        sharedBookId: String? = nil,
        chapterId: String,
        paragraphId: String,
        type: AnnotationType,
        visibility: AnnotationVisibility,
        body: String,
        isDeleted: Bool = false,
        isRead: Bool = false,
        remoteId: String? = nil,
        syncState: SyncState = .localOnly,
        createdAt: Date = .now,
        updatedAt: Date = .now,
        lastSyncedAt: Date? = nil
    ) {
        self.id = id
        self.userId = userId
        self.bookAssetId = bookAssetId
        self.sharedBookId = sharedBookId
        self.chapterId = chapterId
        self.paragraphId = paragraphId
        self.typeRaw = type.rawValue
        self.visibilityRaw = visibility.rawValue
        self.body = body
        self.isDeleted = isDeleted
        self.isRead = isRead
        self.remoteId = remoteId
        self.syncStateRaw = syncState.rawValue
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.lastSyncedAt = lastSyncedAt
    }

    var type: AnnotationType {
        get { AnnotationType(rawValue: typeRaw) ?? .highlight }
        set { typeRaw = newValue.rawValue }
    }

    var visibility: AnnotationVisibility {
        get { AnnotationVisibility(rawValue: visibilityRaw) ?? .private }
        set { visibilityRaw = newValue.rawValue }
    }

    var syncState: SyncState {
        get { SyncState(rawValue: syncStateRaw) ?? .localOnly }
        set { syncStateRaw = newValue.rawValue }
    }
}

@Model
final class AnnotationReplyEntity {
    @Attribute(.unique) var id: String
    var annotationId: String
    var userId: String
    var body: String
    var isDeleted: Bool
    var isRead: Bool
    var remoteId: String?
    var syncStateRaw: String
    var createdAt: Date
    var updatedAt: Date
    var lastSyncedAt: Date?

    init(
        id: String = UUID().uuidString,
        annotationId: String,
        userId: String,
        body: String,
        isDeleted: Bool = false,
        isRead: Bool = false,
        remoteId: String? = nil,
        syncState: SyncState = .localOnly,
        createdAt: Date = .now,
        updatedAt: Date = .now,
        lastSyncedAt: Date? = nil
    ) {
        self.id = id
        self.annotationId = annotationId
        self.userId = userId
        self.body = body
        self.isDeleted = isDeleted
        self.isRead = isRead
        self.remoteId = remoteId
        self.syncStateRaw = syncState.rawValue
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.lastSyncedAt = lastSyncedAt
    }

    var syncState: SyncState {
        get { SyncState(rawValue: syncStateRaw) ?? .localOnly }
        set { syncStateRaw = newValue.rawValue }
    }
}

@Model
final class ReadingEventEntity {
    @Attribute(.unique) var id: String
    var relationId: String?
    var sharedBookId: String?
    var bookAssetId: String?
    var userId: String
    var typeRaw: String
    var chapterId: String?
    var paragraphId: String?
    var relatedAnnotationId: String?
    var relatedReplyId: String?
    var previewText: String
    var remoteId: String?
    var syncStateRaw: String
    var createdAt: Date
    var updatedAt: Date
    var lastSyncedAt: Date?

    init(
        id: String = UUID().uuidString,
        relationId: String? = nil,
        sharedBookId: String? = nil,
        bookAssetId: String? = nil,
        userId: String,
        type: ReadingEventType,
        chapterId: String? = nil,
        paragraphId: String? = nil,
        relatedAnnotationId: String? = nil,
        relatedReplyId: String? = nil,
        previewText: String,
        remoteId: String? = nil,
        syncState: SyncState = .localOnly,
        createdAt: Date = .now,
        updatedAt: Date = .now,
        lastSyncedAt: Date? = nil
    ) {
        self.id = id
        self.relationId = relationId
        self.sharedBookId = sharedBookId
        self.bookAssetId = bookAssetId
        self.userId = userId
        self.typeRaw = type.rawValue
        self.chapterId = chapterId
        self.paragraphId = paragraphId
        self.relatedAnnotationId = relatedAnnotationId
        self.relatedReplyId = relatedReplyId
        self.previewText = previewText
        self.remoteId = remoteId
        self.syncStateRaw = syncState.rawValue
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.lastSyncedAt = lastSyncedAt
    }

    var type: ReadingEventType {
        get { ReadingEventType(rawValue: typeRaw) ?? .progressUpdated }
        set { typeRaw = newValue.rawValue }
    }

    var syncState: SyncState {
        get { SyncState(rawValue: syncStateRaw) ?? .localOnly }
        set { syncStateRaw = newValue.rawValue }
    }
}

@Model
final class NotificationRecordEntity {
    @Attribute(.unique) var id: String
    var userId: String
    var typeRaw: String
    var title: String
    var body: String
    var isRead: Bool
    var relatedSharedBookId: String?
    var relatedAnnotationId: String?
    var remoteId: String?
    var syncStateRaw: String
    var createdAt: Date
    var updatedAt: Date
    var lastSyncedAt: Date?

    init(
        id: String = UUID().uuidString,
        userId: String,
        type: NotificationType,
        title: String,
        body: String,
        isRead: Bool = false,
        relatedSharedBookId: String? = nil,
        relatedAnnotationId: String? = nil,
        remoteId: String? = nil,
        syncState: SyncState = .localOnly,
        createdAt: Date = .now,
        updatedAt: Date = .now,
        lastSyncedAt: Date? = nil
    ) {
        self.id = id
        self.userId = userId
        self.typeRaw = type.rawValue
        self.title = title
        self.body = body
        self.isRead = isRead
        self.relatedSharedBookId = relatedSharedBookId
        self.relatedAnnotationId = relatedAnnotationId
        self.remoteId = remoteId
        self.syncStateRaw = syncState.rawValue
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.lastSyncedAt = lastSyncedAt
    }

    var type: NotificationType {
        get { NotificationType(rawValue: typeRaw) ?? .newMessage }
        set { typeRaw = newValue.rawValue }
    }

    var syncState: SyncState {
        get { SyncState(rawValue: syncStateRaw) ?? .localOnly }
        set { syncStateRaw = newValue.rawValue }
    }
}
