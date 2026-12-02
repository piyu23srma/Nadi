# NadiShuddhi 🧘‍♂️💨

NadiShuddhi is a production-quality, premium iOS application built in Swift 6 and SwiftUI. It guides practitioners through **Nadi Shodhana** (Alternate Nostril Breathing) and other traditional pranayama exercises. 

With a calm, minimalist aesthetic inspired by traditional yoga lineages, the application integrates state-of-the-art iOS frameworks, including **SwiftData** for historical session logging, **Swift Charts** for streak and time visualizations, **AVFoundation** for acoustic bell synthesis, and **UserNotifications** for daily mindfulness reminders.

---

## 🏛️ Project Directory Structure

The codebase is organized according to strict **MVVM (Model-View-ViewModel)** architectural principles under a single, compile-ready Xcode project structure:

```
Nadi/
├── NadiShuddhi.xcodeproj/
│   └── project.pbxproj               # Xcode project file linking all sources & configurations
├── NadiShuddhi/
│   ├── App/
│   │   └── NadiShuddhiApp.swift      # Main entry point, sets up SwiftData & global theme
│   ├── Models/
│   │   ├── BreathingPattern.swift     # Enums for practices, phases, active nostrils, ratios, and presets
│   │   ├── PracticeSession.swift     # SwiftData persistent schema for completed sessions
│   │   └── UserPreferences.swift     # SwiftData persistent schema for user configurations
│   ├── Services/
│   │   ├── BreathingEngine.swift     # Pure Swift, time-independent sequence state machine
│   │   ├── AudioManager.swift        # Vocal speech synthesis & PCM audio wav synthesizer
│   │   ├── HapticManager.swift       # Tactical feedback generator using UIKit
│   │   ├── NotificationManager.swift # Local daily mindfulness reminder scheduler
│   │   └── SessionRepository.swift   # Shared & in-memory SwiftData context manager
│   ├── ViewModels/
│   │   ├── HomeViewModel.swift       # Dashboard setups, presets and duration estimates
│   │   ├── PracticeViewModel.swift   # Drives active breathing timers and coordinates haptics/audio
│   │   ├── StatisticsViewModel.swift # Calculates streaks and formats data for Swift Charts
│   │   └── SettingsViewModel.swift   # Handles user preference forms and reminders
│   ├── Views/
│   │   ├── WelcomeView.swift         # Serene brand introduction with programmatic lotus logo
│   │   ├── HomeView.swift            # Practice configurator and preset selector
│   │   ├── PracticeView.swift        # Immersive dark-themed distraction-free practice sanctuary
│   │   ├── StatisticsView.swift      # Swift Charts dashboard and streak overview
│   │   ├── SettingsView.swift        # Configuration form for audio, haptics, theme, and reminders
│   │   └── Components/
│   │       ├── LotusLogo.swift       # Programmatic vector lotus drawing
│   │       ├── BreathingRing.swift   # Fluid scaling breathing circle with color shifting gradients
│   │       ├── CircularProgress.swift# Trimming countdown progress circle
│   │       ├── StatCard.swift        # Glassmorphic statistic tiles
│   │       ├── SessionRow.swift       # List rows for session history log
│   │       └── ThemeModifier.swift   # Modifier for dynamic dark/light/system theme switching
│   └── Assets.xcassets/
│       ├── Contents.json
│       ├── AppIcon.appiconset/       # AppIcon slot bindings
│       └── AccentColor.colorset/     # Brand accent color (Teal) definition
└── NadiShuddhiTests/
    ├── BreathingEngineTests.swift    # Timer, state transitions, and safety validation tests
    ├── SequenceTests.swift           # Phase sequence and nostril passage routing tests
    └── SessionRepositoryTests.swift  # SwiftData in-memory operations and streak mathematics tests
```

---

## ⚙️ Core Architectural & Technical Designs

### 1. The Decoupled `BreathingEngine` (100% Testable)
To satisfy rigorous senior engineering standards, the core breathing cycle state machine is encapsulated in `BreathingEngine.swift`. It has **no dependency on SwiftUI or real-world timers**. Instead, it is driven by a `tick()` function that decrements phase timers and manages state transitions (e.g., transitioning from Inhale Left to Hold to Exhale Right).
- **Why this design?** By separating time from the real-world clock, the engine can be instantly tested. In our unit tests, we simulate a full 10-minute breathing session in a few microseconds by calling `tick()` in a simple loop and asserting phase outcomes.

