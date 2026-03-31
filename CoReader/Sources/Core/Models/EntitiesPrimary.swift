import Foundation
import SwiftData

@Model
final class UserProfileEntity {
    @Attribute(.unique) var id: String
    var displayName: String
    var isCurrentUser: Bool
    var remoteId: String?
    var syncStateRaw: String
    var createdAt: Date
    var updatedAt: Date
    var lastSyncedAt: Date?

    init(
        id: String = UUID().uuidString,
        displayName: String,
        isCurrentUser: Bool,
        remoteId: String? = nil,
        syncState: SyncState = .localOnly,
        createdAt: Date = .now,
        updatedAt: Date = .now,
        lastSyncedAt: Date? = nil
    ) {
        self.id = id
        self.displayName = displayName
        self.isCurrentUser = isCurrentUser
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
final class RelationEntity {
    @Attribute(.unique) var id: String
    var ownerUserId: String
    var partnerUserId: String?
    var inviteCode: String
    var partnerDisplayName: String
    var statusRaw: String
    var remoteId: String?
    var syncStateRaw: String
    var createdAt: Date
    var updatedAt: Date
    var lastSyncedAt: Date?

    init(
        id: String = UUID().uuidString,
        ownerUserId: String,
        partnerUserId: String? = nil,
        inviteCode: String,
        partnerDisplayName: String,
        status: RelationStatus,
        remoteId: String? = nil,
        syncState: SyncState = .localOnly,
        createdAt: Date = .now,
        updatedAt: Date = .now,
        lastSyncedAt: Date? = nil
    ) {
        self.id = id
        self.ownerUserId = ownerUserId
        self.partnerUserId = partnerUserId
        self.inviteCode = inviteCode
        self.partnerDisplayName = partnerDisplayName
        self.statusRaw = status.rawValue
        self.remoteId = remoteId
        self.syncStateRaw = syncState.rawValue
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.lastSyncedAt = lastSyncedAt
    }

    var status: RelationStatus {
        get { RelationStatus(rawValue: statusRaw) ?? .pending }
        set { statusRaw = newValue.rawValue }
    }

    var syncState: SyncState {
        get { SyncState(rawValue: syncStateRaw) ?? .localOnly }
        set { syncStateRaw = newValue.rawValue }
    }
}

@Model
final class BookAssetEntity {
    @Attribute(.unique) var id: String
    var ownerUserId: String
    var title: String
    var authorName: String?
    var importedFileName: String
    var localFilePath: String
    var formatRaw: String
    var parseStatusRaw: String
    var parseErrorMessage: String?
    var chapterCount: Int
    var paragraphCount: Int
    var isDeleted: Bool
    var remoteId: String?
    var syncStateRaw: String
    var createdAt: Date
    var updatedAt: Date
    var lastSyncedAt: Date?

    init(
        id: String = UUID().uuidString,
        ownerUserId: String,
        title: String,
        authorName: String? = nil,
        importedFileName: String,
        localFilePath: String,
        format: BookFormat = .txt,
        parseStatus: BookParseStatus = .pending,
        parseErrorMessage: String? = nil,
        chapterCount: Int = 0,
        paragraphCount: Int = 0,
        isDeleted: Bool = false,
        remoteId: String? = nil,
        syncState: SyncState = .localOnly,
        createdAt: Date = .now,
        updatedAt: Date = .now,
        lastSyncedAt: Date? = nil
    ) {
        self.id = id
        self.ownerUserId = ownerUserId
        self.title = title
        self.authorName = authorName
        self.importedFileName = importedFileName
        self.localFilePath = localFilePath
        self.formatRaw = format.rawValue
        self.parseStatusRaw = parseStatus.rawValue
        self.parseErrorMessage = parseErrorMessage
        self.chapterCount = chapterCount
        self.paragraphCount = paragraphCount
        self.isDeleted = isDeleted
        self.remoteId = remoteId
        self.syncStateRaw = syncState.rawValue
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.lastSyncedAt = lastSyncedAt
    }

    var format: BookFormat {
        get { BookFormat(rawValue: formatRaw) ?? .txt }
        set { formatRaw = newValue.rawValue }
    }

    var parseStatus: BookParseStatus {
        get { BookParseStatus(rawValue: parseStatusRaw) ?? .pending }
        set { parseStatusRaw = newValue.rawValue }
    }

    var syncState: SyncState {
        get { SyncState(rawValue: syncStateRaw) ?? .localOnly }
        set { syncStateRaw = newValue.rawValue }
    }
}

@Model
final class BookChapterEntity {
    @Attribute(.unique) var id: String
    var bookAssetId: String
    var index: Int
    var title: String
    var textOffset: Int
    var startParagraphIndex: Int
    var paragraphCount: Int
    var remoteId: String?
    var syncStateRaw: String
    var createdAt: Date
    var updatedAt: Date
    var lastSyncedAt: Date?

    init(
        id: String = UUID().uuidString,
        bookAssetId: String,
        index: Int,
        title: String,
        textOffset: Int,
        startParagraphIndex: Int,
        paragraphCount: Int,
        remoteId: String? = nil,
        syncState: SyncState = .localOnly,
        createdAt: Date = .now,
        updatedAt: Date = .now,
        lastSyncedAt: Date? = nil
    ) {
        self.id = id
        self.bookAssetId = bookAssetId
        self.index = index
        self.title = title
        self.textOffset = textOffset
        self.startParagraphIndex = startParagraphIndex
        self.paragraphCount = paragraphCount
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
final class BookParagraphEntity {
    @Attribute(.unique) var id: String
    var bookAssetId: String
    var chapterId: String
    var index: Int
    var chapterIndex: Int
    var text: String
    var textOffset: Int
    var remoteId: String?
    var syncStateRaw: String
    var createdAt: Date
    var updatedAt: Date
    var lastSyncedAt: Date?

    init(
        id: String = UUID().uuidString,
        bookAssetId: String,
        chapterId: String,
        index: Int,
        chapterIndex: Int,
        text: String,
        textOffset: Int,
        remoteId: String? = nil,
        syncState: SyncState = .localOnly,
        createdAt: Date = .now,
        updatedAt: Date = .now,
        lastSyncedAt: Date? = nil
    ) {
        self.id = id
        self.bookAssetId = bookAssetId
        self.chapterId = chapterId
        self.index = index
        self.chapterIndex = chapterIndex
        self.text = text
        self.textOffset = textOffset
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
final class SharedBookEntity {
    @Attribute(.unique) var id: String
    var relationId: String
    var bookAssetId: String
    var createdByUserId: String
    var titleSnapshot: String
    var statusRaw: String
    var lastActivityAt: Date?
    var remoteId: String?
    var syncStateRaw: String
    var createdAt: Date
    var updatedAt: Date
    var lastSyncedAt: Date?

    init(
        id: String = UUID().uuidString,
        relationId: String,
        bookAssetId: String,
        createdByUserId: String,
        titleSnapshot: String,
        status: SharedBookStatus = .active,
        lastActivityAt: Date? = nil,
        remoteId: String? = nil,
        syncState: SyncState = .localOnly,
        createdAt: Date = .now,
        updatedAt: Date = .now,
        lastSyncedAt: Date? = nil
    ) {
        self.id = id
        self.relationId = relationId
        self.bookAssetId = bookAssetId
        self.createdByUserId = createdByUserId
        self.titleSnapshot = titleSnapshot
        self.statusRaw = status.rawValue
        self.lastActivityAt = lastActivityAt
        self.remoteId = remoteId
        self.syncStateRaw = syncState.rawValue
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.lastSyncedAt = lastSyncedAt
    }

    var status: SharedBookStatus {
        get { SharedBookStatus(rawValue: statusRaw) ?? .active }
        set { statusRaw = newValue.rawValue }
    }

    var syncState: SyncState {
        get { SyncState(rawValue: syncStateRaw) ?? .localOnly }
        set { syncStateRaw = newValue.rawValue }
    }
}

@Model
final class ReadingProgressEntity {
    @Attribute(.unique) var id: String
    var userId: String
    var bookAssetId: String?
    var sharedBookId: String?
    var chapterId: String
    var paragraphId: String?
    var paragraphIndex: Int
    var progressFraction: Double
    var lastReadAt: Date
    var remoteId: String?
    var syncStateRaw: String
    var createdAt: Date
    var updatedAt: Date
    var lastSyncedAt: Date?

    init(
        id: String = UUID().uuidString,
        userId: String,
        bookAssetId: String? = nil,
        sharedBookId: String? = nil,
        chapterId: String,
        paragraphId: String? = nil,
        paragraphIndex: Int,
        progressFraction: Double,
        lastReadAt: Date = .now,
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
        self.paragraphIndex = paragraphIndex
        self.progressFraction = progressFraction
        self.lastReadAt = lastReadAt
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
