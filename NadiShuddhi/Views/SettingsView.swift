import SwiftUI

/// Settings configuration screen for theme, audio, voice preview, haptics, Sanskrit mode, and reminders.
public struct SettingsView: View {
    @State private var viewModel = SettingsViewModel()
    @State private var reminderPreset: ReminderPreset = .morning
    
    public init() {}
    
    public enum ReminderPreset: String, CaseIterable, Identifiable {
        case morning = "Morning (8:00 AM)"
        case afternoon = "Afternoon (2:00 PM)"
        case evening = "Evening (7:00 PM)"
        case custom = "Custom Time"
        
        public var id: String { self.rawValue }
    }
    
    public var body: some View {
        Form {
            // MARK: - 1. Appearance
            Section {
                Picker(selection: $viewModel.selectedTheme) {
                    ForEach(UserPreferences.ThemePreference.allCases) { theme in
                        Text(theme.displayName).tag(theme)
                    }
                } label: {
                    settingsLabel("App Theme", icon: "circle.lefthalf.filled", color: .indigo)
                }
                .onChange(of: viewModel.selectedTheme) { _, _ in
                    viewModel.savePreferences()
                }
                
                Picker(selection: $viewModel.selectedAnimationStyle) {
                    ForEach(UserPreferences.AnimationStyle.allCases) { style in
                        Text(style.displayName).tag(style)
                    }
                } label: {
                    settingsLabel("Breathing Visual", icon: "aqi.medium", color: .teal)
                }
                .onChange(of: viewModel.selectedAnimationStyle) { _, _ in
                    viewModel.savePreferences()
                }
            } header: {
                Text("Appearance")
            }
            
            // MARK: - 2. Audio & Guidance
            Section {
                Picker(selection: $viewModel.audioStyle) {
                    ForEach(UserPreferences.AudioStyle.allCases) { style in
                        Text(style.displayName).tag(style)
                    }
                } label: {
                    settingsLabel("Audio Cues", icon: "speaker.wave.2.fill", color: .blue)
                }
                .onChange(of: viewModel.audioStyle) { _, _ in
                    viewModel.savePreferences()
                }
                
                HStack {
                    settingsLabel("Active Voice", icon: "waveform", color: .purple)
                    Spacer()
                    Text(AudioManager.shared.activeVoiceDescription)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.trailing)
                }
                
                Button(action: {
                    AudioManager.shared.speakPrompt("Inhale slowly through the left nostril.", force: true)
                }) {
                    HStack {
                        settingsLabel("Preview Voice", icon: "play.circle.fill", color: .teal)
                        Spacer()
                        Text("Tap to Test")
                            .font(.caption)
                            .fontWeight(.semibold)
                            .foregroundColor(.teal)
                    }
                }
                
                Toggle(isOn: $viewModel.hapticsEnabled) {
                    settingsLabel("Tactile Haptics", icon: "iphone.radiowaves.left.and.right", color: .orange)
                }
                .onChange(of: viewModel.hapticsEnabled) { _, _ in
                    viewModel.savePreferences()
                }
                
                Toggle(isOn: $viewModel.sanskritMode) {
                    settingsLabel("Sanskrit Terminology", icon: "textformat.abc", color: .amber)
                }
                .onChange(of: viewModel.sanskritMode) { _, _ in
                    viewModel.savePreferences()
                }
            } header: {
                Text("Guidance & Feedback")
            } footer: {
                Text("NadiShuddhi selects the highest-quality Enhanced or Premium female voice available on your device for consistent clarity.")
            }
            
            // MARK: - 3. Daily Reminders
            Section {
                Toggle(isOn: $viewModel.reminderEnabled) {
                    settingsLabel("Daily Reminder", icon: "bell.badge.fill", color: .red)
                }
                .onChange(of: viewModel.reminderEnabled) { _, enabled in
                    if enabled {
                        applyReminderPreset(reminderPreset)
                    } else {
                        viewModel.savePreferences()
                    }
                }
                
                if viewModel.reminderEnabled {
                    Picker("Schedule Preset", selection: $reminderPreset) {
                        ForEach(ReminderPreset.allCases) { preset in
                            Text(preset.rawValue).tag(preset)
                        }
                    }
                    .onChange(of: reminderPreset) { _, preset in
                        applyReminderPreset(preset)
                    }
                    
                    if reminderPreset == .custom {
                        DatePicker(
                            "Select Time",
                            selection: $viewModel.reminderTimeDate,
                            displayedComponents: .hourAndMinute
                        )
                        .onChange(of: viewModel.reminderTimeDate) { _, _ in
                            viewModel.savePreferences()
                        }
                    }
                }
            } header: {
                Text("Mindful Reminders")
            } footer: {
                Text("Daily notifications help maintain practice consistency and grow your streak.")
            }
            
            // MARK: - 4. About
            Section {
                HStack {
                    Text("Version")
                    Spacer()
                    Text("1.0.0 (Build 1)")
                        .foregroundColor(.secondary)
                }
                
                HStack {
                    Text("Lineage")
                    Spacer()
                    Text("Hatha Yoga Pradipika")
                        .foregroundColor(.secondary)
                        .italic()
                }
                
                VStack(alignment: .leading, spacing: 6) {
                    Text("About Practice")
                        .font(.system(.subheadline, design: .rounded))
                        .fontWeight(.semibold)
                    Text("Nadi Shodhana purifies the energetic channels (nadis), balances left and right nostril airflow, and calms the autonomic nervous system.")
                        .font(.system(.caption, design: .rounded))
                        .foregroundColor(.secondary)
                        .lineSpacing(3)
                }
                .padding(.vertical, 4)
            } header: {
                Text("About NadiShuddhi")
            }
        }
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            viewModel.loadPreferencesIntoState()
            inferPresetFromTimeString(viewModel.preferences.reminderTimeString)
        }
        .applyTheme(viewModel.preferences.themeString)
    }
    
    // MARK: - Helpers
    private func settingsLabel(_ title: String, icon: String, color: Color) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(.white)
                .frame(width: 28, height: 28)
                .background(color)
                .clipShape(RoundedRectangle(cornerRadius: 7, style: .continuous))
            
            Text(title)
                .font(.system(.body, design: .rounded))
        }
    }
    
    private func applyReminderPreset(_ preset: ReminderPreset) {
        let calendar = Calendar.current
        var components = calendar.dateComponents([.year, .month, .day], from: Date())
        
        switch preset {
        case .morning:
            components.hour = 8
            components.minute = 0
        case .afternoon:
            components.hour = 14
            components.minute = 0
        case .evening:
            components.hour = 19
            components.minute = 0
        case .custom:
            viewModel.savePreferences()
            return
        }
        
        if let targetDate = calendar.date(from: components) {
            viewModel.reminderTimeDate = targetDate
            viewModel.savePreferences()
        }
    }
    
    private func inferPresetFromTimeString(_ timeString: String) {
        switch timeString {
        case "08:00":
            reminderPreset = .morning
        case "14:00":
            reminderPreset = .afternoon
        case "19:00":
            reminderPreset = .evening
        default:
            reminderPreset = .custom
        }
    }
}

#Preview {
    NavigationStack {
        SettingsView()
    }
}
