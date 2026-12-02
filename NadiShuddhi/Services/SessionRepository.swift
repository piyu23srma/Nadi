import Foundation
import SwiftData

/// Clean repository wrapper around SwiftData contexts.
/// Provides a shared SQLite disk container for the main app,
/// and supports in-memory configurations for unit testing and SwiftUI previews.
@MainActor
public final class SessionRepository {
    public static let shared = SessionRepository()
    
    public let container: ModelContainer
    public var context: ModelContext { container.mainContext }
    
    // MARK: - Initializers
    /// Private initializer for production SQLite storage.
    private init() {
        do {
            let schema = Schema([
                PracticeSession.self,
                UserPreferences.self,
                BreathingCapacity.self
            ])
            let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
            self.container = try ModelContainer(for: schema, configurations: [config])
            
            // Check if we need to initialize default preferences
            _ = fetchPreferences()
        } catch {
            fatalError("Failed to initialize production SwiftData Container: \(error)")
        }
    }
    
    /// Public initializer for custom containers (e.g. in-memory database for testing/previews).
    public init(inMemory: Bool) {
        do {
            let schema = Schema([
                PracticeSession.self,
                UserPreferences.self,
                BreathingCapacity.self
            ])
            let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: inMemory)
            self.container = try ModelContainer(for: schema, configurations: [config])
            
            // Initializing default preferences in memory
            _ = fetchPreferences()
        } catch {
            fatalError("Failed to initialize custom SwiftData Container: \(error)")
        }
    }
    
    // MARK: - Sessions API
    /// Fetches all practice sessions, ordered by date descending.
    public func fetchSessions() -> [PracticeSession] {
        let descriptor = FetchDescriptor<PracticeSession>(
            sortBy: [SortDescriptor(\.date, order: .reverse)]
        )
        do {
            return try context.fetch(descriptor)
        } catch {
            print("Failed to fetch practice sessions: \(error)")
            return []
        }
    }
    
    /// Inserts a completed practice session and saves the context.
    public func insertSession(_ session: PracticeSession) {
        context.insert(session)
        save()
    }
    
    /// Deletes a specific practice session and saves the context.
    public func deleteSession(_ session: PracticeSession) {
        context.delete(session)
        save()
    }
    
    // MARK: - Capacity API
    /// Fetches all breathing capacity records, ordered by date descending.
    public func fetchCapacities() -> [BreathingCapacity] {
        let descriptor = FetchDescriptor<BreathingCapacity>(
            sortBy: [SortDescriptor(\.date, order: .reverse)]
        )
        do {
            return try context.fetch(descriptor)
        } catch {
            print("Failed to fetch capacities: \(error)")
            return []
        }
    }
    
    /// Inserts a breathing capacity record and saves the context.
    public func insertCapacity(_ capacity: BreathingCapacity) {
        context.insert(capacity)
        save()
    }
    
    // MARK: - Preferences API
    /// Fetches the application preferences. Creates and saves a default preference object if none exists.
    public func fetchPreferences() -> UserPreferences {
        let descriptor = FetchDescriptor<UserPreferences>()
        do {
            let results = try context.fetch(descriptor)
            if let preferences = results.first {
                return preferences
            } else {
                let defaultPreferences = UserPreferences()
                context.insert(defaultPreferences)
                save()
                return defaultPreferences
            }
        } catch {
            print("Error fetching preferences, generating default: \(error)")
            let defaultPreferences = UserPreferences()
            return defaultPreferences
        }
    }
    
    /// Saves any changes in the context to the persistent store.
    public func save() {
        guard context.hasChanges else { return }
        do {
            try context.save()
        } catch {
            print("Failed to save SwiftData context: \(error)")
        }
    }
}
