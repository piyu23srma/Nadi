import Foundation
import Observation

/// ViewModel for the main dashboard and session configuration.
@Observable
@MainActor
public final class HomeViewModel {
    private let repository: SessionRepository
    
    // State properties for configuration
    public var selectedPractice: PracticeType = .nadiShodhana
    public var selectedDifficulty: BreathingPreset.DifficultyLevel = .beginner
    public var selectedPreset: BreathingPreset?
    public var rounds: Int = 6
    public var lastSession: PracticeSession?
    
    // Custom ratio editing state
    public var customRatio: BreathingRatio = BreathingRatio(inhale: 4, holdIn: 4, exhale: 4)
    public var isCustom: Bool = false
    
    // Sanskrit mode toggle (loaded from database)
    public var sanskritMode: Bool = false
    
    // MARK: - Initializer
    public init(repository: SessionRepository = .shared) {
        self.repository = repository
        loadLastSession()
        loadPreferences()
        selectDefaultPreset()
    }
    
    // MARK: - Public Actions
    /// Fetches the latest session and preference details from SwiftData.
    public func refreshData() {
        loadLastSession()
        loadPreferences()
    }
    
    public func loadLastSession() {
        let sessions = repository.fetchSessions()
        self.lastSession = sessions.first
    }
    
    private func loadPreferences() {
        let prefs = repository.fetchPreferences()
        self.sanskritMode = prefs.sanskritMode
        if isCustom {
            self.customRatio = prefs.customRatio
        }
    }
    
    /// Selects the default preset for the currently selected difficulty and practice type.
    public func selectDefaultPreset() {
        let presets = BreathingPreset.presets(for: selectedDifficulty).filter { $0.practiceType == selectedPractice }
        if let first = presets.first {
            self.selectedPreset = first
            self.rounds = first.defaultRounds
            self.customRatio = first.ratio
            self.isCustom = false
        } else {
            self.selectedPreset = nil
            self.isCustom = true
            
            // Sensible fallback custom ratios based on practice type
            switch selectedPractice {
            case .nadiShodhana:
                self.customRatio = BreathingRatio(inhale: 4, holdIn: 4, exhale: 4, holdOut: 0)
            case .bhramari:
                self.customRatio = BreathingRatio(inhale: 4, holdIn: 0, exhale: 8, holdOut: 0)
            case .suryaBhedi:
                self.customRatio = BreathingRatio(inhale: 4, holdIn: 4, exhale: 4, holdOut: 0)
            case .chandraBhedi:
                self.customRatio = BreathingRatio(inhale: 4, holdIn: 4, exhale: 4, holdOut: 0)
            }
        }
    }
    
    /// Selects a specific preset, updating difficulty, practice type, and duration.
    public func selectPreset(_ preset: BreathingPreset) {
        self.selectedPreset = preset
        self.selectedPractice = preset.practiceType
        self.selectedDifficulty = preset.difficulty
        self.rounds = preset.defaultRounds
        self.customRatio = preset.ratio
        self.isCustom = false
    }
    
    /// Toggles the custom breathing ratio editor.
    public func setCustomModeEnabled(_ enabled: Bool) {
        self.isCustom = enabled
        if enabled {
            let prefs = repository.fetchPreferences()
            self.customRatio = prefs.customRatio
            self.selectedPreset = nil
        } else {
            selectDefaultPreset()
        }
    }
    
    /// Updates custom ratio settings in user preferences.
    public func saveCustomRatio() {
        let prefs = repository.fetchPreferences()
        prefs.customRatio = customRatio
        repository.save()
    }
    
    // MARK: - Computed Properties
    /// Estimated duration of the currently configured session.
    public var estimatedDurationDescription: String {
        let ratioToUse = isCustom ? customRatio : (selectedPreset?.ratio ?? customRatio)
        let tempPreset = BreathingPreset(
            name: "Temporary",
            difficulty: selectedDifficulty,
            practiceType: selectedPractice,
            ratio: ratioToUse,
            defaultRounds: rounds
        )
        return tempPreset.estimatedDurationDescription
    }
    
    /// Calming Sanskrit subtitle for the homepage.
    public var sanskritGreeting: String {
        return "Prana Apana Samayukta" // Union of inbound and outbound breath
    }
}
