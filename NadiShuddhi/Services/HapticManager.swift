import UIKit

/// Service to handle system tactile feedback.
public final class HapticManager {
    @MainActor public static let shared = HapticManager()
    
    private var isHapticsEnabled: Bool = true
    
    private init() {}
    
    /// Enable or disable haptics globally.
    public func setHapticsEnabled(_ enabled: Bool) {
        self.isHapticsEnabled = enabled
    }
    
    /// Trigger a gentle haptic tap for standard breath phase changes.
    public func triggerPhaseChange() {
        guard isHapticsEnabled else { return }
        
        DispatchQueue.main.async {
            let generator = UIImpactFeedbackGenerator(style: .light)
            generator.prepare()
            generator.impactOccurred()
        }
    }
    
    /// Trigger a slightly firmer haptic tap when switching nostrils.
    public func triggerNostrilSwitch() {
        guard isHapticsEnabled else { return }
        
        DispatchQueue.main.async {
            let generator = UIImpactFeedbackGenerator(style: .medium)
            generator.prepare()
            generator.impactOccurred()
        }
    }
    
    /// Trigger a dual success haptic wave on completing a breathing session.
    public func triggerSessionCompletion() {
        guard isHapticsEnabled else { return }
        
        DispatchQueue.main.async {
            let generator = UINotificationFeedbackGenerator()
            generator.prepare()
            generator.notificationOccurred(.success)
        }
    }
    
    /// Trigger a warning haptic tap.
    public func triggerWarning() {
        guard isHapticsEnabled else { return }
        
        DispatchQueue.main.async {
            let generator = UINotificationFeedbackGenerator()
            generator.prepare()
            generator.notificationOccurred(.warning)
        }
    }
}
