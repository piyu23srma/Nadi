import XCTest
@testable import NadiShuddhi

final class BreathingEngineTests: XCTestCase {
    
    func testEngineInitialization() {
        let ratio = BreathingRatio(inhale: 4, holdIn: 4, exhale: 4)
        let engine = BreathingEngine(practiceType: .nadiShodhana, ratio: ratio, totalRounds: 3)
        
        XCTAssertEqual(engine.currentRound, 1)
        XCTAssertEqual(engine.currentStepIndex, 0)
        XCTAssertEqual(engine.phaseSecondsRemaining, 4)
        XCTAssertEqual(engine.totalSecondsElapsed, 0)
        XCTAssertFalse(engine.isActive)
        XCTAssertFalse(engine.isCompleted)
    }
    
    func testTickDecrementsTime() {
        let ratio = BreathingRatio(inhale: 4, holdIn: 4, exhale: 4)
        let engine = BreathingEngine(practiceType: .nadiShodhana, ratio: ratio, totalRounds: 2)
        
        engine.start()
        XCTAssertTrue(engine.isActive)
        
        let transitioned = engine.tick()
        XCTAssertFalse(transitioned)
        XCTAssertEqual(engine.phaseSecondsRemaining, 3)
        XCTAssertEqual(engine.totalSecondsElapsed, 1)
    }
    
    func testPhaseTransitionsAfterTicks() {
        let ratio = BreathingRatio(inhale: 3, holdIn: 2, exhale: 3)
        let engine = BreathingEngine(practiceType: .nadiShodhana, ratio: ratio, totalRounds: 2)
        
        engine.start()
        
        XCTAssertFalse(engine.tick()) // remaining: 2
        XCTAssertFalse(engine.tick()) // remaining: 1
        
        let transitioned = engine.tick()
        XCTAssertTrue(transitioned)
        XCTAssertEqual(engine.currentStepIndex, 1)
        XCTAssertEqual(engine.currentPhase, .holdIn)
        XCTAssertEqual(engine.phaseSecondsRemaining, 2)
        XCTAssertEqual(engine.totalSecondsElapsed, 3)
    }
    
    func testSkipPhaseOption() {
        let ratio = BreathingRatio(inhale: 4, holdIn: 4, exhale: 4)
        let engine = BreathingEngine(practiceType: .nadiShodhana, ratio: ratio, totalRounds: 2)
        
        engine.start()
        XCTAssertEqual(engine.currentPhase, .inhale)
        XCTAssertEqual(engine.currentNostril, .left)
        
        engine.skipPhase()
        
        XCTAssertEqual(engine.currentStepIndex, 1)
        XCTAssertEqual(engine.currentPhase, .holdIn)
        XCTAssertEqual(engine.phaseSecondsRemaining, 4)
    }
    
    func testRoundsIncrementAndCompletionWithHoldOut() {
        let ratio = BreathingRatio(inhale: 2, holdIn: 1, exhale: 2, holdOut: 1)
        // Surya Bhedi round: Inhale R (2s) + Hold In (1s) + Exhale L (2s) + Hold Out (1s) = 6s per round
        let engine = BreathingEngine(practiceType: .suryaBhedi, ratio: ratio, totalRounds: 2)
        
        engine.start()
        
        for _ in 1...6 {
            engine.tick()
        }
        
        XCTAssertEqual(engine.currentRound, 2)
        XCTAssertEqual(engine.currentStepIndex, 0)
        XCTAssertFalse(engine.isCompleted)
        
        for _ in 1...6 {
            engine.tick()
        }
        
        XCTAssertTrue(engine.isCompleted)
        XCTAssertFalse(engine.isActive)
        XCTAssertEqual(engine.totalSecondsElapsed, 12)
    }
    
    func testNadiShodhanaPresetDurationMatchesEngine() {
        let ratio = BreathingRatio(inhale: 4, holdIn: 4, exhale: 4, holdOut: 2)
        let rounds = 3
        let engine = BreathingEngine(practiceType: .nadiShodhana, ratio: ratio, totalRounds: rounds)
        // Each side: 4 + 4 + 4 + 2 = 14s; full round = 28s; 3 rounds = 84s
        XCTAssertEqual(engine.totalDuration, 84)
    }
    
    func testRatioSafetyValidation() {
        let valid = BreathingRatio(inhale: 4, holdIn: 4, exhale: 4, holdOut: 2)
        XCTAssertEqual(valid.validationStatus, .valid)
        
        let tooShort = BreathingRatio(inhale: 1, holdIn: 0, exhale: 4)
        switch tooShort.validationStatus {
        case .invalid: XCTAssertTrue(true)
        default: XCTFail("Should be invalid")
        }
        
        let advancedHoldIn = BreathingRatio(inhale: 4, holdIn: 18, exhale: 8)
        switch advancedHoldIn.validationStatus {
        case .warning: XCTAssertTrue(true)
        default: XCTFail("Should trigger warning for 1:4.5 holdIn ratio")
        }
        
        let advancedHoldOut = BreathingRatio(inhale: 4, holdIn: 4, exhale: 4, holdOut: 18)
        switch advancedHoldOut.validationStatus {
        case .warning: XCTAssertTrue(true)
        default: XCTFail("Should trigger warning for >4x holdOut ratio")
        }
    }
}
