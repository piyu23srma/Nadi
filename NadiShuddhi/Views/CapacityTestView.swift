import SwiftUI
import SwiftData
import Charts

/// View that allows the user to test, manually log, and monitor their breathing capacity across six core metrics.
@MainActor
public struct CapacityTestView: View {
    @Environment(\.dismiss) private var dismiss
    
    // SwiftData Query to fetch capacity records, ordered by date descending
    @Query(sort: \BreathingCapacity.date, order: .reverse) private var capacities: [BreathingCapacity]
    
    // Repository layer
    private let repository = SessionRepository.shared
    
    // App preferences for Sanskrit Mode and Haptics
    private var preferences: UserPreferences {
        repository.fetchPreferences()
    }
    
    // Diagnostic State
    @State private var selectedMetric: CapacityMetric = .leftInhale
    @State private var isTesting = false
    @State private var testSecondsElapsed = 0
    @State private var timer: Timer?
    @State private var scale: CGFloat = 1.0
    
    // Manual Editor State
    @State private var isManualMode = false
    @State private var manualLeftInhale = 4
    @State private var manualLeftExhale = 4
    @State private var manualRightInhale = 4
    @State private var manualRightExhale = 4
    @State private var manualHoldIn = 4
    @State private var manualHoldOut = 4
    
    // Selected chart metric filter
    @State private var selectedChartMetric: CapacityMetric = .leftInhale
    
    // MARK: - Core Metric Definition
    enum CapacityMetric: String, CaseIterable, Identifiable {
        case leftInhale = "Left Inhale"
        case leftExhale = "Left Exhale"
        case rightInhale = "Right Inhale"
        case rightExhale = "Right Exhale"
        case innerHold = "Inner Hold"
        case externalHold = "External Hold"
        
        var id: String { self.rawValue }
        
        func displayName(sanskritMode: Bool) -> String {
            if sanskritMode {
                switch self {
                case .leftInhale: return "Ida Puraka"
                case .leftExhale: return "Ida Rechaka"
                case .rightInhale: return "Pingala Puraka"
                case .rightExhale: return "Pingala Rechaka"
                case .innerHold: return "Antar Kumbhaka"
                case .externalHold: return "Bahya Kumbhaka"
                }
            } else {
                switch self {
                case .leftInhale: return "Left Inhale"
                case .leftExhale: return "Left Exhale"
                case .rightInhale: return "Right Inhale"
                case .rightExhale: return "Right Exhale"
                case .innerHold: return "Inner Hold"
                case .externalHold: return "External Hold"
                }
            }
        }
        
        var iconName: String {
            switch self {
            case .leftInhale, .rightInhale: return "arrow.down.circle.fill"
            case .leftExhale, .rightExhale: return "arrow.up.circle.fill"
            case .innerHold: return "arrow.down.right.and.arrow.up.left.circle.fill"
            case .externalHold: return "arrow.up.left.and.arrow.down.right.circle.fill"
            }
        }
        
        var color: Color {
            switch self {
            case .leftInhale, .rightInhale: return .teal
            case .leftExhale, .rightExhale: return .orange
            case .innerHold: return .purple
            case .externalHold: return .blue
            }
        }
    }
    
