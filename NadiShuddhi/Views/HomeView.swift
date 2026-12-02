import SwiftUI

/// Main dashboard where users configure their breathing practice, pick presets or custom ratios, and begin sessions.
public struct HomeView: View {
    @State private var viewModel = HomeViewModel()
    @State private var showPracticeSheet = false
    
    public init() {}
    
    private var activeRatio: BreathingRatio {
        viewModel.isCustom ? viewModel.customRatio : (viewModel.selectedPreset?.ratio ?? viewModel.customRatio)
    }
    
    public var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                NadiTheme.groupedBackground.ignoresSafeArea()
                
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 22) {
                        headerSection
                        lastPracticeSection
                        practiceSelectorSection
                        capacityTestCard
                        sessionSetupSection
                        roundsCardSection
                        
                        // Space for sticky bottom bar
                        Spacer(minLength: 108)
                    }
                    .padding(.top, 8)
                }
                
                stickyStartBar
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    NavigationLink(destination: StatisticsView()) {
                        Image(systemName: "chart.bar.fill")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(.teal)
                    }
                    .accessibilityLabel("View practice statistics")
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    NavigationLink(destination: SettingsView()) {
                        Image(systemName: "gearshape.fill")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundColor(.teal)
                    }
                    .accessibilityLabel("Open settings")
                }
            }
            .fullScreenCover(isPresented: $showPracticeSheet, onDismiss: {
                viewModel.refreshData()
            }) {
                PracticeView(
                    practiceType: viewModel.selectedPractice,
                    ratio: activeRatio,
                    rounds: viewModel.rounds
                )
            }
            .onAppear {
                viewModel.refreshData()
            }
        }
    }
    
    // MARK: - 1. Header
    private var headerSection: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 4) {
                Text(viewModel.sanskritGreeting)
                    .font(.system(.caption, design: .serif))
                    .foregroundColor(.amber)
                    .italic()
                    .tracking(1.1)
                
                Text("NadiShuddhi")
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundColor(.primary)
            }
            
            Spacer()
            
            if viewModel.lastSession != nil {
                NavigationLink(destination: StatisticsView()) {
                    HStack(spacing: 6) {
                        Image(systemName: "flame.fill")
                            .font(.caption)
                            .foregroundColor(.orange)
                        Text("History")
                            .font(.system(.caption, design: .rounded))
                            .fontWeight(.semibold)
                            .foregroundColor(.primary)
                    }
                    .padding(.vertical, 8)
                    .padding(.horizontal, 12)
                    .nadiCard(cornerRadius: 999)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 20)
    }
    
    // MARK: - 2. Last Practice Summary
    @ViewBuilder
    private var lastPracticeSection: some View {
        if let last = viewModel.lastSession {
            NavigationLink(destination: StatisticsView()) {
                HStack(spacing: 14) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(last.practiceType.accentColor.opacity(0.12))
                            .frame(width: 44, height: 44)
                        Image(systemName: last.practiceType.iconName)
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundColor(last.practiceType.accentColor)
                    }
                    
                    VStack(alignment: .leading, spacing: 3) {
                        Text("LAST SESSION")
                            .font(.system(size: 10, weight: .bold, design: .rounded))
                            .foregroundColor(.secondary)
                            .tracking(1.1)
                        
                        Text(last.practiceType.displayName(sanskritMode: viewModel.sanskritMode))
                            .font(.system(.subheadline, design: .rounded))
                            .fontWeight(.bold)
                            .foregroundColor(.primary)
                        
                        Text("\(last.rounds) rounds · \(max(1, last.totalDuration / 60)) min")
                            .font(.system(.caption, design: .rounded))
                            .foregroundColor(.secondary)
                    }
                    
                    Spacer()
                    
                    Image(systemName: "chevron.right")
                        .font(.system(.caption, weight: .semibold))
                        .foregroundColor(.secondary)
                }
                .padding(14)
                .nadiCard(cornerRadius: 20)
                .padding(.horizontal, 20)
            }
            .buttonStyle(.plain)
        }
    }
    
    // MARK: - 3. Practice Selector (2x2 Bento Grid)
    private var practiceSelectorSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            NadiSectionHeader(title: "Choose Practice")
                .padding(.horizontal, 20)
            
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
                ForEach(PracticeType.allCases) { type in
                    let isSelected = viewModel.selectedPractice == type
                    Button(action: {
                        HapticManager.shared.triggerPhaseChange()
                        withAnimation(.easeInOut(duration: 0.22)) {
                            viewModel.selectedPractice = type
                            viewModel.selectDefaultPreset()
                        }
                    }) {
                        VStack(alignment: .leading, spacing: 10) {
                            HStack {
                                Image(systemName: type.iconName)
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(isSelected ? .white : type.accentColor)
                                    .frame(width: 34, height: 34)
                                    .background(isSelected ? type.accentColor : type.accentColor.opacity(0.12))
                                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                                
                                Spacer()
                                
                                if isSelected {
                                    Image(systemName: "checkmark.circle.fill")
                                        .font(.subheadline)
                                        .foregroundColor(.teal)
                                }
                            }
                            
                            Spacer(minLength: 0)
                            
                            VStack(alignment: .leading, spacing: 3) {
                                Text(type.displayName(sanskritMode: viewModel.sanskritMode))
                                    .font(.system(.subheadline, design: .rounded))
                                    .fontWeight(.bold)
                                    .foregroundColor(.primary)
                                    .lineLimit(2)
                                    .multilineTextAlignment(.leading)
                                
                                Text(type.shortSubtitle)
                                    .font(.system(.caption2, design: .rounded))
                                    .foregroundColor(.secondary)
                                    .lineLimit(2)
                                    .multilineTextAlignment(.leading)
                            }
                        }
                        .padding(14)
                        .frame(maxWidth: .infinity, minHeight: 132, alignment: .leading)
                        .nadiCard(cornerRadius: 20, isSelected: isSelected, accent: .teal)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 20)
        }
    }
    
    // MARK: - 4. Breathing Capacity Entry
    private var capacityTestCard: some View {
        NavigationLink(destination: CapacityTestView()) {
            HStack(spacing: 14) {
                Image(systemName: "lungs.fill")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.teal)
                    .frame(width: 44, height: 44)
                    .background(Color.teal.opacity(0.12))
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                
                VStack(alignment: .leading, spacing: 3) {
                    Text("Breathing Capacity Test")
                        .font(.system(.subheadline, design: .rounded))
                        .fontWeight(.bold)
                        .foregroundColor(.primary)
                    
                    Text("Measure left, right & retention breath limits")
                        .font(.system(.caption, design: .rounded))
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(.caption, weight: .semibold))
                    .foregroundColor(.secondary)
            }
            .padding(14)
            .nadiCard(cornerRadius: 20)
            .padding(.horizontal, 20)
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - 5. Session Setup (Presets / Custom Ratio)
    private var sessionSetupSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            NadiSectionHeader(title: "Breathing Rhythm")
                .padding(.horizontal, 20)
            
            Picker("Mode", selection: Binding(
                get: { viewModel.isCustom },
                set: { newValue in
                    withAnimation(.easeInOut(duration: 0.25)) {
                        viewModel.setCustomModeEnabled(newValue)
                    }
                }
            )) {
                Text("Presets").tag(false)
                Text("Custom Ratio").tag(true)
            }
            .pickerStyle(.segmented)
            .padding(.horizontal, 20)
            
            if !viewModel.isCustom {
                presetsPanel
            } else {
                customRatioPanel
            }
        }
    }
    
    private var presetsPanel: some View {
        VStack(spacing: 12) {
            // Difficulty Pill Selector
            HStack(spacing: 8) {
                ForEach(BreathingPreset.DifficultyLevel.allCases, id: \.self) { level in
                    let active = viewModel.selectedDifficulty == level
                    Button(action: {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            viewModel.selectedDifficulty = level
                            viewModel.selectDefaultPreset()
                        }
                    }) {
                        Text(level.rawValue)
                            .font(.system(.caption, design: .rounded))
                            .fontWeight(.semibold)
                            .foregroundColor(active ? .white : .secondary)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 9)
                            .background(active ? Color.teal : NadiTheme.cardBackground)
                            .clipShape(Capsule())
                            .overlay(
                                Capsule().stroke(active ? Color.clear : NadiTheme.hairlineBorder, lineWidth: 1)
                            )
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 20)
            
            let presets = BreathingPreset.presets(for: viewModel.selectedDifficulty)
                .filter { $0.practiceType == viewModel.selectedPractice }
            
            if !presets.isEmpty {
                VStack(spacing: 10) {
                    ForEach(presets) { preset in
                        let isSelected = viewModel.selectedPreset == preset
                        Button(action: {
                            HapticManager.shared.triggerPhaseChange()
                            withAnimation(.easeInOut(duration: 0.2)) {
                                viewModel.selectPreset(preset)
                            }
                        }) {
                            HStack(spacing: 12) {
                                VStack(alignment: .leading, spacing: 5) {
                                    Text(preset.name)
                                        .font(.system(.body, design: .rounded))
                                        .fontWeight(.bold)
                                        .foregroundColor(.primary)
                                    
                                    HStack(spacing: 6) {
                                        Text(preset.ratio.displayString)
                                            .font(.system(.caption2, design: .rounded))
                                            .fontWeight(.bold)
                                            .monospacedDigit()
                                            .padding(.horizontal, 8)
                                            .padding(.vertical, 3)
                                            .background(NadiTheme.tertiarySurface)
                                            .clipShape(Capsule())
                                        
                                        Text("\(preset.defaultRounds) rounds")
                                            .font(.system(.caption, design: .rounded))
                                            .foregroundColor(.secondary)
                                    }
                                }
                                
                                Spacer()
                                
                                Text(preset.estimatedDurationDescription)
                                    .font(.system(.caption, design: .rounded))
                                    .fontWeight(.bold)
                                    .monospacedDigit()
                                    .foregroundColor(.teal)
                                    .padding(.vertical, 6)
                                    .padding(.horizontal, 10)
                                    .background(Color.teal.opacity(0.12))
                                    .clipShape(Capsule())
                            }
                            .padding(14)
                            .nadiCard(cornerRadius: 18, isSelected: isSelected, accent: .teal)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 20)
            } else {
                Text("No \(viewModel.selectedDifficulty.rawValue) presets for \(viewModel.selectedPractice.displayName(sanskritMode: viewModel.sanskritMode)). Switch to Custom Ratio above.")
                    .font(.system(.caption, design: .rounded))
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(16)
                    .frame(maxWidth: .infinity)
                    .nadiCard(cornerRadius: 18)
                    .padding(.horizontal, 20)
            }
        }
    }
    
    private var customRatioPanel: some View {
        VStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Text("Ratio Preview")
                        .font(.system(.caption, design: .rounded))
                        .fontWeight(.semibold)
                        .foregroundColor(.secondary)
                    
                    Spacer()
                    
                    Text(viewModel.customRatio.displayString)
                        .font(.system(.subheadline, design: .rounded))
                        .fontWeight(.bold)
                        .monospacedDigit()
                        .foregroundColor(.teal)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(Color.teal.opacity(0.12))
                        .clipShape(Capsule())
                }
                
                customSlider(
                    label: viewModel.sanskritMode ? "Puraka (Inhale)" : "Inhale",
                    value: $viewModel.customRatio.inhale,
                    range: 2...20
                )
                
                if viewModel.selectedPractice != .bhramari {
                    customSlider(
                        label: viewModel.sanskritMode ? "Antar Kumbhaka (Hold In)" : "Hold After Inhale",
                        value: $viewModel.customRatio.holdIn,
                        range: 0...40
                    )
                }
                
                customSlider(
                    label: viewModel.sanskritMode ? "Rechaka (Exhale)" : "Exhale",
                    value: $viewModel.customRatio.exhale,
                    range: 2...30
                )
                
                if viewModel.selectedPractice != .bhramari {
                    customSlider(
                        label: viewModel.sanskritMode ? "Bahya Kumbhaka (Hold Out)" : "Hold After Exhale",
                        value: $viewModel.customRatio.holdOut,
                        range: 0...30
                    )
                }
            }
            .padding(16)
            .nadiCard(cornerRadius: 20)
            
            validationBanner
        }
        .padding(.horizontal, 20)
        .onChange(of: viewModel.customRatio) { _, _ in
            viewModel.saveCustomRatio()
        }
    }
    
    @ViewBuilder
    private var validationBanner: some View {
        switch viewModel.customRatio.validationStatus {
        case .valid:
            EmptyView()
        case .warning(let message):
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundColor(.orange)
                Text(message)
                    .font(.system(.caption, design: .rounded))
                    .foregroundColor(.orange)
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.orange.opacity(0.1))
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        case .invalid(let message):
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: "xmark.octagon.fill")
                    .foregroundColor(.red)
                Text(message)
                    .font(.system(.caption, design: .rounded))
                    .foregroundColor(.red)
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.red.opacity(0.1))
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
    }
    
    // MARK: - 6. Rounds Stepper Card
    private var roundsCardSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            NadiSectionHeader(title: "Session Length")
                .padding(.horizontal, 20)
            
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text("Number of Rounds")
                        .font(.system(.subheadline, design: .rounded))
                        .fontWeight(.bold)
                    Text("Est. Duration: \(viewModel.estimatedDurationDescription)")
                        .font(.system(.caption, design: .rounded))
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                HStack(spacing: 12) {
                    Button(action: {
                        if viewModel.rounds > 2 {
                            viewModel.rounds -= 1
                            HapticManager.shared.triggerPhaseChange()
                        }
                    }) {
                        Image(systemName: "minus")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundColor(viewModel.rounds > 2 ? .primary : .secondary)
                            .frame(width: 32, height: 32)
                            .background(NadiTheme.tertiarySurface)
                            .clipShape(Circle())
                    }
                    .disabled(viewModel.rounds <= 2)
                    .accessibilityLabel("Decrease rounds")
                    
                    Text("\(viewModel.rounds)")
                        .font(.system(.headline, design: .rounded))
                        .fontWeight(.bold)
                        .monospacedDigit()
                        .frame(minWidth: 28)
                    
                    Button(action: {
                        if viewModel.rounds < 50 {
                            viewModel.rounds += 1
                            HapticManager.shared.triggerPhaseChange()
                        }
                    }) {
                        Image(systemName: "plus")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundColor(viewModel.rounds < 50 ? .primary : .secondary)
                            .frame(width: 32, height: 32)
                            .background(NadiTheme.tertiarySurface)
                            .clipShape(Circle())
                    }
                    .disabled(viewModel.rounds >= 50)
                    .accessibilityLabel("Increase rounds")
                }
            }
            .padding(16)
            .nadiCard(cornerRadius: 20)
            .padding(.horizontal, 20)
        }
    }
    
    // MARK: - 7. Sticky Frosted CTA
    private var stickyStartBar: some View {
        let isRatioValid = activeRatio.validationStatus.isValid
        
        return VStack(spacing: 0) {
            Divider().opacity(0.4)
            
            Button(action: {
                if isRatioValid {
                    HapticManager.shared.triggerPhaseChange()
                    showPracticeSheet = true
                } else {
                    HapticManager.shared.triggerWarning()
                }
            }) {
                HStack(spacing: 10) {
                    Image(systemName: "play.fill")
                        .font(.subheadline)
                    Text("Begin Session")
                        .font(.system(.headline, design: .rounded))
                        .fontWeight(.bold)
                    Text("· \(viewModel.estimatedDurationDescription)")
                        .font(.system(.subheadline, design: .rounded))
                        .fontWeight(.medium)
                        .opacity(0.9)
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(isRatioValid ? Color.teal : Color.gray.opacity(0.4))
                .clipShape(Capsule())
                .shadow(color: isRatioValid ? Color.teal.opacity(0.28) : .clear, radius: 12, y: 4)
            }
            .disabled(!isRatioValid)
            .padding(.horizontal, 20)
            .padding(.top, 12)
            .padding(.bottom, 10)
            .accessibilityLabel("Begin \(viewModel.selectedPractice.rawValue) session")
        }
        .background(.ultraThinMaterial)
    }
    
    // MARK: - Helpers
    private func customSlider(label: String, value: Binding<Int>, range: ClosedRange<Int>) -> some View {
        VStack(spacing: 4) {
            HStack {
                Text(label)
                    .font(.system(.subheadline, design: .rounded))
                    .fontWeight(.medium)
                Spacer()
                Text("\(value.wrappedValue)s")
                    .font(.system(.subheadline, design: .rounded))
                    .fontWeight(.bold)
                    .monospacedDigit()
                    .foregroundColor(.teal)
            }
            
            Slider(value: Binding(
                get: { Double(value.wrappedValue) },
                set: { value.wrappedValue = Int($0) }
            ), in: Double(range.lowerBound)...Double(range.upperBound), step: 1)
            .tint(.teal)
        }
    }
}

#Preview {
    HomeView()
}
