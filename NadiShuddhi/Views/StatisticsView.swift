import SwiftUI
import Charts

/// Screen displaying practice history, streaks, and breathing trends using Swift Charts.
public struct StatisticsView: View {
    @State private var viewModel = StatisticsViewModel()
    @State private var selectedPeriod: ChartPeriod = .daily
    @State private var showDeleteConfirmation = false
    
    public init() {}
    
    public enum ChartPeriod: String, CaseIterable, Identifiable {
        case daily = "Daily"
        case weekly = "Weekly"
        case monthly = "Monthly"
        
        public var id: String { self.rawValue }
    }
    
    public var body: some View {
        ZStack {
            NadiTheme.groupedBackground.ignoresSafeArea()
            
            ScrollView(showsIndicators: false) {
                VStack(spacing: 22) {
                    if viewModel.sessions.isEmpty {
                        emptyStateView
                    } else {
                        aggregatesGrid
                        chartSection
                        historySection
                    }
                    
                    Spacer(minLength: 32)
                }
                .padding(.top, 12)
            }
        }
        .navigationTitle("Statistics")
        .navigationBarTitleDisplayMode(.inline)
        .confirmationDialog(
            "Clear all practice history? This permanently deletes all saved sessions.",
            isPresented: $showDeleteConfirmation,
            titleVisibility: .visible
        ) {
            Button("Clear All History", role: .destructive) {
                HapticManager.shared.triggerWarning()
                viewModel.clearAllHistory()
            }
            Button("Cancel", role: .cancel) {}
        }
        .onAppear {
            viewModel.refreshStats()
        }
    }
    
    // MARK: - Empty State
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Spacer(minLength: 32)
            
            ZStack {
                Circle()
                    .fill(Color.teal.opacity(0.1))
                    .frame(width: 120, height: 120)
                LotusLogo(size: 80, color: .teal)
            }
            
            VStack(spacing: 8) {
                Text("No Sessions Yet")
                    .font(.system(.title3, design: .rounded))
                    .fontWeight(.bold)
                
                Text("Complete your first breathing session to track practice minutes and daily streaks.")
                    .font(.system(.subheadline, design: .rounded))
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 36)
            }
            
            Button(action: {
                HapticManager.shared.triggerPhaseChange()
                withAnimation {
                    viewModel.seedMockDataIfEmpty()
                }
            }) {
                Text("Load Sample History")
                    .font(.system(.subheadline, design: .rounded))
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                    .padding(.vertical, 12)
                    .padding(.horizontal, 24)
                    .background(Color.teal)
                    .clipShape(Capsule())
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 32)
    }
    
    // MARK: - Aggregates Bento Grid
    private var aggregatesGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
            StatCard(
                title: "Sessions",
                value: "\(viewModel.totalSessions)",
                unit: "total",
                iconName: "lungs.fill",
                accentColor: .teal
            )
            
            StatCard(
                title: "Time Practiced",
                value: String(format: "%.1f", viewModel.totalMinutes),
                unit: "mins",
                iconName: "clock.fill",
                accentColor: .indigo
            )
            
            StatCard(
                title: "Current Streak",
                value: "\(viewModel.currentStreak)",
                unit: "days",
                iconName: "flame.fill",
                accentColor: .orange
            )
            
            StatCard(
                title: "Best Streak",
                value: "\(viewModel.longestStreak)",
                unit: "days",
                iconName: "crown.fill",
                accentColor: .purple
            )
        }
        .padding(.horizontal, 20)
    }
    
    // MARK: - Swift Charts Card
    private var chartSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("PRACTICE MINUTES")
                        .font(.system(size: 11, weight: .semibold, design: .rounded))
                        .foregroundColor(.secondary)
                        .tracking(1.1)
                    
                    Text("Consistency Overview")
                        .font(.system(.headline, design: .rounded))
                        .fontWeight(.bold)
                }
                
                Spacer()
                
                Picker("Period", selection: $selectedPeriod.animation()) {
                    ForEach(ChartPeriod.allCases) { period in
                        Text(period.rawValue).tag(period)
                    }
                }
                .pickerStyle(.segmented)
                .frame(width: 190)
            }
            
            let chartData = dataForSelectedPeriod()
            
            Chart {
                ForEach(chartData) { point in
                    BarMark(
                        x: .value("Period", point.label),
                        y: .value("Minutes", point.minutes)
                    )
                    .foregroundStyle(Color.teal.gradient)
                    .cornerRadius(6)
                }
            }
            .frame(height: 190)
            .chartYAxis {
                AxisMarks(position: .leading)
            }
            .chartXAxis {
                AxisMarks(values: .automatic) { _ in
                    AxisValueLabel()
                }
            }
        }
        .padding(16)
        .nadiCard(cornerRadius: 22)
        .padding(.horizontal, 20)
    }
    
    // MARK: - History List
    private var historySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            NadiSectionHeader(
                title: "Recent History",
                trailingText: "Clear All",
                action: { showDeleteConfirmation = true }
            )
            .padding(.horizontal, 20)
            
            LazyVStack(spacing: 10) {
                ForEach(viewModel.sessions) { session in
                    SessionRow(session: session, sanskritMode: viewModel.sanskritMode)
                }
            }
            .padding(.horizontal, 20)
        }
    }
    
    private func dataForSelectedPeriod() -> [ChartDataPoint] {
        switch selectedPeriod {
        case .daily: return viewModel.dailyPractice
        case .weekly: return viewModel.weeklyPractice
        case .monthly: return viewModel.monthlyPractice
        }
    }
}

#Preview {
    NavigationStack {
        StatisticsView()
    }
}