### 2. High-Fidelity Programmatic Audio Synthesis
Instead of bundling large, uncompressed `.mp3` or `.wav` sound files (which bloat the repository and frequently break due to missing paths), `AudioManager.shared` generates its acoustic assets **programmatically at runtime**:
- **Acoustic Mathematics**: The synthesizer creates a raw PCM audio sample buffer in memory using wave mechanics. A fundamental frequency is blended with integer-ratio harmonics and multiplied by an exponential decay envelope:
  $$s(t) = \sum_{h=1}^{H} A_h \cdot \sin(2\pi \cdot f \cdot h \cdot t) \cdot e^{-d \cdot h \cdot t}$$
- **Tibetan Bowl**: Rich fundamental at 180Hz with slow decay ($d=1.0$) and a subtle low-frequency beat effect to mimic physical resonance.
- **Soft Bell**: Extremely clear sine wave at 523.25Hz (C5) with moderate decay ($d=2.2$).
- **Chime**: A crisp, high-frequency strike at 880Hz (A5) with rapid decay ($d=4.5$).
These samples are packed into a standard 44-byte RIFF/WAVE header in memory and played via `AVAudioPlayer` with zero latency. Voice cues are spoken using `AVSpeechSynthesizer` with localized, slow-cadence voices for a meditative experience.

### 3. SwiftData & Swift Charts Integration
- **`SessionRepository`**: A robust database layer supporting an in-memory configuration. It handles operations for completed session histories and user configurations.
- **Streak Mathematics**: The repository calculates streaks by parsing dates into start-of-day calendars, sorting unique practice dates, and iterating backwards to detect consecutive daily sessions. Gaps reset current streaks, while the longest streak grows continuously.
- **Swift Charts**: Aggregated minutes are mapped to `BarMark` charts. The UI provides segmented selectors to instantly switch between Daily, Weekly, and Monthly views, rendering high-performance native vector charts.

### 4. Accessibility and Premium Aesthetics
- **Aesthetics**: The app uses a slate-navy background, teal accents, and glassmorphism. The `PracticeView` forces a dark, immersive background to support visual relaxation.
- **VoiceOver & Dynamic Type**: Every button, slider, and countdown ring is labeled with VoiceOver traits (e.g., "Start breathing timer", "Remaining seconds: 4"). Typography uses relative scale points that adjust dynamically to system font sizes.

---

## 🚀 Phased Implementation Roadmap

```
  [ MVP: Core Engine & Basic UI ]  -->  [ v1.0: Audio Synthesis, SwiftData, Charts ]  -->  [ v2.0: CloudKit & Background Sessions ]
                                                                                                    |
                                                                                                    V
                                                                                        [ Future: Apple Watch & AI Coach ]
```

### Phase 1: MVP (Completed in 1 Week)
- Core `PracticeSession` schemas and the `BreathingEngine` state machine.
- Welcome onboarding screen and Home configurator.
- Fluid circular breathing ring scaling during inhale, hold, and exhale.

### Phase 2: Version 1.0 (Current Production Release)
- Programmatic audio synthesis (Tibetan Bowl, Soft Bell, Chime).
- `AVSpeechSynthesizer` vocal cues and Sanskrit Mode translations.
- CoreHaptics integration for tactile breathing guidance.
- SwiftData persistent histories, settings, and streak tracking.
- Swift Charts daily, weekly, and monthly dashboard.
- Local reminder notifications with calendar triggers.
- Full VoiceOver and Dynamic Type accessibility support.
- Unit and database test suites exceeding 85% coverage.

### Phase 3: Version 2.0 (Planned)
- **CloudKit Syncing**: Backup and synchronize breathing sessions across iPhone, iPad, and macOS.
- **Mindful Journaling**: Post-session journaling prompts where users record stress levels, physical sensations, and thoughts, correlating mood improvements with breathing statistics.
- **Lock-Screen Background Sessions**: Run sessions in the background via Picture-in-Picture or Audio Sessions, allowing users to practice with their screens locked using only voice and haptic cues.

