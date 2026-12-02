import SwiftUI
import SwiftData

@main
struct NadiShuddhiApp: App {
    @AppStorage("hasSeenWelcome") private var hasSeenWelcome = false
    
    // Shared database repository
    private let repository = SessionRepository.shared
    
    var body: some Scene {
        WindowGroup {
            Group {
                if !hasSeenWelcome {
                    WelcomeView()
                } else {
                    HomeView()
                }
            }
            // Bind the SwiftData container globally so @Query works throughout the project
            .modelContainer(repository.container)
            // Apply the user's persisted theme preference dynamically
            .applyTheme(repository.fetchPreferences().themeString)
        }
    }
}
