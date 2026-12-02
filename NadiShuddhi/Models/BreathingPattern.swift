import Foundation

/// The type of pranayama practice.
public enum PracticeType: String, Codable, CaseIterable, Identifiable, Sendable {
    case nadiShodhana = "Nadi Shodhana"
    case bhramari = "Bhramari"
    case suryaBhedi = "Surya Bhedi"
    case chandraBhedi = "Chandra Bhedi"
    
    public var id: String { self.rawValue }
    
    /// Sanskrit name for the practice.
    public var sanskritName: String {
        switch self {
        case .nadiShodhana: return "Nadi Shodhana Pranayama"
        case .bhramari: return "Bhramari Pranayama"
        case .suryaBhedi: return "Surya Bhedana Pranayama"
        case .chandraBhedi: return "Chandra Bhedana Pranayama"
        }
    }
    
    /// Display name based on Sanskrit mode setting.
    public func displayName(sanskritMode: Bool) -> String {
        return sanskritMode ? sanskritName : rawValue
    }
    
    /// Description of the practice.
    public var description: String {
        switch self {
        case .nadiShodhana:
            return "Alternate Nostril Breathing with breath retention. Purifies the nadis (energy channels), balances the left and right hemispheres of the brain, and induces deep mental calm."
        case .bhramari:
            return "Humming Bee Breath. Making a soft humming sound during exhale. Instantly relieves stress, reduces anxiety, and calms an overactive mind."
        case .suryaBhedi:
            return "Right Nostril Breathing. Inhaling through the right nostril and exhaling through the left. Generates internal body heat, stimulates the sympathetic nervous system, and increases alertness and physical energy."
        case .chandraBhedi:
            return "Left Nostril Breathing. Inhaling through the left nostril and exhaling through the right. Cools the physical body, activates the parasympathetic nervous system, and induces deep mental calm and relaxation."
        }
    }
}

/// The phases of a single breath cycle.
public enum BreathingPhase: String, Codable, CaseIterable {
    case inhale = "Inhale"
    case holdIn = "Hold (In)"
    case exhale = "Exhale"
    case holdOut = "Hold (Out)"
    
    /// Sanskrit terminology.
    public var sanskritName: String {
        switch self {
        case .inhale: return "Puraka"
        case .holdIn: return "Antar Kumbhaka"
        case .exhale: return "Rechaka"
        case .holdOut: return "Bahya Kumbhaka"
        }
    }
    
    /// Display name based on Sanskrit mode setting.
    public func displayName(sanskritMode: Bool) -> String {
        return sanskritMode ? sanskritName : rawValue
    }
}

/// The active nostril or passage for breathing.
public enum ActiveNostril: String, Codable, CaseIterable {
    case left = "Left Nostril"
    case right = "Right Nostril"
    case both = "Both Nostrils"
    
    /// Sanskrit terminology.
    public var sanskritName: String {
        switch self {
        case .left: return "Ida Nadi"
        case .right: return "Pingala Nadi"
        case .both: return "Sushumna Nadi"
        }
    }
    
    /// Display name based on Sanskrit mode setting.
    public func displayName(sanskritMode: Bool) -> String {
        return sanskritMode ? sanskritName : rawValue
    }
}

/// Struct representing the ratio of a breathing cycle.
public struct BreathingRatio: Codable, Equatable, Hashable, Sendable {
    public var inhale: Int
    public var holdIn: Int
    public var exhale: Int
    public var holdOut: Int
    
    public init(inhale: Int, holdIn: Int, exhale: Int, holdOut: Int = 0) {
        self.inhale = inhale
        self.holdIn = holdIn
        self.exhale = exhale
        self.holdOut = holdOut
    }
    
    /// Formatting as a ratio string, e.g., "4:4:4:0" -> "4:4:4", "4:4:4:2" -> "4:4:4:2"
    public var displayString: String {
        if holdOut == 0 {
            return "\(inhale):\(holdIn):\(exhale)"
        } else {
            return "\(inhale):\(holdIn):\(exhale):\(holdOut)"
        }
    }
    
    /// Validate if a ratio is safe for practice.
    /// Retention should not be excessively longer than comfortable.
    /// Advanced ratios (e.g. 1:4:2) require warning.
    public var validationStatus: ValidationStatus {
        if inhale < 2 || exhale < 2 {
            return .invalid("Inhale and exhale must be at least 2 seconds.")
        }
        if inhale > 30 || exhale > 30 || holdIn > 60 || holdOut > 60 {
            return .invalid("Durations cannot exceed safety limits (30s for breath, 60s for retention).")
        }
        
        // Classic yoga ratio is 1:4:2 (Inhale:Hold:Exhale)
        // If hold is more than 4 times inhale, flag warning.
        if holdIn > inhale * 4 || holdOut > inhale * 4 {
            return .warning("Advanced retention ratio. Practice with caution or under guidance.")
        }
        
        return .valid
    }
    
    public enum ValidationStatus: Equatable {
        case valid
        case warning(String)
        case invalid(String)
        
        public var isValid: Bool {
            switch self {
            case .valid, .warning: return true
            case .invalid: return false
            }
        }
    }
}

/// A preset configuration for breathing practices.
public struct BreathingPreset: Identifiable, Equatable, Sendable {
    public var id: String { name }
    public var name: String
    public var difficulty: DifficultyLevel
    public var practiceType: PracticeType
    public var ratio: BreathingRatio
    public var defaultRounds: Int
    
