//
//  CoreDataStack.swift
//  Cineverse
//
//  Created by Harsh Khare on 12/12/26.
//

import CoreData
import Foundation

nonisolated final class CoreDataStack: @unchecked Sendable {

    // MARK: - Properties
    let container: NSPersistentContainer

    // MARK: - Initialization

    /// Initializes the `Cineverse` Core Data persistent container and configures view context merging.
    init(inMemory: Bool = false) {
        container = NSPersistentContainer(name: "Cineverse")

        if inMemory {
            container.persistentStoreDescriptions.first?.type = NSInMemoryStoreType
        }

        container.loadPersistentStores { _, error in
            if let error {
                fatalError("Failed to load Core Data: \(error)")
            }
        }

        container.viewContext.automaticallyMergesChangesFromParent = true
        container.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
    }

    // MARK: - Context Factory

    /// Creates a background `NSManagedObjectContext` configured to resolve store conflicts in favor of in-memory writes.
    func newBackgroundContext() -> NSManagedObjectContext {
        let context = container.newBackgroundContext()
        context.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
        return context
    }
}
