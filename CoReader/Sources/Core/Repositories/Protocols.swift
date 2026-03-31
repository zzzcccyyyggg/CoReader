import Foundation

enum RepositoryError: LocalizedError {
    case notFound
    case invalidState(String)

    var errorDescription: String? {
        switch self {
        case .notFound:
            return "The requested record could not be found."
        case .invalidState(let message):
            return message
        }
    }
}

protocol UserRepository {
    func ensureCurrentUserSeed() throws -> UserProfileEntity
    func fetchCurrentUser() throws -> UserProfileEntity
    func fetchUser(id: String) throws -> UserProfileEntity?
    func updateDisplayName(_ displayName: String) throws -> UserProfileEntity
}

protocol RelationRepository {
    func fetchCurrentRelation() throws -> RelationEntity?
    func generateInviteCode(for userId: String) throws -> String
    func bindRelation(ownerUserId: String, inviteCode: String, partnerDisplayName: String) throws -> RelationEntity
}

protocol LibraryRepository {
    func fetchPersonalBooks(for userId: String) throws -> [BookAssetEntity]
    func fetchBookAsset(id: String) throws -> BookAssetEntity?
    func createBookAsset(_ draft: BookAssetDraft) throws -> BookAssetEntity
    func updateParseStatus(bookAssetId: String, status: BookParseStatus, errorMessage: String?) throws
    func saveParsedContent(bookAssetId: String, parsedBook: ParsedBookResult) throws
    func fetchChapters(bookAssetId: String) throws -> [BookChapterEntity]
    func fetchParagraphs(bookAssetId: String, chapterId: String?) throws -> [BookParagraphEntity]
}

protocol SharedBookRepository {
    func fetchSharedBooks(relationId: String) throws -> [SharedBookEntity]
    func fetchSharedBook(id: String) throws -> SharedBookEntity?
    func fetchSharedBook(bookAssetId: String, relationId: String) throws -> SharedBookEntity?
    func createSharedBook(_ draft: SharedBookDraft) throws -> SharedBookEntity
}

protocol ReadingProgressRepository {
    func fetchProgress(bookAssetId: String, userId: String) throws -> ReadingProgressEntity?
    func fetchProgress(sharedBookId: String, userId: String) throws -> ReadingProgressEntity?
    func fetchLatestProgress(userId: String) throws -> ReadingProgressEntity?
    func upsertProgress(_ input: ReadingProgressInput) throws -> ReadingProgressEntity
}

protocol AnnotationRepository {
    func createAnnotation(_ draft: AnnotationDraft) throws -> AnnotationEntity
    func fetchAnnotations(paragraphId: String, includeDeleted: Bool) throws -> [AnnotationEntity]
    func fetchReplies(annotationId: String, includeDeleted: Bool) throws -> [AnnotationReplyEntity]
    func createReply(_ draft: AnnotationReplyDraft) throws -> AnnotationReplyEntity
    func softDeleteAnnotation(id: String) throws
    func softDeleteReply(id: String) throws
    func markAnnotationAsRead(id: String) throws
}

protocol TimelineRepository {
    func recordEvent(_ draft: ReadingEventDraft) throws -> ReadingEventEntity
    func fetchEvents(sharedBookId: String?) throws -> [ReadingEventEntity]
}

protocol NotificationRepository {
    func createNotification(_ draft: NotificationRecordDraft) throws -> NotificationRecordEntity
    func fetchUnreadNotifications(userId: String) throws -> [NotificationRecordEntity]
    func markNotificationAsRead(id: String) throws
}
