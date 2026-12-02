import Foundation
import Observation

/// ViewModel that coordinates the live practice session and bridges the BreathingEngine to the SwiftUI view.
@Observable
@MainActor
public final class PracticeViewModel {
    // MARK: - Dependencies
    private let repository: SessionRepository
    private let engine: BreathingEngine
    private var timer: Timer?
    
    // MARK: - UI Exposed State
    public var isPaused: Bool = true
    public var isCompleted: Bool = false
    
    public private(set) var currentPhase: BreathingPhase = .inhale
    public private(set) var currentNostril: ActiveNostril = .both
    public private(set) var phaseSecondsRemaining: Int = 0
    public private(set) var phaseSecondsElapsed: Int = 0
    public private(set) var currentRound: Int = 1
    public private(set) var totalRounds: Int = 1
    public private(set) var totalSecondsElapsed: Int = 0
    public private(set) var currentStepDuration: Int = 4
    
    public let practiceType: PracticeType
    public let ratio: BreathingRatio
    
    // User preferences cache
    private let preferences: UserPreferences
    
    public var sanskritMode: Bool { preferences.sanskritMode }
    public var animationStyle: UserPreferences.AnimationStyle { preferences.animationStyle }
    
    // MARK: - Initializer
    public init(
        practiceType: PracticeType,
        ratio: BreathingRatio,
        rounds: Int,
        repository: SessionRepository = .shared
    ) {
        self.repository = repository
        self.practiceType = practiceType
        self.ratio = ratio
        self.preferences = repository.fetchPreferences()
        
        self.engine = BreathingEngine(practiceType: practiceType, ratio: ratio, totalRounds: rounds)
        self.totalRounds = rounds
        
        setupEngineCallbacks()
        syncWithEngine()
    }
    
    deinit {
        // Handled automatically by the self-invalidating timer closure when self is deallocated.
    }
    
    // MARK: - Setup
    private func setupEngineCallbacks() {
        // Note: Engine callbacks execute on the main thread because we wrap them in Task { @MainActor in ... }
        engine.onPhaseChange = { [weak self] step in
            guard let self = self else { return }
            Task { @MainActor in
                self.syncWithEngine()
                self.triggerPhaseChangeGuidance(step: step)
            }
        }
        
        engine.onNostrilChange = { [weak self] nostril in
            guard let self = self else { return }
            Task { @MainActor in
                self.syncWithEngine()
                if self.preferences.hapticsEnabled {
                    HapticManager.shared.triggerNostrilSwitch()
                }
            }
        }
        
        engine.onRoundChange = { [weak self] round in
            guard let self = self else { return }
            Task { @MainActor in
                self.syncWithEngine()
            }
        }
        
        engine.onCompletion = { [weak self] in
            guard let self = self else { return }
            Task { @MainActor in
                self.handleCompletion()
            }
        }
    }
    
    private func syncWithEngine() {
        currentPhase = engine.currentPhase
        currentNostril = engine.currentNostril
        currentRound = engine.currentRound
        totalSecondsElapsed = engine.totalSecondsElapsed
        phaseSecondsRemaining = engine.phaseSecondsRemaining
        currentStepDuration = engine.currentStep.duration
        phaseSecondsElapsed = engine.phaseSecondsElapsed
    }
    