    public enum DifficultyLevel: String, CaseIterable, Sendable {
        case beginner = "Beginner"
        case intermediate = "Intermediate"
        case advanced = "Advanced"
        
        public var colorName: String {
            switch self {
            case .beginner: return "teal"
            case .intermediate: return "orange"
            case .advanced: return "purple"
            }
        }
    }
    
    public var estimatedDurationDescription: String {
        let secondsPerRound: Int
        switch practiceType {
        case .nadiShodhana:
            // Nadi Shodhana round has 2 full cycles:
            // (Left In, Hold In, Right Out, Hold Out) + (Right In, Hold In, Left Out, Hold Out).
            // Hold In is safeguarded to at least 1s; Hold Out is optional (>= 0s).
            secondsPerRound = (ratio.inhale + max(1, ratio.holdIn) + ratio.exhale + ratio.holdOut) * 2
        case .bhramari:
            // Bhramari round is Inhale + Exhale (Humming)
            secondsPerRound = ratio.inhale + ratio.exhale
        case .suryaBhedi, .chandraBhedi:
            // Surya Bhedi and Chandra Bhedi rounds have 1 cycle: Inhale, Hold In, Exhale, Hold Out.
            secondsPerRound = ratio.inhale + ratio.holdIn + ratio.exhale + ratio.holdOut
        }
        
        let totalSeconds = secondsPerRound * defaultRounds
        let minutes = totalSeconds / 60
        let seconds = totalSeconds % 60
        
        if seconds == 0 {
            return "\(minutes) min"
        } else {
            return "\(minutes)m \(seconds)s"
        }
    }
    
    /// Preset lists categorized by difficulty.
    public static let allPresets: [BreathingPreset] = [
        // Beginner Presets
        BreathingPreset(
            name: "Calming Flow",
            difficulty: .beginner,
            practiceType: .nadiShodhana,
            ratio: BreathingRatio(inhale: 4, holdIn: 4, exhale: 4),
            defaultRounds: 6
        ),
        BreathingPreset(
            name: "Gentle Humming",
            difficulty: .beginner,
            practiceType: .bhramari,
            ratio: BreathingRatio(inhale: 4, holdIn: 0, exhale: 6),
            defaultRounds: 8
        ),
        BreathingPreset(
            name: "Solar Activation",
            difficulty: .beginner,
            practiceType: .suryaBhedi,
            ratio: BreathingRatio(inhale: 4, holdIn: 0, exhale: 4),
            defaultRounds: 8
        ),
        BreathingPreset(
            name: "Lunar Cooling",
            difficulty: .beginner,
            practiceType: .chandraBhedi,
            ratio: BreathingRatio(inhale: 4, holdIn: 0, exhale: 4),
            defaultRounds: 8
        ),
        
        // Intermediate Presets
        BreathingPreset(
            name: "Deep Balance",
            difficulty: .intermediate,
            practiceType: .nadiShodhana,
            ratio: BreathingRatio(inhale: 4, holdIn: 8, exhale: 8),
            defaultRounds: 6
        ),
        BreathingPreset(
            name: "Classic Nadi",
            difficulty: .intermediate,
            practiceType: .nadiShodhana,
            ratio: BreathingRatio(inhale: 4, holdIn: 16, exhale: 8),
            defaultRounds: 5
        ),
        BreathingPreset(
            name: "Resonant Humming",
            difficulty: .intermediate,
            practiceType: .bhramari,
            ratio: BreathingRatio(inhale: 4, holdIn: 0, exhale: 8),
            defaultRounds: 10
        ),
        BreathingPreset(
            name: "Solar Pingala",
            difficulty: .intermediate,
            practiceType: .suryaBhedi,
            ratio: BreathingRatio(inhale: 4, holdIn: 4, exhale: 4),
            defaultRounds: 6
        ),
        BreathingPreset(
            name: "Lunar Ida",
            difficulty: .intermediate,
            practiceType: .chandraBhedi,
            ratio: BreathingRatio(inhale: 4, holdIn: 4, exhale: 4),
            defaultRounds: 6
        ),
        
        // Advanced Presets
        BreathingPreset(
            name: "Spiritual Union",
            difficulty: .advanced,
            practiceType: .nadiShodhana,
            ratio: BreathingRatio(inhale: 6, holdIn: 24, exhale: 12),
            defaultRounds: 5
        ),
        BreathingPreset(
            name: "Tranquil Silence",
            difficulty: .advanced,
            practiceType: .nadiShodhana,
            ratio: BreathingRatio(inhale: 8, holdIn: 32, exhale: 16),
            defaultRounds: 4
        ),
        BreathingPreset(
            name: "Deep Humming",
            difficulty: .advanced,
            practiceType: .bhramari,
            ratio: BreathingRatio(inhale: 6, holdIn: 0, exhale: 12),
            defaultRounds: 10
        ),
        BreathingPreset(
            name: "Solar Surya",
            difficulty: .advanced,
            practiceType: .suryaBhedi,
            ratio: BreathingRatio(inhale: 4, holdIn: 8, exhale: 8),
            defaultRounds: 6
        ),
        BreathingPreset(
            name: "Lunar Chandra",
            difficulty: .advanced,
            practiceType: .chandraBhedi,
            ratio: BreathingRatio(inhale: 4, holdIn: 8, exhale: 8),
            defaultRounds: 6
        )
    ]
    
    public static func presets(for level: DifficultyLevel) -> [BreathingPreset] {
        allPresets.filter { $0.difficulty == level }
    }
}
