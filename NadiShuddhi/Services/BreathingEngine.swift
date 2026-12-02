import Foundation

/// A single discrete step in a breathing sequence.
public struct BreathingStep: Equatable {
    public let phase: BreathingPhase
    public let nostril: ActiveNostril
    public let duration: Int
    
    public init(phase: BreathingPhase, nostril: ActiveNostril, duration: Int) {
        self.phase = phase
        self.nostril = nostril
        self.duration = duration
    }
}

/// A decoupled, tick-based state machine for breathing exercises.
/// Independent of the UI and system timers, making it completely unit-testable.
public final class BreathingEngine {
    // MARK: - Properties
    public let practiceType: PracticeType
    public let ratio: BreathingRatio
    public let totalRounds: Int
    
    // Core State
    public private(set) var currentRound: Int = 1
    public private(set) var currentStepIndex: Int = 0
    public private(set) var phaseSecondsRemaining: Int = 0
    public private(set) var totalSecondsElapsed: Int = 0
    public private(set) var isCompleted: Bool = false
    public private(set) var isActive: Bool = false
    
    // Sequence of steps for a single round
    public let roundSteps: [BreathingStep]
    
    // Delegates or callbacks for phase changes
    public var onPhaseChange: ((BreathingStep) -> Void)?
    public var onNostrilChange: ((ActiveNostril) -> Void)?
    public var onRoundChange: ((Int) -> Void)?
    public var onCompletion: (() -> Void)?
    
    // MARK: - Initializer
    public init(practiceType: PracticeType, ratio: BreathingRatio, totalRounds: Int) {
        self.practiceType = practiceType
        self.ratio = ratio
        self.totalRounds = totalRounds
        self.roundSteps = Self.generateSteps(for: practiceType, ratio: ratio)
        
        reset()
    }
    
    // MARK: - Static Generator
    /// Generates the breathing steps for a single round of a given practice and ratio.
    public static func generateSteps(for type: PracticeType, ratio: BreathingRatio) -> [BreathingStep] {
        switch type {
        case .nadiShodhana:
            // Traditional Nadi Shodhana round with optional Bahya Kumbhaka (hold after exhale):
            // 1. Inhale Left, 2. Hold In, 3. Exhale Right, 4. Hold Out (if > 0),
            // 5. Inhale Right, 6. Hold In, 7. Exhale Left, 8. Hold Out (if > 0)
            // We ensure that Hold In is at least 1 second to mark the nostril transition pause.
            let holdDuration = max(1, ratio.holdIn)
            return [
                BreathingStep(phase: .inhale, nostril: .left, duration: ratio.inhale),
                BreathingStep(phase: .holdIn, nostril: .both, duration: holdDuration),
                BreathingStep(phase: .exhale, nostril: .right, duration: ratio.exhale),
                BreathingStep(phase: .holdOut, nostril: .both, duration: ratio.holdOut),
                BreathingStep(phase: .inhale, nostril: .right, duration: ratio.inhale),
                BreathingStep(phase: .holdIn, nostril: .both, duration: holdDuration),
                BreathingStep(phase: .exhale, nostril: .left, duration: ratio.exhale),
                BreathingStep(phase: .holdOut, nostril: .both, duration: ratio.holdOut)
            ].filter { $0.duration > 0 }
            
        case .bhramari:
            // Humming Bee Breath:
            // 1. Inhale Both, 2. Exhale Both (with Humming)
            return [
                BreathingStep(phase: .inhale, nostril: .both, duration: ratio.inhale),
                BreathingStep(phase: .exhale, nostril: .both, duration: ratio.exhale)
            ].filter { $0.duration > 0 }
            
        case .suryaBhedi:
            // Surya Bhedi: Inhale Right, Hold In, Exhale Left, Hold Out (if > 0)
            return [
                BreathingStep(phase: .inhale, nostril: .right, duration: ratio.inhale),
                BreathingStep(phase: .holdIn, nostril: .both, duration: ratio.holdIn),
                BreathingStep(phase: .exhale, nostril: .left, duration: ratio.exhale),
                BreathingStep(phase: .holdOut, nostril: .both, duration: ratio.holdOut)
            ].filter { $0.duration > 0 }
            
        case .chandraBhedi:
            // Chandra Bhedi: Inhale Left, Hold In, Exhale Right, Hold Out (if > 0)
            return [
                BreathingStep(phase: .inhale, nostril: .left, duration: ratio.inhale),
                BreathingStep(phase: .holdIn, nostril: .both, duration: ratio.holdIn),
                BreathingStep(phase: .exhale, nostril: .right, duration: ratio.exhale),
                BreathingStep(phase: .holdOut, nostril: .both, duration: ratio.holdOut)
            ].filter { $0.duration > 0 }
        }
    }
    
