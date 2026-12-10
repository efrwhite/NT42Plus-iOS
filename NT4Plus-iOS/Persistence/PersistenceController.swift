import CoreData
import Foundation

@MainActor
final class PersistenceController {
    let container: NSPersistentContainer
    let loadError: Error?

    init(storeURL: URL? = nil) {
        let container = NSPersistentContainer(name: "NT42")
        let description = container.persistentStoreDescriptions[0]
        if let storeURL { description.url = storeURL }
        description.shouldAddStoreAsynchronously = false
        description.shouldMigrateStoreAutomatically = true
        description.shouldInferMappingModelAutomatically = true
        var failure: Error?
        container.loadPersistentStores { _, error in failure = error }
        container.viewContext.automaticallyMergesChangesFromParent = true
        self.container = container
        self.loadError = failure
    }
}
