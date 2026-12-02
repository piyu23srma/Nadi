import XCTest
import SwiftData
@testable import NadiShuddhi

final class CapacityTests: XCTestCase {
    
    @MainActor
    func testBreathingCapacityInitialization() {
        let capacity = BreathingCapacity(
            leftInhale: 8,
            leftExhale: 10,
            rightInhale: 8,
            rightExhale: 10,
            holdIn: 16,
            holdOut: 12
        )
        
        XCTAssertEqual(capacity.leftInhale, 8)
        XCTAssertEqual(capacity.leftExhale, 10)
        XCTAssertEqual(capacity.rightInhale, 8)
        XCTAssertEqual(capacity.rightExhale, 10)
        XCTAssertEqual(capacity.holdIn, 16)
        XCTAssertEqual(capacity.holdOut, 12)
    }
    
    @MainActor
    func testRepositoryCapacityInsertAndFetch() {
        // Initialize an in-memory repository for testing
        let repo = SessionRepository(inMemory: true)
        
        // Ensure no initial capacities exist
        let initialCapacities = repo.fetchCapacities()
        XCTAssertTrue(initialCapacities.isEmpty)
        
        // Insert a new capacity record
        let record = BreathingCapacity(
            leftInhale: 6,
            leftExhale: 6,
            rightInhale: 6,
            rightExhale: 6,
            holdIn: 6,
            holdOut: 6
        )
        repo.insertCapacity(record)
        
        // Fetch and assert
        let fetched = repo.fetchCapacities()
        XCTAssertEqual(fetched.count, 1)
        XCTAssertEqual(fetched.first?.leftInhale, 6)
        XCTAssertEqual(fetched.first?.holdIn, 6)
    }
}