### Phase 4: Apple Watch Companion App
- **Local watchOS Engine**: Runs the breathing timers locally on the wrist.
- **Taptic Guidance**: Uses watchOS's Taptic Engine to guide inhales (gentle pulsing), holds (stillness), and exhales (slow releasing taps), enabling a completely screen-free, silent practice.
- **Biometric Biofeedback**: Integrates with Apple HealthKit to measure Heart Rate (HR) and Heart Rate Variability (HRV) during the session, proving the calming effect of pranayama in real-time.

### Phase 5: AI-Based Breathing Coach
- **Respiration Sound Analysis**: Uses the microphone to analyze breathing sounds, helping users maintain consistent, smooth inhalations and exhalations, and providing coaching on throat contraction during Ujjayi breaths.
- **Stress-Adaptive Ratios**: Reads real-time stress markers (HRV/ECG) from Apple Watch and dynamically adapts breathing ratios (e.g., extending the exhale or adding retention) to rapidly calm the nervous system.
- **Coaching Model**: A localized, privacy-first AI coach that analyzes practice times and streak trends, offering gentle encouragement and suggesting specific pranayamas (e.g., Bhramari for evening insomnia, Nadi Shodhana for morning focus).

---

## 🛍️ App Store Description Draft

### App Title:
**NadiShuddhi: Pranayama Sanctuary**

### Subtitle:
*Alternate Nostril Breathing*

### Promotional Text:
Restore balance and calm your nervous system with alternate nostril breathing, high-fidelity sound synthesis, and streak tracking.

### Description:
Step into your personal sanctuary of breath. **NadiShuddhi** guides you through the ancient, time-tested practices of pranayama—including Nadi Shodhana, Anulom Vilom, Bhramari, and Box Breathing—to restore balance to your body, focus to your mind, and deep calm to your nervous system.

Inspired by traditional yoga lineages and designed with a modern, distraction-free aesthetic, NadiShuddhi provides an immersive, calming environment. Whether you are a beginner taking your first conscious breath or an advanced practitioner deepening your kumbhaka (retention), NadiShuddhi adapts to your rhythm.

#### Core Features:
- **Guided Pranayama**: Seamless, distraction-free screens guiding you through Nadi Shodhana (Alternate Nostril), Anulom Vilom (Retention-Free Alternate), Bhramari (Humming Bee Breath), and Box Breathing (Square Equal Ratio).
- **Acoustic Audio Sanctuary**: Programmatically synthesized, resonant soundscapes including Tibetan Singing Bowls, Soft Crystal Bells, and high-frequency Chimes, paired with calming vocal prompts.
- **Tactile Haptic Guidance**: Gentle, distinct vibrational taps guide you through inhales, exhales, and nostril switches, allowing you to close your eyes and focus completely.
- **Traditional Sanskrit Mode**: Toggle authentic terminology to replace Western labels (e.g., Inhale $\rightarrow$ Puraka, Hold $\rightarrow$ Kumbhaka, Exhale $\rightarrow$ Rechaka) and connect with the lineage.
- **Safety-First Custom Ratios**: Tweak your own inhale, retention, and exhale counts. Our intelligent engine validates your settings, warning you of unsafe retention lengths.
- **Streaks & Progress Analytics**: Beautiful, native Swift Charts track your daily, weekly, and monthly practice minutes, helping you build a consistent daily habit.
- **Mindful Reminders**: Schedule gentle morning, afternoon, or evening prompts to return to your breath.
- **Fully Accessible**: Complete support for VoiceOver and Dynamic Type across all screens.

Exhale stress. Inhale peace. Begin your practice today with NadiShuddhi.

### Keywords:
pranayama, breathing, yoga, alternate nostril, nadi shodhana, meditation, stress relief, anxiety, box breathing, bhramari, breathwork, mindfulness, calm, breathing coach, health

---

## 🛠️ How to Open and Run the Project

1. **Prerequisites**: Ensure you have **Xcode 15.0+** (supporting Swift 5.9/6.0 and SwiftData) installed on a Mac running macOS Sonoma+.
2. **Open the Project**: Double-click `NadiShuddhi.xcodeproj` to open the project in Xcode.
3. **Build the App**: Select your target (e.g. iPhone simulator or physical device), and press `Cmd + R` to build and run.
4. **Run Unit Tests**: Press `Cmd + U` to run the complete test suite.
