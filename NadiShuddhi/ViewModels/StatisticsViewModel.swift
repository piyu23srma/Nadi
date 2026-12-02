import Foundation
import Observation

/// Struct representing aggregated data for Swift Charts.
public struct ChartDataPoint: Identifiable, Equatable {
    public var id: String { label }
    public let label: String     // Day name, week range, or month name
    public let date: Date        // Anchor date for sorting
    public let minutes: Double   // Total minutes practiced
}

/// Struct representing practice breakdown by type.
public struct PracticeBreakdown: Identifiable, Equatable {
    public var id: String { practiceType.rawValue }
    public let practiceType: PracticeType
    public let count: Int
    public let minutes: Double
}

/// ViewModel for calculating and preparing statistics and charts from breathing history.
@Observable
@MainActor
public final class StatisticsViewModel {
    private let repository: SessionRepository
    
    // Raw sessions
    public private(set) var sessions: [PracticeSession] = []
    
    // Aggregates
    public private(set) var totalSessions: Int = 0
    public private(set) var totalMinutes: Double = 0.0
    public private(set) var currentStreak: Int = 0
    public private(set) var longestStreak: Int = 0
    public private(set) var sanskritMode: Bool = false
    
    // Chart Data
    public private(set) var dailyPractice: [ChartDataPoint] = []
    public private(set) var weeklyPractice: [ChartDataPoint] = []
    public private(set) var monthlyPractice: [ChartDataPoint] = []
    public private(set) var practiceBreakdown: [PracticeBreakdown] = []
    
    // MARK: - Initializer
    public init(repository: SessionRepository = .shared) {
        self.repository = repository
        refreshStats()
    }
    
    // MARK: - Public API
    /// Refreshes all statistics and chart data points.
    public func refreshStats() {
        self.sessions = repository.fetchSessions()
        self.sanskritMode = repository.fetchPreferences().sanskritMode
        calculateAggregates()
        generateDailyChartData()
        generateWeeklyChartData()
        generateMonthlyChartData()
        generateBreakdownData()
    }
    
    /// Seeds realistic mock data for the last 30 days so charts are visually stunning on first run.
    public func seedMockDataIfEmpty() {
        let existing = repository.fetchSessions()
        guard existing.isEmpty else { return }
        
        let calendar = Calendar.current
        let now = Date()
        let practiceTypes: [PracticeType] = [.nadiShodhana, .bhramari, .suryaBhedi, .chandraBhedi]
        
        // Seed 22 sessions over the last 30 days with some gaps to test streaks
        let seedIndices = [0, 1, 2, 3, 5, 6, 7, 8, 9, 11, 12, 13, 15, 16, 17, 18, 20, 21, 22, 25, 26, 27]
        
        for offset in seedIndices {
            guard let sessionDate = calendar.date(byAdding: .day, value: -offset, to: now) else { continue }
            
            // Vary the practice type and rounds
            let type = practiceTypes[offset % practiceTypes.count]
            let rounds = type == .nadiShodhana ? 6 : (type == .bhramari ? 10 : 8)
            
            let inhale = 4
            let hold = type == .bhramari ? 0 : 4
            let exhale = type == .bhramari ? 8 : 4
            let holdOut = (type != .bhramari && offset % 3 == 0) ? 2 : 0
            
            let secondsPerRound: Int
            switch type {
            case .nadiShodhana: secondsPerRound = (inhale + max(1, hold) + exhale + holdOut) * 2
            case .bhramari: secondsPerRound = inhale + exhale
            case .suryaBhedi, .chandraBhedi: secondsPerRound = inhale + hold + exhale + holdOut
            }
            
            let totalSeconds = secondsPerRound * rounds
            
            let session = PracticeSession(
                id: UUID(),
                date: sessionDate,
                practiceType: type,
                rounds: rounds,
                inhaleDuration: inhale,
                holdInDuration: hold,
                exhaleDuration: exhale,
                holdOutDuration: holdOut,
                totalDuration: totalSeconds
            )
            repository.insertSession(session)
        }
        
        refreshStats()
    }
    
    /// Clears all session history.
    public func clearAllHistory() {
        for session in sessions {
            repository.deleteSession(session)
        }
        refreshStats()
    }
    
    // MARK: - Private Calculations
    private func calculateAggregates() {
        totalSessions = sessions.count
        
        let totalSeconds = sessions.reduce(0) { $0 + $1.totalDuration }
        totalMinutes = Double(totalSeconds) / 60.0
        
        calculateStreaks()
    }
    
