import Foundation
import SwiftData

@Model
public final class PracticeSession: Identifiable {
    @Attribute(.unique) public var id: UUID
    public var date: Date
    public var practiceTypeString: String
    public var rounds: Int
    public var inhaleDuration: Int
    public var holdInDuration: Int
    public var exhaleDuration: Int
    public var holdOutDuration: Int
    public var totalDuration: Int // in seconds
    
    public init(
        id: UUID = UUID(),
        date: Date = Date(),
        practiceType: PracticeType,
        rounds: Int,
        inhaleDuration: Int,
        holdInDuration: Int,
        exhaleDuration: Int,
        holdOutDuration: Int = 0,
        totalDuration: Int
    ) {
        self.id = id
        self.date = date
        self.practiceTypeString = practiceType.rawValue
        self.rounds = rounds
        self.inhaleDuration = inhaleDuration
        self.holdInDuration = holdInDuration
        self.exhaleDuration = exhaleDuration
        self.holdOutDuration = holdOutDuration
        self.totalDuration = totalDuration
    }
    
    /// Computed property to access the strongly-typed PracticeType.
    public var practiceType: PracticeType {
        get {
            PracticeType(rawValue: practiceTypeString) ?? .nadiShodhana
        }
        set {
            practiceTypeString = newValue.rawValue
        }
    }
}
