import Foundation
import Observation

/// ViewModel for managing user preferences, themes, sound guidance, and local notifications.
@Observable
@MainActor
public final class SettingsViewModel {
    private let repository: SessionRepository
    
    // Preferences model cache
    public private(set) var preferences: UserPreferences
    
    // UI Local State Bindings (synced with the model)
    public var audioStyle: UserPreferences.AudioStyle = .both
    public var hapticsEnabled: Bool = true
    public var sanskritMode: Bool = false
    public var reminderEnabled: Bool = false
    public var selectedTheme: UserPreferences.ThemePreference = .system
    public var selectedAnimationStyle: UserPreferences.AnimationStyle = .fluid
    
    // UI Date object for DatePicker, derived from preferences.reminderTimeString
    public var reminderTimeDate: Date = Date()
    
    // MARK: - Initializer
    public init(repository: SessionRepository = .shared) {
        self.repository = repository
        self.preferences = repository.fetchPreferences()
        
        loadPreferencesIntoState()
    }
    
    // MARK: - Sync Helpers
    /// Loads cached database preferences into local view model state.
    public func loadPreferencesIntoState() {
        self.preferences = repository.fetchPreferences()
        
        self.audioStyle = preferences.audioStyle
        self.hapticsEnabled = preferences.hapticsEnabled
        self.sanskritMode = preferences.sanskritMode
        self.reminderEnabled = preferences.reminderEnabled
        self.selectedTheme = preferences.theme
        self.selectedAnimationStyle = preferences.animationStyle
        
        // Parse "HH:MM" string to Date
        let calendar = Calendar.current
        let components = preferences.reminderTimeString.split(separator: ":")
        if components.count == 2,
           let hour = Int(components[0]),
           let minute = Int(components[1]) {
            var dateComponents = calendar.dateComponents([.year, .month, .day], from: Date())
            dateComponents.hour = hour
            dateComponents.minute = minute
            self.reminderTimeDate = calendar.date(from: dateComponents) ?? Date()
        } else {
            self.reminderTimeDate = Date()
        }
    }
    
    /// Writes local view model state back to the database.
    public func savePreferences() {
        preferences.audioStyle = audioStyle
        preferences.hapticsEnabled = hapticsEnabled
        preferences.sanskritMode = sanskritMode
        preferences.theme = selectedTheme
        preferences.animationStyle = selectedAnimationStyle
        
        // Convert Date to "HH:MM" string
        let calendar = Calendar.current
        let hour = calendar.component(.hour, from: reminderTimeDate)
        let minute = calendar.component(.minute, from: reminderTimeDate)
        let timeString = String(format: "%02d:%02d", hour, minute)
        
        preferences.reminderTimeString = timeString
        preferences.reminderEnabled = reminderEnabled
        
        repository.save()
        
        // Update notifications scheduler
        updateNotificationsSchedule()
    }
    
    // MARK: - Notifications Scheduling
    private func updateNotificationsSchedule() {
        if reminderEnabled {
            let calendar = Calendar.current
            let hour = calendar.component(.hour, from: reminderTimeDate)
            let minute = calendar.component(.minute, from: reminderTimeDate)
            let timeString = String(format: "%02d:%02d", hour, minute)
            
            NotificationManager.shared.scheduleDailyReminder(at: timeString) { [weak self] success in
                if !success {
                    // Revert UI toggle on main thread if permission was denied
                    DispatchQueue.main.async {
                        self?.reminderEnabled = false
                        self?.preferences.reminderEnabled = false
                        self?.repository.save()
                        HapticManager.shared.triggerWarning()
                    }
                }
            }
        } else {
            NotificationManager.shared.cancelAllReminders()
        }
    }
}
