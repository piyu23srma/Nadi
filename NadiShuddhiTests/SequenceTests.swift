import XCTest
@testable import NadiShuddhi

final class SequenceTests: XCTestCase {
    
    func testNadiShodhanaSequenceWithoutHoldOut() {
        let ratio = BreathingRatio(inhale: 4, holdIn: 4, exhale: 4)
        let steps = BreathingEngine.generateSteps(for: .nadiShodhana, ratio: ratio)
        
        XCTAssertEqual(steps.count, 6)
        
        // 1. Inhale Left
        XCTAssertEqual(steps[0].phase, .inhale)
        XCTAssertEqual(steps[0].nostril, .left)
        
        // 2. Hold In Both
        XCTAssertEqual(steps[1].phase, .holdIn)
        XCTAssertEqual(steps[1].nostril, .both)
        
        // 3. Exhale Right
        XCTAssertEqual(steps[2].phase, .exhale)
        XCTAssertEqual(steps[2].nostril, .right)
        
        // 4. Inhale Right
        XCTAssertEqual(steps[3].phase, .inhale)
        XCTAssertEqual(steps[3].nostril, .right)
        
        // 5. Hold In Both
        XCTAssertEqual(steps[4].phase, .holdIn)
        XCTAssertEqual(steps[4].nostril, .both)
        
        // 6. Exhale Left
        XCTAssertEqual(steps[5].phase, .exhale)
        XCTAssertEqual(steps[5].nostril, .left)
    }
    
    func testNadiShodhanaSequenceWithHoldOut() {
        let ratio = BreathingRatio(inhale: 4, holdIn: 4, exhale: 6, holdOut: 2)
        let steps = BreathingEngine.generateSteps(for: .nadiShodhana, ratio: ratio)
        
        XCTAssertEqual(steps.count, 8)
        
        // 1. Inhale Left
        XCTAssertEqual(steps[0], BreathingStep(phase: .inhale, nostril: .left, duration: 4))
        // 2. Hold In
        XCTAssertEqual(steps[1], BreathingStep(phase: .holdIn, nostril: .both, duration: 4))
        // 3. Exhale Right
        XCTAssertEqual(steps[2], BreathingStep(phase: .exhale, nostril: .right, duration: 6))
        // 4. Hold Out (after Right Exhale)
        XCTAssertEqual(steps[3], BreathingStep(phase: .holdOut, nostril: .both, duration: 2))
        // 5. Inhale Right
        XCTAssertEqual(steps[4], BreathingStep(phase: .inhale, nostril: .right, duration: 4))
        // 6. Hold In
        XCTAssertEqual(steps[5], BreathingStep(phase: .holdIn, nostril: .both, duration: 4))
        // 7. Exhale Left
        XCTAssertEqual(steps[6], BreathingStep(phase: .exhale, nostril: .left, duration: 6))
        // 8. Hold Out (after Left Exhale)
        XCTAssertEqual(steps[7], BreathingStep(phase: .holdOut, nostril: .both, duration: 2))
    }
    
    func testNadiShodhanaSequenceWithZeroHoldIn() {
        let ratio = BreathingRatio(inhale: 4, holdIn: 0, exhale: 4)
        let steps = BreathingEngine.generateSteps(for: .nadiShodhana, ratio: ratio)
        
        XCTAssertEqual(steps.count, 6)
        
        // Ensure holdIn steps are safeguarded to at least 1 second
        XCTAssertEqual(steps[1].phase, .holdIn)
        XCTAssertEqual(steps[1].duration, 1)
        XCTAssertEqual(steps[4].phase, .holdIn)
        XCTAssertEqual(steps[4].duration, 1)
    }
    
    func testBhramariSequence() {
        let ratio = BreathingRatio(inhale: 4, holdIn: 0, exhale: 8)
        let steps = BreathingEngine.generateSteps(for: .bhramari, ratio: ratio)
        
        XCTAssertEqual(steps.count, 2)
        XCTAssertEqual(steps[0], BreathingStep(phase: .inhale, nostril: .both, duration: 4))
        XCTAssertEqual(steps[1], BreathingStep(phase: .exhale, nostril: .both, duration: 8))
    }
    
    func testSuryaBhediSequenceWithHoldOut() {
        let ratio = BreathingRatio(inhale: 4, holdIn: 4, exhale: 6, holdOut: 2)
        let steps = BreathingEngine.generateSteps(for: .suryaBhedi, ratio: ratio)
        
        XCTAssertEqual(steps.count, 4)
        XCTAssertEqual(steps[0], BreathingStep(phase: .inhale, nostril: .right, duration: 4))
        XCTAssertEqual(steps[1], BreathingStep(phase: .holdIn, nostril: .both, duration: 4))
        XCTAssertEqual(steps[2], BreathingStep(phase: .exhale, nostril: .left, duration: 6))
        XCTAssertEqual(steps[3], BreathingStep(phase: .holdOut, nostril: .both, duration: 2))
    }
    
    func testChandraBhediSequenceWithHoldOut() {
        let ratio = BreathingRatio(inhale: 4, holdIn: 4, exhale: 6, holdOut: 3)
        let steps = BreathingEngine.generateSteps(for: .chandraBhedi, ratio: ratio)
        
        XCTAssertEqual(steps.count, 4)
        XCTAssertEqual(steps[0], BreathingStep(phase: .inhale, nostril: .left, duration: 4))
        XCTAssertEqual(steps[1], BreathingStep(phase: .holdIn, nostril: .both, duration: 4))
        XCTAssertEqual(steps[2], BreathingStep(phase: .exhale, nostril: .right, duration: 6))
        XCTAssertEqual(steps[3], BreathingStep(phase: .holdOut, nostril: .both, duration: 3))
    }
    
    func testOnlyFourPracticesExist() {
        XCTAssertEqual(PracticeType.allCases, [.nadiShodhana, .bhramari, .suryaBhedi, .chandraBhedi])
    }
}
