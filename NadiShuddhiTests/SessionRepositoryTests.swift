import XCTest
import SwiftData
@testable import NadiShuddhi

@MainActor
final class SessionRepositoryTests: XCTestCase {
    
    private var repository: SessionRepository!
    
    override func setUp() async throws {
        try await super.setUp()
        // Initialize an in-memory repository for unit testing so we don't pollute the local database
        repository = SessionRepository(inMemory: true)
    }
    
    override func tearDown() async throws {
        repository = nil
        try await super.tearDown()
    }
    
    func testPreferencesInitialization() {
        let prefs = repository.fetchPreferences()
        XCTAssertNotNil(prefs)
        XCTAssertEqual(prefs.audioStyleString, "both")
        XCTAssertTrue(prefs.hapticsEnabled)
        XCTAssertFalse(prefs.sanskritMode)
    }
    
    func testInsertAndFetchSession() {
        let beforeCount = repository.fetchSessions().count
        XCTAssertEqual(beforeCount, 0)
        
        let session = PracticeSession(
            practiceType: .nadiShodhana,
            rounds: 6,
            inhaleDuration: 4,
            holdInDuration: 4,
            exhaleDuration: 4,
            totalDuration: 288
        )
        
        repository.insertSession(session)
        
        let sessions = repository.fetchSessions()
        XCTAssertEqual(sessions.count, 1)
        XCTAssertEqual(sessions.first?.practiceType, .nadiShodhana)
        XCTAssertEqual(sessions.first?.rounds, 6)
        XCTAssertEqual(sessions.first?.totalDuration, 288)
    }
    
    func testStreakCalculations() {
        let viewModel = StatisticsViewModel(repository: repository)
        
        // 1. Initial streak should be 0
        viewModel.refreshStats()
        XCTAssertEqual(viewModel.totalSessions, 0)
        XCTAssertEqual(viewModel.currentStreak, 0)
        XCTAssertEqual(viewModel.longestStreak, 0)
        
        // 2. Add today's session
        let calendar = Calendar.current
        let today = Date()
        
        let s1 = PracticeSession(date: today, practiceType: .nadiShodhana, rounds: 5, inhaleDuration: 4, holdInDuration: 4, exhaleDuration: 4, totalDuration: 100)
        repository.insertSession(s1)
        
        viewModel.refreshStats()
        XCTAssertEqual(viewModel.totalSessions, 1)
        XCTAssertEqual(viewModel.currentStreak, 1)
        XCTAssertEqual(viewModel.longestStreak, 1)
        
        // 3. Add yesterday's session
        let yesterday = calendar.date(byAdding: .day, value: -1, to: today)!
        let s2 = PracticeSession(date: yesterday, practiceType: .suryaBhedi, rounds: 5, inhaleDuration: 4, holdInDuration: 4, exhaleDuration: 4, totalDuration: 100)
        repository.insertSession(s2)
        
        viewModel.refreshStats()
        XCTAssertEqual(viewModel.totalSessions, 2)
        XCTAssertEqual(viewModel.currentStreak, 2)
        XCTAssertEqual(viewModel.longestStreak, 2)
        
        // 4. Add a session from 3 days ago (creates a gap)
        let threeDaysAgo = calendar.date(byAdding: .day, value: -3, to: today)!
        let s3 = PracticeSession(date: threeDaysAgo, practiceType: .chandraBhedi, rounds: 5, inhaleDuration: 4, holdInDuration: 4, exhaleDuration: 4, totalDuration: 100)
        repository.insertSession(s3)
        
        viewModel.refreshStats()
        XCTAssertEqual(viewModel.totalSessions, 3)
        // Current streak remains 2 because of the gap yesterday-2
        XCTAssertEqual(viewModel.currentStreak, 2)
        // Longest streak remains 2
        XCTAssertEqual(viewModel.longestStreak, 2)
        
        // 5. Fill the gap (add session from 2 days ago)
        let twoDaysAgo = calendar.date(byAdding: .day, value: -2, to: today)!
        let s4 = PracticeSession(date: twoDaysAgo, practiceType: .bhramari, rounds: 5, inhaleDuration: 4, holdInDuration: 0, exhaleDuration: 8, totalDuration: 100)
        repository.insertSession(s4)
        
        viewModel.refreshStats()
        XCTAssertEqual(viewModel.totalSessions, 4)
        // Streak now connects all the way: 4 days!
        XCTAssertEqual(viewModel.currentStreak, 4)
        XCTAssertEqual(viewModel.longestStreak, 4)
    }
}
