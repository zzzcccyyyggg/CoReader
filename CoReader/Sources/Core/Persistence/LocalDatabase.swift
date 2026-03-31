import SwiftData

@MainActor
final class LocalDatabase {
    let modelContainer: ModelContainer
    let modelContext: ModelContext

    init(modelContainer: ModelContainer) {
        self.modelContainer = modelContainer
        self.modelContext = ModelContext(modelContainer)
    }

    func save() throws {
        guard modelContext.hasChanges else { return }
        try modelContext.save()
    }
}