    // MARK: - Playback Controls
    /// Starts or resumes the breathing exercise.
    public func startPractice() {
        guard isPaused && !isCompleted else { return }
        
        // Configure Services
        AudioManager.shared.setAudioStyle(preferences.audioStyle)
        HapticManager.shared.setHapticsEnabled(preferences.hapticsEnabled)
        
        isPaused = false
        engine.start()
        
        // Start Swift 1-second timer
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] activeTimer in
            guard let self = self else {
                activeTimer.invalidate()
                return
            }
            Task { @MainActor in
                self.engine.tick()
                self.syncWithEngine()
            }
        }
        
        // Trigger initial guidance if this is the very beginning
        if totalSecondsElapsed == 0 {
            triggerPhaseChangeGuidance(step: engine.currentStep)
        }
    }
    
    /// Pauses the breathing exercise.
    public func pausePractice() {
        isPaused = true
        timer?.invalidate()
        timer = nil
        engine.pause()
        AudioManager.shared.stopAll()
    }
    
    /// Skips the current breathing phase.
    public func skipPhase() {
        engine.skipPhase()
        syncWithEngine()
    }
    
    /// Stops the practice session. Saves a partial record if substantial progress was made.
    public func stopPractice() {
        pausePractice()
        // Save partial session if the user completed at least 1 round
        // or spent more than 10 seconds in the first round
        if currentRound > 1 || (currentRound == 1 && totalSecondsElapsed >= 10) {
            saveSession(completed: false)
        }
    }
    
    // MARK: - Callbacks & Persistence
    private func handleCompletion() {
        isCompleted = true
        isPaused = true
        timer?.invalidate()
        timer = nil
        
        // Trigger completion effects
        if preferences.hapticsEnabled {
            HapticManager.shared.triggerSessionCompletion()
        }
        AudioManager.shared.playBell(.tibetanBowl)
        AudioManager.shared.speakPrompt("Practice complete. Remain in peace.")
        
        saveSession(completed: true)
    }
    
    private func saveSession(completed: Bool) {
        let finalRounds = completed ? totalRounds : max(1, currentRound - (phaseSecondsRemaining > 0 ? 1 : 0))
        let duration = totalSecondsElapsed
        
        guard duration > 0 else { return }
        
        let session = PracticeSession(
            practiceType: practiceType,
            rounds: finalRounds,
            inhaleDuration: ratio.inhale,
            holdInDuration: ratio.holdIn,
            exhaleDuration: ratio.exhale,
            holdOutDuration: ratio.holdOut,
            totalDuration: duration
        )
        
        repository.insertSession(session)
    }
    
    // MARK: - Guidance Helpers
    private func triggerPhaseChangeGuidance(step: BreathingStep) {
        if preferences.hapticsEnabled {
            HapticManager.shared.triggerPhaseChange()
        }
        
        // Play soft chime on standard transition
        if preferences.audioStyle == .bell || preferences.audioStyle == .both {
            AudioManager.shared.playBell(.chime)
        }
        
        // Vocal instruction
        if preferences.audioStyle == .voice || preferences.audioStyle == .both {
            let prompt = vocalPrompt(for: step)
            AudioManager.shared.speakPrompt(prompt)
        }
    }
    
    /// Generates vocal instructions dynamically, translating to Sanskrit if enabled.
    public func vocalPrompt(for step: BreathingStep) -> String {
        let sanskrit = preferences.sanskritMode
        
        let phaseText: String
        switch step.phase {
        case .inhale:
            phaseText = sanskrit ? "Puraka" : "Inhale"
        case .holdIn:
            phaseText = sanskrit ? "Antar Kumbhaka" : "Hold"
        case .exhale:
            phaseText = sanskrit ? "Rechaka" : "Exhale"
        case .holdOut:
            phaseText = sanskrit ? "Bahya Kumbhaka" : "Hold Out"
        }
        
        let nostrilText: String
        switch step.nostril {
        case .left:
            nostrilText = sanskrit ? "Ida" : "Left"
        case .right:
            nostrilText = sanskrit ? "Pingala" : "Right"
        case .both:
            nostrilText = ""
        }
        
        if nostrilText.isEmpty {
            return phaseText
        } else {
            return "\(phaseText) \(nostrilText)"
        }
    }
    
    /// Visual subtitle text for display.
    public var visualInstructionText: String {
        let step = engine.currentStep
        let sanskrit = preferences.sanskritMode
        
        switch step.phase {
        case .holdIn:
            return sanskrit ? "Antar Kumbhaka • Hold Full" : "Hold After Inhale"
        case .holdOut:
            return sanskrit ? "Bahya Kumbhaka • Hold Empty" : "Hold After Exhale"
        case .inhale, .exhale:
            let phaseText = step.phase == .inhale
                ? (sanskrit ? "Puraka" : "Inhale")
                : (sanskrit ? "Rechaka" : "Exhale")
            let nostrilText: String
            switch step.nostril {
            case .left:
                nostrilText = sanskrit ? "through Ida Nadi (Left)" : "through Left Nostril"
            case .right:
                nostrilText = sanskrit ? "through Pingala Nadi (Right)" : "through Right Nostril"
            case .both:
                nostrilText = sanskrit ? "through Sushumna (Both)" : "through Both Nostrils"
            }
            return "\(phaseText) \(nostrilText)"
        }
    }
}
