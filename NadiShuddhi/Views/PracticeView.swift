import SwiftUI

/// Full-screen, distraction-free dark sanctuary practice player.
public struct PracticeView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel: PracticeViewModel
    
    public init(practiceType: PracticeType, ratio: BreathingRatio, rounds: Int) {
        _viewModel = State(initialValue: PracticeViewModel(
            practiceType: practiceType,
            ratio: ratio,
            rounds: rounds
        ))
    }
    
    public var body: some View {
        ZStack {
            LinearGradient(
                colors: [NadiTheme.sanctuaryDarkTop, NadiTheme.sanctuaryDarkBottom],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            VStack(spacing: 20) {
                topBar
                
                Spacer(minLength: 8)
                
                // Central Breathing Visual & Countdown
                ZStack {
                    BreathingRing(
                        phase: viewModel.currentPhase,
                        secondsElapsed: viewModel.phaseSecondsElapsed,
                        stepDuration: viewModel.currentStepDuration,
                        isPaused: viewModel.isPaused,
                        animationStyle: viewModel.animationStyle,
                        practiceType: viewModel.practiceType,
                        activeNostril: viewModel.currentNostril
                    )
                    
                    VStack(spacing: 4) {
                        Text("\(viewModel.phaseSecondsRemaining)")
                            .font(.system(size: 62, weight: .light, design: .rounded))
                            .monospacedDigit()
                            .foregroundColor(.white)
                            .shadow(color: .black.opacity(0.22), radius: 6, x: 0, y: 3)
                            .accessibilityLabel("Remaining seconds: \(viewModel.phaseSecondsRemaining)")
                        
                        Text(viewModel.currentPhase.displayName(sanskritMode: viewModel.sanskritMode).uppercased())
                            .font(.system(size: 11, weight: .bold, design: .rounded))
                            .foregroundColor(.white.opacity(0.65))
                            .tracking(1.6)
                    }
                }
                .frame(width: 310, height: 310)
                
                instructionBlock
                
                Spacer(minLength: 8)
                
                metricsStrip
                controlsBar
            }
            .padding(.bottom, 16)
            
            if viewModel.isCompleted {
                completionOverlay
                    .transition(.opacity)
            }
        }
        .onAppear {
            UIApplication.shared.isIdleTimerDisabled = true
            viewModel.startPractice()
        }
        .onDisappear {
            UIApplication.shared.isIdleTimerDisabled = false
            viewModel.stopPractice()
        }
    }
    
    // MARK: - Top Bar
    private var topBar: some View {
        HStack {
            Button(action: {
                HapticManager.shared.triggerPhaseChange()
                viewModel.stopPractice()
                dismiss()
            }) {
                HStack(spacing: 6) {
                    Image(systemName: "xmark")
                        .font(.system(size: 12, weight: .bold))
                    Text("End")
                        .font(.system(.subheadline, design: .rounded))
                        .fontWeight(.semibold)
                }
                .foregroundColor(.white.opacity(0.85))
                .padding(.vertical, 8)
                .padding(.horizontal, 14)
                .background(Color.white.opacity(0.1))
                .clipShape(Capsule())
            }
            .accessibilityLabel("End session")
            
            Spacer()
            
            VStack(spacing: 2) {
                Text(viewModel.practiceType.displayName(sanskritMode: viewModel.sanskritMode))
                    .font(.system(.subheadline, design: .rounded))
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                
                Text(viewModel.ratio.displayString)
                    .font(.system(.caption2, design: .rounded))
                    .fontWeight(.semibold)
                    .monospacedDigit()
                    .foregroundColor(.teal)
            }
            
            Spacer()
            
            Text("\(viewModel.currentRound)/\(viewModel.totalRounds)")
                .font(.system(.caption, design: .rounded))
                .fontWeight(.bold)
                .monospacedDigit()
                .foregroundColor(.white.opacity(0.85))
                .padding(.vertical, 8)
                .padding(.horizontal, 12)
                .background(Color.white.opacity(0.08))
                .clipShape(Capsule())
        }
        .padding(.horizontal, 20)
        .padding(.top, 10)
    }
    
    // MARK: - Active Instruction
    private var instructionBlock: some View {
        VStack(spacing: 12) {
            Text(viewModel.visualInstructionText)
                .font(.system(size: 22, weight: .semibold, design: .rounded))
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)
            
            HStack(spacing: 14) {
                Image(systemName: "arrow.left")
                    .font(.subheadline.weight(.bold))
                    .foregroundColor(.teal)
                    .opacity(viewModel.currentNostril == .left || viewModel.currentNostril == .both ? 1.0 : 0.2)
                
                Text(viewModel.currentNostril.displayName(sanskritMode: viewModel.sanskritMode).uppercased())
                    .font(.system(size: 11, weight: .bold, design: .rounded))
                    .foregroundColor(.white.opacity(0.6))
                    .tracking(1.6)
                
                Image(systemName: "arrow.right")
                    .font(.subheadline.weight(.bold))
                    .foregroundColor(.teal)
                    .opacity(viewModel.currentNostril == .right || viewModel.currentNostril == .both ? 1.0 : 0.2)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(Color.white.opacity(0.06))
            .clipShape(Capsule())
        }
    }
    
    // MARK: - Metrics Strip
    private var metricsStrip: some View {
        HStack(spacing: 0) {
            metricItem(title: "ROUND", value: "\(viewModel.currentRound) of \(viewModel.totalRounds)")
            
            Divider()
                .frame(height: 28)
                .background(Color.white.opacity(0.15))
            
            metricItem(title: "ELAPSED", value: formatElapsedTime(viewModel.totalSecondsElapsed))
            
            Divider()
                .frame(height: 28)
                .background(Color.white.opacity(0.15))
            
            metricItem(title: "RATIO", value: viewModel.ratio.displayString)
        }
        .padding(.vertical, 14)
        .padding(.horizontal, 12)
        .background(Color.white.opacity(0.06))
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(Color.white.opacity(0.08), lineWidth: 1)
        )
        .padding(.horizontal, 24)
    }
    
    private func metricItem(title: String, value: String) -> some View {
        VStack(spacing: 4) {
            Text(title)
                .font(.system(size: 10, weight: .bold, design: .rounded))
                .foregroundColor(.white.opacity(0.45))
                .tracking(1.4)
            Text(value)
                .font(.system(.subheadline, design: .rounded))
                .fontWeight(.bold)
                .monospacedDigit()
                .foregroundColor(.white)
        }
        .frame(maxWidth: .infinity)
    }
    
    // MARK: - Controls Bar
    private var controlsBar: some View {
        HStack(spacing: 34) {
            Button(action: {
                HapticManager.shared.triggerPhaseChange()
                viewModel.stopPractice()
                dismiss()
            }) {
                Image(systemName: "stop.fill")
                    .font(.title3)
                    .foregroundColor(.white)
                    .frame(width: 56, height: 56)
                    .background(Color.white.opacity(0.1))
                    .clipShape(Circle())
            }
            .accessibilityLabel("Stop session")
            
            Button(action: {
                HapticManager.shared.triggerPhaseChange()
                if viewModel.isPaused {
                    viewModel.startPractice()
                } else {
                    viewModel.pausePractice()
                }
            }) {
                Image(systemName: viewModel.isPaused ? "play.fill" : "pause.fill")
                    .font(.title)
                    .foregroundColor(.black)
                    .frame(width: 76, height: 76)
                    .background(Color.teal)
                    .clipShape(Circle())
                    .shadow(color: Color.teal.opacity(0.35), radius: 16)
            }
            .accessibilityLabel(viewModel.isPaused ? "Resume session" : "Pause session")
            
            Button(action: {
                HapticManager.shared.triggerPhaseChange()
                withAnimation {
                    viewModel.skipPhase()
                }
            }) {
                Image(systemName: "forward.fill")
                    .font(.title3)
                    .foregroundColor(.white)
                    .frame(width: 56, height: 56)
                    .background(Color.white.opacity(0.1))
                    .clipShape(Circle())
            }
            .disabled(viewModel.isPaused)
            .opacity(viewModel.isPaused ? 0.35 : 1.0)
            .accessibilityLabel("Skip phase")
        }
        .padding(.bottom, 10)
    }
    
    // MARK: - Completion Overlay
    private var completionOverlay: some View {
        ZStack {
            LinearGradient(
                colors: [NadiTheme.sanctuaryDarkTop, NadiTheme.sanctuaryDarkBottom],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            VStack(spacing: 28) {
                LotusLogo(size: 130, color: .amber)
                    .shadow(color: .orange.opacity(0.28), radius: 20)
                
                VStack(spacing: 8) {
                    Text("Namaste")
                        .font(.system(size: 30, weight: .light, design: .serif))
                        .foregroundColor(.amber)
                        .tracking(2.5)
                    
                    Text("Session Complete")
                        .font(.system(.title, design: .rounded))
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                }
                
                HStack(spacing: 12) {
                    completionStatPill(label: "ROUNDS", value: "\(viewModel.totalRounds)")
                    completionStatPill(label: "TIME", value: formatElapsedTime(viewModel.totalSecondsElapsed))
                    completionStatPill(label: "RATIO", value: viewModel.ratio.displayString)
                }
                .padding(.horizontal, 24)
                
                Button(action: {
                    dismiss()
                }) {
                    Text("Done")
                        .font(.system(.headline, design: .rounded))
                        .fontWeight(.bold)
                        .foregroundColor(.black)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(Color.teal)
                        .clipShape(Capsule())
                        .shadow(color: Color.teal.opacity(0.32), radius: 12)
                }
                .padding(.horizontal, 36)
                .padding(.top, 12)
            }
        }
    }
    
    private func completionStatPill(label: String, value: String) -> some View {
        VStack(spacing: 4) {
            Text(label)
                .font(.system(size: 10, weight: .bold, design: .rounded))
                .foregroundColor(.white.opacity(0.5))
                .tracking(1.2)
            Text(value)
                .font(.system(.subheadline, design: .rounded))
                .fontWeight(.bold)
                .monospacedDigit()
                .foregroundColor(.white)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(Color.white.opacity(0.07))
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
    
    private func formatElapsedTime(_ totalSeconds: Int) -> String {
        let minutes = totalSeconds / 60
        let seconds = totalSeconds % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}

#Preview {
    PracticeView(
        practiceType: .nadiShodhana,
        ratio: BreathingRatio(inhale: 4, holdIn: 4, exhale: 4, holdOut: 2),
        rounds: 3
    )
}
