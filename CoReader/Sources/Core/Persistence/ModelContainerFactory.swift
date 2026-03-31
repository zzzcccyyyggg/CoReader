import SwiftData

enum ModelContainerFactory {
    static func make(inMemory: Bool = false) throws -> ModelContainer {
        let schema = Schema([
            UserProfileEntity.self,
            RelationEntity.self,
            BookAssetEntity.self,
            BookChapterEntity.self,
            BookParagraphEntity.self,
            SharedBookEntity.self,
            ReadingProgressEntity.self,
            AnnotationEntity.self,
            AnnotationReplyEntity.self,
            ReadingEventEntity.self,
            NotificationRecordEntity.self
        ])
        let configuration = ModelConfiguration(isStoredInMemoryOnly: inMemory)
        return try ModelContainer(for: schema, configurations: configuration)
    }
}
