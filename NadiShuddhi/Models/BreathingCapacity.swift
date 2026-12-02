import Foundation
import SwiftData

/// SwiftData model representing a recorded breathing capacity test.
/// Stores the timestamp and the maximum comfortable duration (in seconds) for each metric.
@Model
public final class BreathingCapacity {
    @Attribute(.unique) public var id: UUID
    public var date: Date
    
    // Core breathing capacity metrics (in seconds)
    public var leftInhale: Int
    public var leftExhale: Int
    public var rightInhale: Int
    public var rightExhale: Int
    public var holdIn: Int   // Inner Hold (Antar Kumbhaka)
    public var holdOut: Int  // External Hold (Bahya Kumbhaka)
    
    public init(
        id: UUID = UUID(),
        date: Date = Date(),
        leftInhale: Int = 4,
        leftExhale: Int = 4,
        rightInhale: Int = 4,
        rightExhale: Int = 4,
        holdIn: Int = 4,
        holdOut: Int = 4
    ) {
        self.id = id
        self.date = date
        self.leftInhale = leftInhale
        self.leftExhale = leftExhale
        self.rightInhale = rightInhale
        self.rightExhale = rightExhale
        self.holdIn = holdIn
        self.holdOut = holdOut
    }
}