    // MARK: - Body
    public var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 22) {
                // 1. Header & Mode Switch
                VStack(alignment: .leading, spacing: 8) {
                    Text("BREATHING CAPACITY")
                        .font(.system(size: 11, weight: .bold, design: .rounded))
                        .foregroundColor(.teal)
                        .tracking(1.4)
                    
                    Text("Measure Lung Capacity")
                        .font(.system(.title2, design: .rounded))
                        .fontWeight(.bold)
                    
                    Text("Track comfortable maximum breath limits across each nostril and retention phase.")
                        .font(.system(.subheadline, design: .rounded))
                        .foregroundColor(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 20)
                .padding(.top, 12)
                
                if !isTesting {
                    Picker("Input Mode", selection: Binding(
                        get: { isManualMode },
                        set: { newValue in
                            withAnimation(.easeInOut(duration: 0.25)) {
                                isManualMode = newValue
                                syncManualValuesWithLatest()
                            }
                        }
                    )) {
                        Text("Stopwatch").tag(false)
                        Text("Manual Log").tag(true)
                    }
                    .pickerStyle(.segmented)
                    .padding(.horizontal, 20)
                }
                
                // 2. Interactive Stopwatch Diagnostic Panel or Grid
                if isTesting {
                    liveTestPanel()
                } else {
                    metricsGridView()
                }
                
                // 3. Selection Details / Manual Edit Card
                if !isTesting {
                    if isManualMode {
                        manualEditorCard()
                    } else {
                        startTestPromptCard()
                    }
                }
                
                // 4. Progress Line Charts
                if !isTesting && !capacities.isEmpty {
                    progressChartCard()
                }
            }
            .padding(.bottom, 32)
        }
        .navigationTitle("Breathing Capacity")
        .navigationBarTitleDisplayMode(.inline)
        .background(NadiTheme.groupedBackground)
        .onAppear {
            seedMockDataIfEmpty()
            syncManualValuesWithLatest()
        }
        .onDisappear {
            timer?.invalidate()
            timer = nil
        }
    }
    
    // MARK: - UI Subviews
    
    /// Grid showing current capacities and allowing selection of active test target
    private func metricsGridView() -> some View {
        VStack(alignment: .leading, spacing: 12) {
            NadiSectionHeader(title: "Select Metric")
                .padding(.horizontal, 20)
            
            let latest = capacities.first ?? BreathingCapacity()
            
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
                ForEach(CapacityMetric.allCases) { metric in
                    let isSelected = selectedMetric == metric
                    Button(action: {
                        HapticManager.shared.triggerPhaseChange()
                        withAnimation(.easeInOut(duration: 0.2)) {
                            selectedMetric = metric
                            selectedChartMetric = metric
                        }
                    }) {
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                Image(systemName: metric.iconName)
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundColor(metric.color)
                                    .frame(width: 30, height: 30)
                                    .background(metric.color.opacity(0.12))
                                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                                
                                Spacer()
                                
                                Text("\(value(for: metric, in: latest))s")
                                    .font(.system(.title3, design: .rounded))
                                    .fontWeight(.bold)
                                    .monospacedDigit()
                                    .foregroundColor(.primary)
                            }
                            
                            Text(metric.displayName(sanskritMode: preferences.sanskritMode))
                                .font(.system(.caption, design: .rounded))
                                .fontWeight(.semibold)
                                .foregroundColor(.secondary)
                                .lineLimit(1)
                        }
                        .padding(14)
                        .nadiCard(cornerRadius: 18, isSelected: isSelected, accent: metric.color)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 20)
        }
    }
    
    /// Panel that renders during an active live breathing diagnostic test
    private func liveTestPanel() -> some View {
        VStack(spacing: 24) {
            Text(selectedMetric.displayName(sanskritMode: preferences.sanskritMode).uppercased())
                .font(.system(.caption, design: .rounded))
                .fontWeight(.bold)
                .foregroundColor(selectedMetric.color)
                .tracking(1.6)
            
            // Central Stopwatch Circle and Pulsing Ring
            ZStack {
                Circle()
                    .fill(selectedMetric.color.opacity(0.08))
                    .frame(width: 220, height: 220)
                    .scaleEffect(scale)
                
                Circle()
                    .stroke(selectedMetric.color.opacity(0.25), lineWidth: 4)
                    .frame(width: 220, height: 220)
                
                VStack(spacing: 4) {
                    Text("\(testSecondsElapsed)")
                        .font(.system(size: 64, weight: .bold, design: .rounded))
                        .monospacedDigit()
                        .foregroundColor(.primary)
                    Text("seconds")
                        .font(.system(.caption, design: .rounded))
                        .foregroundColor(.secondary)
                        .fontWeight(.bold)
                        .tracking(1.0)
                }
            }
            .frame(width: 250, height: 250)
            
            // Action Prompt Text
            Text(actionInstructionForActiveMetric())
                .font(.system(.subheadline, design: .rounded))
                .fontWeight(.medium)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)
            
            // STOP AND RECORD BUTTON
            Button(action: {
                stopAndRecordTest()
            }) {
                HStack(spacing: 10) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.headline)
                    Text("Stop & Record")
                        .font(.system(.headline, design: .rounded))
                        .fontWeight(.bold)
                }
                .foregroundColor(.white)
                .padding(.vertical, 16)
                .padding(.horizontal, 36)
                .background(selectedMetric.color)
                .clipShape(Capsule())
                .shadow(color: selectedMetric.color.opacity(0.28), radius: 14, y: 6)
            }
        }
        .padding(.vertical, 28)
        .frame(maxWidth: .infinity)
        .nadiCard(cornerRadius: 24)
        .padding(.horizontal, 20)
    }
    
    /// Prompt layout shown when stopwatch is selected but not running
    private func startTestPromptCard() -> some View {
        VStack(spacing: 18) {
            VStack(alignment: .leading, spacing: 6) {
                Text(selectedMetric.displayName(sanskritMode: preferences.sanskritMode))
                    .font(.system(.headline, design: .rounded))
                    .fontWeight(.bold)
                
                Text(instructionDescriptionForMetric())
                    .font(.system(.subheadline, design: .rounded))
                    .foregroundColor(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            
            Button(action: {
                startLiveTest()
            }) {
                HStack(spacing: 8) {
                    Image(systemName: "play.fill")
                        .font(.subheadline)
                    Text("Start Diagnostic Test")
                        .font(.system(.subheadline, design: .rounded))
                        .fontWeight(.bold)
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 15)
                .background(selectedMetric.color)
                .clipShape(Capsule())
                .shadow(color: selectedMetric.color.opacity(0.22), radius: 10, y: 4)
            }
        }
        .padding(18)
        .nadiCard(cornerRadius: 22)
        .padding(.horizontal, 20)
    }
    
    /// Card showing sliders to manually input breathing capacities
    private func manualEditorCard() -> some View {
        VStack(spacing: 18) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Manual Capacity Entry")
                    .font(.system(.headline, design: .rounded))
                    .fontWeight(.bold)
                Text("Directly update your maximum comfortable breath limits.")
                    .font(.system(.caption, design: .rounded))
                    .foregroundColor(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            
            VStack(spacing: 14) {
                let sans = preferences.sanskritMode
                capacitySlider(label: sans ? "Ida Puraka (Left Inhale)" : "Left Inhale", value: $manualLeftInhale, range: 2...30)
                capacitySlider(label: sans ? "Ida Rechaka (Left Exhale)" : "Left Exhale", value: $manualLeftExhale, range: 2...30)
                capacitySlider(label: sans ? "Pingala Puraka (Right Inhale)" : "Right Inhale", value: $manualRightInhale, range: 2...30)
                capacitySlider(label: sans ? "Pingala Rechaka (Right Exhale)" : "Right Exhale", value: $manualRightExhale, range: 2...30)
                capacitySlider(label: sans ? "Antar Kumbhaka (Inner Hold)" : "Inner Hold", value: $manualHoldIn, range: 0...60)
                capacitySlider(label: sans ? "Bahya Kumbhaka (External Hold)" : "External Hold", value: $manualHoldOut, range: 0...60)
            }
            .padding(14)
            .background(NadiTheme.tertiarySurface)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            
            Button(action: {
                saveManualCapacities()
            }) {
                Text("Save Capacity Record")
                    .font(.system(.subheadline, design: .rounded))
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 15)
                    .background(Color.teal)
                    .clipShape(Capsule())
                    .shadow(color: Color.teal.opacity(0.22), radius: 10, y: 4)
            }
        }
        .padding(18)
        .nadiCard(cornerRadius: 22)
        .padding(.horizontal, 20)
    }
    
    /// Card displaying a line chart of historical progress
    private func progressChartCard() -> some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text("CAPACITY PROGRESSION")
                        .font(.system(size: 11, weight: .bold, design: .rounded))
                        .foregroundColor(.secondary)
                        .tracking(1.1)
                    
                    Text("History & Trends")
                        .font(.system(.headline, design: .rounded))
                        .fontWeight(.bold)
                }
                
                Spacer()
                
                Picker("Chart Metric", selection: $selectedChartMetric.animation(.easeInOut(duration: 0.2))) {
                    ForEach(CapacityMetric.allCases) { metric in
                        Text(metric.displayName(sanskritMode: false)).tag(metric)
                    }
                }
                .pickerStyle(.menu)
                .tint(.teal)
                .padding(.vertical, 4)
                .padding(.horizontal, 10)
                .background(NadiTheme.tertiarySurface)
                .clipShape(Capsule())
            }
            
            let chartData = fetchChartDataPoints(for: selectedChartMetric)
            
            if chartData.isEmpty {
                Text("Insufficient history. Save a few scores to generate a progression chart.")
                    .font(.system(.caption, design: .rounded))
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding()
            } else {
                Chart {
                    ForEach(chartData) { point in
                        LineMark(
                            x: .value("Date", point.date, unit: .day),
                            y: .value("Seconds", point.value)
                        )
                        .foregroundStyle(selectedChartMetric.color.gradient)
                        .interpolationMethod(.catmullRom)
                        .symbol(Circle().strokeBorder(lineWidth: 2))
                        
                        AreaMark(
                            x: .value("Date", point.date, unit: .day),
                            y: .value("Seconds", point.value)
                        )
                        .foregroundStyle(selectedChartMetric.color.opacity(0.08).gradient)
                        .interpolationMethod(.catmullRom)
                    }
                }
                .chartXAxis {
                    AxisMarks(values: .stride(by: .day, count: 5)) { _ in
                        AxisGridLine()
                        AxisTick()
                        AxisValueLabel(format: .dateTime.month(.abbreviated).day())
                    }
                }
                .chartYAxis {
                    AxisMarks { value in
                        AxisGridLine()
                        AxisValueLabel {
                            if let intValue = value.as(Int.self) {
                                Text("\(intValue)s")
                            }
                        }
                    }
                }
                .frame(height: 180)
                .padding(.top, 4)
            }
        }
        .padding(18)
        .nadiCard(cornerRadius: 22)
        .padding(.horizontal, 20)
    }
    
    /// Custom slider subview helper
    private func capacitySlider(label: String, value: Binding<Int>, range: ClosedRange<Int>) -> some View {
        VStack(spacing: 4) {
            HStack {
                Text(label)
                    .font(.system(.caption, design: .rounded))
                    .fontWeight(.medium)
                Spacer()
                Text("\(value.wrappedValue)s")
                    .font(.system(.subheadline, design: .rounded))
                    .fontWeight(.bold)
                    .foregroundColor(.teal)
            }
            
            Slider(value: Binding(
                get: { Double(value.wrappedValue) },
                set: { value.wrappedValue = Int($0) }
            ), in: Double(range.lowerBound)...Double(range.upperBound), step: 1)
            .tint(.teal)
        }
    }
    
    // MARK: - Core Logic & Actions
    
    private func value(for metric: CapacityMetric, in record: BreathingCapacity) -> Int {
        switch metric {
        case .leftInhale: return record.leftInhale
        case .leftExhale: return record.leftExhale
        case .rightInhale: return record.rightInhale
        case .rightExhale: return record.rightExhale
        case .innerHold: return record.holdIn
        case .externalHold: return record.holdOut
        }
    }
    
    private func syncManualValuesWithLatest() {
        let latest = capacities.first ?? BreathingCapacity()
        manualLeftInhale = latest.leftInhale
        manualLeftExhale = latest.leftExhale
        manualRightInhale = latest.rightInhale
        manualRightExhale = latest.rightExhale
        manualHoldIn = latest.holdIn
        manualHoldOut = latest.holdOut
    }
    
    private func startLiveTest() {
        testSecondsElapsed = 0
        isTesting = true
        scale = 1.0
        
        if preferences.hapticsEnabled {
            HapticManager.shared.triggerNostrilSwitch()
        }
        
        // Timer ticking up once per second
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            Task { @MainActor in
                guard isTesting else { return }
                testSecondsElapsed += 1
                
                // Animate scale organically
                withAnimation(.easeInOut(duration: 0.95)) {
                    if selectedMetric == .leftInhale || selectedMetric == .rightInhale {
                        // Inhale: expand circle gradually up to 1.35
                        scale = min(1.35, 1.0 + (CGFloat(testSecondsElapsed) * 0.02))
                    } else if selectedMetric == .leftExhale || selectedMetric == .rightExhale {
                        // Exhale: contract circle gradually down to 0.65
                        scale = max(0.65, 1.0 - (CGFloat(testSecondsElapsed) * 0.02))
                    } else {
                        // Holds: pulse gently in place
                        scale = testSecondsElapsed % 2 == 0 ? 1.05 : 0.95
                    }
                }
                
                // Trigger clicking haptic for time ticks
                if preferences.hapticsEnabled && testSecondsElapsed % 2 == 0 {
                    let generator = UIImpactFeedbackGenerator(style: .light)
                    generator.impactOccurred()
                }
                
                // Play voice guide prompt for benchmark numbers (e.g. 5, 10, 15s)
                if (preferences.audioStyle == .voice || preferences.audioStyle == .both) && testSecondsElapsed % 5 == 0 {
                    AudioManager.shared.speakPrompt("\(testSecondsElapsed)")
                }
            }
        }
    }
    
    private func stopAndRecordTest() {
        timer?.invalidate()
        timer = nil
        isTesting = false
        scale = 1.0
        
        let finalSeconds = testSecondsElapsed
        guard finalSeconds > 0 else { return }
        
        // Save score
        saveNewCapacityValue(finalSeconds)
        
        // Trigger completion feedback
        if preferences.hapticsEnabled {
            HapticManager.shared.triggerSessionCompletion()
        }
        AudioManager.shared.playBell(.chime)
        
        // Highlight in local manual edit sliders too
        syncManualValuesWithLatest()
    }
    
    private func saveNewCapacityValue(_ value: Int) {
        let latest = capacities.first ?? BreathingCapacity()
        
        let newLog = BreathingCapacity(
            id: UUID(),
            date: Date(),
            leftInhale: selectedMetric == .leftInhale ? value : latest.leftInhale,
            leftExhale: selectedMetric == .leftExhale ? value : latest.leftExhale,
            rightInhale: selectedMetric == .rightInhale ? value : latest.rightInhale,
            rightExhale: selectedMetric == .rightExhale ? value : latest.rightExhale,
            holdIn: selectedMetric == .innerHold ? value : latest.holdIn,
            holdOut: selectedMetric == .externalHold ? value : latest.holdOut
        )
        
        repository.insertCapacity(newLog)
    }
    
    private func saveManualCapacities() {
        let newLog = BreathingCapacity(
            id: UUID(),
            date: Date(),
            leftInhale: manualLeftInhale,
            leftExhale: manualLeftExhale,
            rightInhale: manualRightInhale,
            rightExhale: manualRightExhale,
            holdIn: manualHoldIn,
            holdOut: manualHoldOut
        )
        
        repository.insertCapacity(newLog)
        
        if preferences.hapticsEnabled {
            HapticManager.shared.triggerSessionCompletion()
        }
        AudioManager.shared.playBell(.softBell)
    }
    
    // MARK: - Instruction & Text Generation
    
    private func instructionDescriptionForMetric() -> String {
        switch selectedMetric {
        case .leftInhale:
            return "Block your right nostril Pingala. Inhale slowly and deeply through your left nostril Ida. Stop the timer and record when your lungs are comfortably full."
        case .leftExhale:
            return "Fill your lungs completely. Block your right nostril. Exhale slowly and continuously through your left nostril. Stop the timer when your lungs are empty."
        case .rightInhale:
            return "Block your left nostril Ida. Inhale slowly and deeply through your right nostril Pingala. Stop the timer when your lungs are comfortably full."
        case .rightExhale:
            return "Fill your lungs completely. Block your left nostril. Exhale slowly and continuously through your right nostril. Stop the timer when your lungs are empty."
        case .innerHold:
            return "Inhale deeply through both nostrils. Close both nostrils and hold the air inside (Antar Kumbhaka). Stop the timer immediately when you feel the first urge to breathe."
        case .externalHold:
            return "Exhale completely through both nostrils. Close both nostrils and remain in the void (Bahya Kumbhaka). Stop the timer immediately when you feel the first urge to breathe."
        }
    }
    
    private func actionInstructionForActiveMetric() -> String {
        switch selectedMetric {
        case .leftInhale:
            return "Inhaling through LEFT nostril Ida... keep drawing in breath smoothly."
        case .leftExhale:
            return "Exhaling through LEFT nostril Ida... empty lungs slowly."
        case .rightInhale:
            return "Inhaling through RIGHT nostril Pingala... keep drawing in breath smoothly."
        case .rightExhale:
            return "Exhaling through RIGHT nostril Pingala... empty lungs slowly."
        case .innerHold:
            return "Retaining breath inside (Antar Kumbhaka)... stay calm and focused in stillness."
        case .externalHold:
            return "Holding breath outside (Bahya Kumbhaka)... remain comfortably in the void."
        }
    }
    
    // MARK: - Seeder & Chart Helpers
    
    /// Struct representing data points for Swift Charts
    struct ChartDataPoint: Identifiable {
        let id = UUID()
        let date: Date
        let value: Int
    }
    
    private func fetchChartDataPoints(for metric: CapacityMetric) -> [ChartDataPoint] {
        // Return max 8 sorted chronologically for the line chart
        let sorted = capacities.sorted(by: { $0.date < $1.date })
        let slice = sorted.suffix(8)
        return slice.map { record in
            ChartDataPoint(date: record.date, value: value(for: metric, in: record))
        }
    }
    
    private func seedMockDataIfEmpty() {
        guard capacities.isEmpty else { return }
        let calendar = Calendar.current
        let now = Date()
        
        let mockLogs = [
            BreathingCapacity(id: UUID(), date: calendar.date(byAdding: .day, value: -25, to: now)!, leftInhale: 4, leftExhale: 4, rightInhale: 4, rightExhale: 4, holdIn: 4, holdOut: 4),
            BreathingCapacity(id: UUID(), date: calendar.date(byAdding: .day, value: -20, to: now)!, leftInhale: 4, leftExhale: 5, rightInhale: 4, rightExhale: 5, holdIn: 6, holdOut: 4),
            BreathingCapacity(id: UUID(), date: calendar.date(byAdding: .day, value: -15, to: now)!, leftInhale: 5, leftExhale: 6, rightInhale: 5, rightExhale: 6, holdIn: 8, holdOut: 5),
            BreathingCapacity(id: UUID(), date: calendar.date(byAdding: .day, value: -10, to: now)!, leftInhale: 6, leftExhale: 8, rightInhale: 5, rightExhale: 8, holdIn: 10, holdOut: 6),
            BreathingCapacity(id: UUID(), date: calendar.date(byAdding: .day, value: -5, to: now)!, leftInhale: 7, leftExhale: 9, rightInhale: 6, rightExhale: 9, holdIn: 12, holdOut: 8),
            BreathingCapacity(id: UUID(), date: calendar.date(byAdding: .day, value: -1, to: now)!, leftInhale: 8, leftExhale: 10, rightInhale: 8, rightExhale: 10, holdIn: 16, holdOut: 10)
        ]
        
        for log in mockLogs {
            repository.insertCapacity(log)
        }
    }
}

#Preview {
    NavigationStack {
        CapacityTestView()
    }
}
