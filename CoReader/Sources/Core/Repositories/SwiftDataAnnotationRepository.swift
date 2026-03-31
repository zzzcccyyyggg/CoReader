import Foundation
import SwiftData

@MainActor
final class SwiftDataAnnotationRepository: AnnotationRepository {
    private let database: LocalDatabase

    init(database: LocalDatabase) {
        self.database = database
    }

    func createAnnotation(_ draft: AnnotationDraft) throws -> AnnotationEntity {
        let annotation = AnnotationEntity(
            userId: draft.userId,
            bookAssetId: draft.bookAssetId,
            sharedBookId: draft.sharedBookId,
            chapterId: draft.chapterId,
            paragraphId: draft.paragraphId,
            type: draft.type,
            visibility: draft.visibility,
            body: draft.body
        )
        database.modelContext.insert(annotation)
        try database.save()
        return annotation
    }

    func fetchAnnotations(paragraphId: String, includeDeleted: Bool) throws -> [AnnotationEntity] {
        if includeDeleted {
            let descriptor = FetchDescriptor<AnnotationEntity>(
                predicate: #Predicate { annotation in
                    annotation.paragraphId == paragraphId
                },
                sortBy: [SortDescriptor(\.createdAt)]
            )
            return try database.modelContext.fetch(descriptor)
        }

        let descriptor = FetchDescriptor<AnnotationEntity>(
            predicate: #Predicate { annotation in
                annotation.paragraphId == paragraphId && annotation.isDeleted == false
            },
            sortBy: [SortDescriptor(\.createdAt)]
        )
        return try database.modelContext.fetch(descriptor)
    }

    func fetchReplies(annotationId: String, includeDeleted: Bool) throws -> [AnnotationReplyEntity] {
        if includeDeleted {
            let descriptor = FetchDescriptor<AnnotationReplyEntity>(
                predicate: #Predicate { reply in
                    reply.annotationId == annotationId
                },
                sortBy: [SortDescriptor(\.createdAt)]
            )
            return try database.modelContext.fetch(descriptor)
        }

        let descriptor = FetchDescriptor<AnnotationReplyEntity>(
            predicate: #Predicate { reply in
                reply.annotationId == annotationId && reply.isDeleted == false
            },
            sortBy: [SortDescriptor(\.createdAt)]
        )
        return try database.modelContext.fetch(descriptor)
    }

    func createReply(_ draft: AnnotationReplyDraft) throws -> AnnotationReplyEntity {
        let reply = AnnotationReplyEntity(
            annotationId: draft.annotationId,
            userId: draft.userId,
            body: draft.body
        )
        database.modelContext.insert(reply)
        try database.save()
        return reply
    }

    func softDeleteAnnotation(id: String) throws {
        guard let annotation = try fetchAnnotation(id: id) else {
            throw RepositoryError.notFound
        }

        annotation.isDeleted = true
        annotation.updatedAt = .now
        annotation.syncState = .deleted
        try database.save()
    }

    func softDeleteReply(id: String) throws {
        guard let reply = try fetchReply(id: id) else {
            throw RepositoryError.notFound
        }

        reply.isDeleted = true
        reply.updatedAt = .now
        reply.syncState = .deleted
        try database.save()
    }

    func markAnnotationAsRead(id: String) throws {
        guard let annotation = try fetchAnnotation(id: id) else {
            throw RepositoryError.notFound
        }

        annotation.isRead = true
        annotation.updatedAt = .now
        annotation.syncState = .modified
        try database.save()
    }

    private func fetchAnnotation(id: String) throws -> AnnotationEntity? {
        let descriptor = FetchDescriptor<AnnotationEntity>(
            predicate: #Predicate { annotation in
                annotation.id == id
            }
        )
        return try database.modelContext.fetch(descriptor).first
    }

    private func fetchReply(id: String) throws -> AnnotationReplyEntity? {
        let descriptor = FetchDescriptor<AnnotationReplyEntity>(
            predicate: #Predicate { reply in
                reply.id == id
            }
        )
        return try database.modelContext.fetch(descriptor).first
    }
}