    private func calculateStreaks() {
        guard !sessions.isEmpty else {
            currentStreak = 0
            longestStreak = 0
            return
        }
        
        let calendar = Calendar.current
        
        // Get unique dates sorted in descending order (newest first)
        let uniqueDates = Set(sessions.map { calendar.startOfDay(for: $0.date) })
        let sortedDates = uniqueDates.sorted(by: >)
        
        guard let newestDate = sortedDates.first else {
            currentStreak = 0
            longestStreak = 0
            return
        }
        
        let today = calendar.startOfDay(for: Date())
        let yesterday = calendar.date(byAdding: .day, value: -1, to: today)!
        
        // If the most recent session is older than yesterday, current streak is 0
        if newestDate < yesterday {
            currentStreak = 0
        } else {
            // Calculate current streak
            var streak = 0
            var checkDate = newestDate
            
            for date in sortedDates {
                if date == checkDate {
                    streak += 1
                    // Subtract 1 day to check the next expected consecutive day
                    checkDate = calendar.date(byAdding: .day, value: -1, to: checkDate)!
                } else if date < checkDate {
                    // There is a gap
                    break
                }
            }
            currentStreak = streak
        }
        
        // Calculate longest streak ever
        var maxStreak = 0
        var currentRunningStreak = 0
        var expectedDate: Date? = nil
        
        // Sort ascending (oldest first) to find growth patterns
        let sortedAscending = sortedDates.sorted()
        
        for date in sortedAscending {
            if let expected = expectedDate {
                if date == expected {
                    currentRunningStreak += 1
                } else if date == calendar.date(byAdding: .day, value: -1, to: expected)! {
                    // Duplicate date, ignore
                    continue
                } else {
                    // Gap detected, reset running streak
                    maxStreak = max(maxStreak, currentRunningStreak)
                    currentRunningStreak = 1
                }
            } else {
                currentRunningStreak = 1
            }
            expectedDate = calendar.date(byAdding: .day, value: 1, to: date)
        }
        
        longestStreak = max(maxStreak, currentRunningStreak)
    }
    
    private func generateDailyChartData() {
        let calendar = Calendar.current
        let now = Date()
        var points: [ChartDataPoint] = []
        
        let formatter = DateFormatter()
        formatter.dateFormat = "EEE" // e.g., "Mon"
        
        // Generate last 7 days
        for i in (0..<7).reversed() {
            guard let date = calendar.date(byAdding: .day, value: -i, to: now) else { continue }
            let startOfTargetDay = calendar.startOfDay(for: date)
            
            // Sum minutes for this day
            let seconds = sessions.filter {
                calendar.isDate($0.date, inSameDayAs: startOfTargetDay)
            }.reduce(0) { $0 + $1.totalDuration }
            
            let label = formatter.string(from: date)
            points.append(ChartDataPoint(label: label, date: startOfTargetDay, minutes: Double(seconds) / 60.0))
        }
        
        self.dailyPractice = points
    }
    
    private func generateWeeklyChartData() {
        let calendar = Calendar.current
        let now = Date()
        var points: [ChartDataPoint] = []
        
        // Generate last 4 weeks
        for i in (0..<4).reversed() {
            guard let date = calendar.date(byAdding: .weekOfYear, value: -i, to: now) else { continue }
            
            // Find start and end of that week
            let components = calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: date)
            guard let startOfWeek = calendar.date(from: components) else { continue }
            let endOfWeek = calendar.date(byAdding: .day, value: 7, to: startOfWeek)!
            
            // Sum minutes in this date range
            let seconds = sessions.filter {
                $0.date >= startOfWeek && $0.date < endOfWeek
            }.reduce(0) { $0 + $1.totalDuration }
            
            // Label e.g., "Wk -3" or "This Wk"
            let label = i == 0 ? "This Wk" : "Wk -\(i)"
            points.append(ChartDataPoint(label: label, date: startOfWeek, minutes: Double(seconds) / 60.0))
        }
        
        self.weeklyPractice = points
    }
    
    private func generateMonthlyChartData() {
        let calendar = Calendar.current
        let now = Date()
        var points: [ChartDataPoint] = []
        
        let formatter = DateFormatter()
        formatter.dateFormat = "MMM" // e.g., "Jun"
        
        // Generate last 6 months
        for i in (0..<6).reversed() {
            guard let date = calendar.date(byAdding: .month, value: -i, to: now) else { continue }
            
            let components = calendar.dateComponents([.year, .month], from: date)
            guard let startOfMonth = calendar.date(from: components) else { continue }
            let endOfMonth = calendar.date(byAdding: .month, value: 1, to: startOfMonth)!
            
            // Sum minutes in this month
            let seconds = sessions.filter {
                $0.date >= startOfMonth && $0.date < endOfMonth
            }.reduce(0) { $0 + $1.totalDuration }
            
            let label = formatter.string(from: date)
            points.append(ChartDataPoint(label: label, date: startOfMonth, minutes: Double(seconds) / 60.0))
        }
        
        self.monthlyPractice = points
    }
    
    private func generateBreakdownData() {
        var breakdown: [PracticeBreakdown] = []
        
        for type in PracticeType.allCases {
            let filtered = sessions.filter { $0.practiceType == type }
            let count = filtered.count
            let seconds = filtered.reduce(0) { $0 + $1.totalDuration }
            let minutes = Double(seconds) / 60.0
            
            if count > 0 {
                breakdown.append(PracticeBreakdown(practiceType: type, count: count, minutes: minutes))
            }
        }
        
        // Sort by usage count descending
        self.practiceBreakdown = breakdown.sorted(by: { $0.count > $1.count })
    }
}