    // MARK: - Computed Properties
    public var currentStep: BreathingStep {
        guard !roundSteps.isEmpty && currentStepIndex < roundSteps.count else {
            return BreathingStep(phase: .inhale, nostril: .both, duration: 0)
        }
        return roundSteps[currentStepIndex]
    }
    
    public var currentPhase: BreathingPhase { currentStep.phase }
    public var currentNostril: ActiveNostril { currentStep.nostril }
    public var phaseSecondsElapsed: Int { currentStep.duration - phaseSecondsRemaining }
    
    /// Estimated total duration of the session in seconds.
    public var totalDuration: Int {
        let durationPerRound = roundSteps.reduce(0) { $0 + $1.duration }
        return durationPerRound * totalRounds
    }
    
    // MARK: - Actions
    public func start() {
        guard !isCompleted else { return }
        isActive = true
        if totalSecondsElapsed == 0 && !roundSteps.isEmpty {
            // Trigger initial state callbacks
            onRoundChange?(currentRound)
            onNostrilChange?(currentNostril)
            onPhaseChange?(currentStep)
        }
    }
    
    public func pause() {
        isActive = false
    }
    
    public func reset() {
        currentRound = 1
        currentStepIndex = 0
        isCompleted = false
        isActive = false
        totalSecondsElapsed = 0
        
        if !roundSteps.isEmpty {
            phaseSecondsRemaining = roundSteps[0].duration
        } else {
            phaseSecondsRemaining = 0
        }
    }
    
    /// Advances the engine state by one second.
    /// - Returns: True if a phase transition occurred during this tick.
    @discardableResult
    public func tick() -> Bool {
        guard isActive && !isCompleted else { return false }
        
        totalSecondsElapsed += 1
        phaseSecondsRemaining -= 1
        
        if phaseSecondsRemaining <= 0 {
            transitionToNextStep()
            return true
        }
        
        return false
    }
    
    /// Instantly skips the current phase and moves to the next.
    public func skipPhase() {
        guard !isCompleted else { return }
        let wasActive = isActive
        isActive = true // Temporarily set active so tick logic works
        transitionToNextStep()
        isActive = wasActive
    }
    
    // MARK: - Private Helper Methods
    private func transitionToNextStep() {
        let oldNostril = currentNostril
        let oldRound = currentRound
        
        if currentStepIndex + 1 < roundSteps.count {
            // Move to next step in current round
            currentStepIndex += 1
        } else {
            // Last step of the round complete
            if currentRound < totalRounds {
                // Move to next round
                currentRound += 1
                currentStepIndex = 0
            } else {
                // All rounds completed
                completeSession()
                return
            }
        }
        
        // Update remaining seconds for new step
        phaseSecondsRemaining = currentStep.duration
        
        // Trigger callbacks
        if currentRound != oldRound {
            onRoundChange?(currentRound)
        }
        if currentNostril != oldNostril {
            onNostrilChange?(currentNostril)
        }
        onPhaseChange?(currentStep)
    }
    
    private func completeSession() {
        isCompleted = true
        isActive = false
        phaseSecondsRemaining = 0
        onCompletion?()
    }
}
