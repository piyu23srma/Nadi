import Foundation
import SwiftData

@Model
public final class UserPreferences {
    public var audioStyleString: String // "voice", "bell", "both", "silent"
    public var hapticsEnabled: Bool
    public var sanskritMode: Bool
    public var reminderEnabled: Bool
    public var reminderTimeString: String // "HH:MM" format
    public var themeString: String // "dark", "light", "system"
    public var animationStyleString: String // "fluid", "pulsing"
    
    // Default or custom ratio values
    public var customInhale: Int
    public var customHoldIn: Int
    public var customExhale: Int
    public var customHoldOut: Int
    
    public init(
        audioStyleString: String = "both",
        hapticsEnabled: Bool = true,
        sanskritMode: Bool = false,
        reminderEnabled: Bool = false,
        reminderTimeString: String = "08:00",
        themeString: String = "system",
        animationStyleString: String = "fluid",
        customInhale: Int = 4,
        customHoldIn: Int = 4,
        customExhale: Int = 4,
        customHoldOut: Int = 0
    ) {
        self.audioStyleString = audioStyleString
        self.hapticsEnabled = hapticsEnabled
        self.sanskritMode = sanskritMode
        self.reminderEnabled = reminderEnabled
        self.reminderTimeString = reminderTimeString
        self.themeString = themeString
        self.animationStyleString = animationStyleString
        self.customInhale = customInhale
        self.customHoldIn = customHoldIn
        self.customExhale = customExhale
        self.customHoldOut = customHoldOut
    }
    
    /// Strong enum typing for audio style
    public enum AudioStyle: String, CaseIterable, Identifiable {
        case voice = "voice"
        case bell = "bell"
        case both = "both"
        case silent = "silent"
        
        public var id: String { self.rawValue }
        
        public var displayName: String {
            switch self {
            case .voice: return "Voice Only"
            case .bell: return "Bell Only"
            case .both: return "Voice & Bell"
            case .silent: return "Silent"
            }
        }
    }
    
    public var audioStyle: AudioStyle {
        get {
            AudioStyle(rawValue: audioStyleString) ?? .both
        }
        set {
            audioStyleString = newValue.rawValue
        }
    }
    
    /// Strong enum typing for theme
    public enum ThemePreference: String, CaseIterable, Identifiable {
        case dark = "dark"
        case light = "light"
        case system = "system"
        
        public var id: String { self.rawValue }
        
        public var displayName: String {
            switch self {
            case .dark: return "Dark Mode"
            case .light: return "Light Mode"
            case .system: return "System Setting"
            }
        }
    }
    
    public var theme: ThemePreference {
        get {
            ThemePreference(rawValue: themeString) ?? .system
        }
        set {
            themeString = newValue.rawValue
        }
    }
    
    /// Strong enum typing for animation style
    public enum AnimationStyle: String, CaseIterable, Identifiable {
        case fluid = "fluid"
        case pulsing = "pulsing"
        
        public var id: String { self.rawValue }
        
        public var displayName: String {
            switch self {
            case .fluid: return "Fluid Circle"
            case .pulsing: return "Lotus Pulse"
            }
        }
    }
    
    public var animationStyle: AnimationStyle {
        get {
            AnimationStyle(rawValue: animationStyleString) ?? .fluid
        }
        set {
            animationStyleString = newValue.rawValue
        }
    }
    
    /// Helper to fetch custom ratio as a BreathingRatio struct
    public var customRatio: BreathingRatio {
        get {
            BreathingRatio(inhale: customInhale, holdIn: customHoldIn, exhale: customExhale, holdOut: customHoldOut)
        }
        set {
            customInhale = newValue.inhale
            customHoldIn = newValue.holdIn
            customExhale = newValue.exhale
            customHoldOut = newValue.holdOut
        }
    }
}
