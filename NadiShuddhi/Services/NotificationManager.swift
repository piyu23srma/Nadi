import Foundation
import UserNotifications

/// Service to handle local notifications and practice reminders.
public final class NotificationManager {
    @MainActor public static let shared = NotificationManager()
    
    private init() {}
    
    /// Requests authorization to send local notifications.
    public func requestAuthorization(completion: @escaping (Bool) -> Void) {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound]) { granted, error in
            if let error = error {
                print("Error requesting notification authorization: \(error)")
            }
            completion(granted)
        }
    }
    
    /// Checks the current authorization status.
    public func checkAuthorizationStatus(completion: @escaping (UNAuthorizationStatus) -> Void) {
        UNUserNotificationCenter.current().getNotificationSettings { settings in
            completion(settings.authorizationStatus)
        }
    }
    
    /// Schedules a daily reminder at a specific hour and minute.
    /// - Parameters:
    ///   - timeString: Time in "HH:MM" format (24-hour)
    public func scheduleDailyReminder(at timeString: String, completion: @escaping (Bool) -> Void) {
        // Parse time
        let components = timeString.split(separator: ":")
        guard components.count == 2,
              let hour = Int(components[0]),
              let minute = Int(components[1]) else {
            completion(false)
            return
        }
        
        // First check authorization
        checkAuthorizationStatus { [weak self] status in
            guard let self = self else { return }
            
            if status == .authorized {
                self.performScheduling(hour: hour, minute: minute, completion: completion)
            } else if status == .notDetermined {
                self.requestAuthorization { granted in
                    if granted {
                        self.performScheduling(hour: hour, minute: minute, completion: completion)
                    } else {
                        completion(false)
                    }
                }
            } else {
                // Denied or restricted
                completion(false)
            }
        }
    }
    
    private func performScheduling(hour: Int, minute: Int, completion: @escaping (Bool) -> Void) {
        // Cancel existing daily reminders
        cancelAllReminders()
        
        let content = UNMutableNotificationContent()
        content.title = "NadiShuddhi Pranayama"
        
        // Calming, meditative prompts
        let prompts = [
            "Time for your pranayama practice. Return to your breath.",
            "NadiShuddhi is ready for today's session. Restore your inner balance.",
            "A few minutes of mindful breathing can reset your day. Pause and practice now.",
            "Inhale peace, exhale stress. Your practice awaits."
        ]
        
        content.body = prompts.randomElement() ?? "Time for your pranayama practice."
        content.sound = .default
        
        var dateComponents = DateComponents()
        dateComponents.hour = hour
        dateComponents.minute = minute
        
        // Daily trigger
        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        
        let request = UNNotificationRequest(
            identifier: "nadishuddhi_daily_reminder",
            content: content,
            trigger: trigger
        )
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Failed to schedule notification: \(error)")
                completion(false)
            } else {
                completion(true)
            }
        }
    }
    
    /// Cancels all pending notifications.
    public func cancelAllReminders() {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: ["nadishuddhi_daily_reminder"])
    }
}
