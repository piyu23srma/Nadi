import SwiftUI

/// A highly visual, responsive breathing circle that guides the user through expansion (inhale),
/// retention (hold), and contraction (exhale) with calming color shifts.
/// For Nadi Shodhana, it displays two custom semi-circles facing each other
/// representing the Ida and Pingala nostrils.
public struct BreathingRing: View {
    // MARK: - Inputs
    public let phase: BreathingPhase
    public let secondsElapsed: Int
    public let stepDuration: Int
    public let isPaused: Bool
    public let animationStyle: UserPreferences.AnimationStyle
    public let practiceType: PracticeType
    public let activeNostril: ActiveNostril
    
    @State private var breathingPulse = false
    
    public init(
        phase: BreathingPhase,
        secondsElapsed: Int,
        stepDuration: Int,
        isPaused: Bool,
        animationStyle: UserPreferences.AnimationStyle,
        practiceType: PracticeType = .nadiShodhana,
        activeNostril: ActiveNostril = .both
    ) {
        self.phase = phase
        self.secondsElapsed = secondsElapsed
        self.stepDuration = stepDuration
        self.isPaused = isPaused
        self.animationStyle = animationStyle
        self.practiceType = practiceType
        self.activeNostril = activeNostril
    }
    
    // MARK: - Computed Properties
    /// Computes the current target scale based on the breathing phase and the progress within the phase.
    private var targetScale: CGFloat {
        guard !isPaused else { return 0.75 }
        
        let progress = stepDuration > 0 ? CGFloat(secondsElapsed) / CGFloat(stepDuration) : 0.0
        let clampedProgress = min(max(progress, 0.0), 1.0)
        
        let minScale: CGFloat = 0.60
        let maxScale: CGFloat = 1.15
        
        switch phase {
        case .inhale:
            return minScale + (maxScale - minScale) * clampedProgress
        case .holdIn:
            return maxScale
        case .exhale:
            return maxScale - (maxScale - minScale) * clampedProgress
        case .holdOut:
            return minScale
        }
    }
    
    /// Calming colors representing each breath phase.
    private var phaseColors: [Color] {
        switch phase {
        case .inhale:
            return [Color(red: 0.08, green: 0.70, blue: 0.65), Color(red: 0.35, green: 0.85, blue: 0.70)]
        case .holdIn:
            return [Color(red: 0.25, green: 0.40, blue: 0.90), Color(red: 0.40, green: 0.60, blue: 0.95)]
        case .exhale:
            return [Color(red: 0.90, green: 0.55, blue: 0.20), Color(red: 0.95, green: 0.75, blue: 0.35)]
        case .holdOut:
            return [Color(red: 0.40, green: 0.50, blue: 0.60), Color(red: 0.55, green: 0.65, blue: 0.75)]
        }
    }
    
    private var glowColor: Color {
        phaseColors.first?.opacity(0.4) ?? .clear
    }
    
    // MARK: - Body
    public var body: some View {
        ZStack {
            if practiceType == .nadiShodhana {
                dualSemiCircleRingView()
            } else {
                originalSingleCircleView()
            }
        }
        .animation(.easeInOut(duration: 1.0), value: targetScale) // Smooth 1s glide between ticks
        .animation(.easeInOut(duration: 1.0), value: phase)
        .onAppear {
            if !isPaused {
                withAnimation(.easeInOut(duration: 4.0).repeatForever(autoreverses: true)) {
                    breathingPulse = true
                }
            }
        }
        .onChange(of: isPaused) { _, paused in
            if !paused {
                withAnimation(.easeInOut(duration: 4.0).repeatForever(autoreverses: true)) {
                    breathingPulse = true
                }
            } else {
                breathingPulse = false
            }
        }
    }
    
    // MARK: - Custom Views
    
    /// Custom dual semi-circle breathing ring layout for alternate nostril breathing.
    @ViewBuilder
    private func dualSemiCircleRingView() -> some View {
        let progress = stepDuration > 0 ? Double(secondsElapsed) / Double(stepDuration) : 0.0
        let clampedProgress = min(max(progress, 0.0), 1.0)
        
        let start: CGFloat = 0.01
        let end: CGFloat = 0.49
        let length: CGFloat = 0.48
        
        let leftTrim = leftTrimRange(progress: clampedProgress, start: start, end: end, length: length)
        let rightTrim = rightTrimRange(progress: clampedProgress, start: start, end: end, length: length)
        
        let diameter: CGFloat = 230
        let lineWidth: CGFloat = 12
        
        ZStack {
            // 1. Dynamic Outer Glowing Aura (positioned behind active channels)
            if phase == .holdIn || phase == .holdOut {
                Circle()
                    .fill(RadialGradient(colors: [glowColor, glowColor.opacity(0.05), .clear], center: .center, startRadius: 0, endRadius: 180))
                    .frame(width: 320, height: 320)
                    .blur(radius: 20)
                    .scaleEffect(targetScale * 1.1)
            } else if activeNostril == .left && (phase == .inhale || phase == .exhale) {
                Circle()
                    .fill(RadialGradient(colors: [glowColor, glowColor.opacity(0.05), .clear], center: .center, startRadius: 0, endRadius: 180))
                    .frame(width: 320, height: 320)
                    .blur(radius: 20)
                    .scaleEffect(targetScale * 1.1)
                    .offset(x: -40)
            } else if activeNostril == .right && (phase == .inhale || phase == .exhale) {
                Circle()
                    .fill(RadialGradient(colors: [glowColor, glowColor.opacity(0.05), .clear], center: .center, startRadius: 0, endRadius: 180))
                    .frame(width: 320, height: 320)
                    .blur(radius: 20)
                    .scaleEffect(targetScale * 1.1)
                    .offset(x: 40)
            }
            
            // 2. Dual Semi-Circles Container
            ZStack {
                // Left Semi-Circle (Ida) - Rotated 90 degrees to face left
                ZStack {
                    // Background track (soft visual anchor)
                    Circle()
                        .trim(from: start, to: end)
                        .stroke(
                            Color.white.opacity(0.08),
                            style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                        )
                    
                    // Active progression fill
                    if leftTrim.to > leftTrim.from {
                        Circle()
                            .trim(from: leftTrim.from, to: leftTrim.to)
                            .stroke(
                                LinearGradient(
                                    colors: phaseColors,
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                            )
                            .shadow(color: phaseColors.first?.opacity(0.4) ?? .clear, radius: 8)
                    }
                }
                .frame(width: diameter, height: diameter)
                .rotationEffect(.degrees(90))
                
                // Right Semi-Circle (Pingala) - Rotated -90 degrees to face right
                ZStack {
                    // Background track (soft visual anchor)
                    Circle()
                        .trim(from: start, to: end)
                        .stroke(
                            Color.white.opacity(0.08),
                            style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                        )
                    
                    // Active progression fill
                    if rightTrim.to > rightTrim.from {
                        Circle()
                            .trim(from: rightTrim.from, to: rightTrim.to)
                            .stroke(
                                LinearGradient(
                                    colors: phaseColors,
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                            )
                            .shadow(color: phaseColors.first?.opacity(0.4) ?? .clear, radius: 8)
                    }
                }
                .frame(width: diameter, height: diameter)
                .rotationEffect(.degrees(-90))
            }
            .scaleEffect(targetScale)
            
            // 3. Central Visual Core (Programmatic Lotus Logo or Glowing Nucleus)
            if animationStyle == .pulsing {
                LotusLogo(size: 85, color: phaseColors.first ?? .orange)
                    .scaleEffect(targetScale * 0.9)
            } else {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [phaseColors.first ?? .teal, (phaseColors.first ?? .teal).opacity(0.3)],
                            center: .center,
                            startRadius: 0,
                            endRadius: 40
                        )
                    )
                    .frame(width: 70, height: 70)
                    .scaleEffect(targetScale)
                    .shadow(color: phaseColors.first?.opacity(0.5) ?? .clear, radius: 10)
            }
        }
        .frame(width: 340, height: 340)
    }
    
    /// Original single circular breathing ring layout for all other pranayama practices.
    @ViewBuilder
    private func originalSingleCircleView() -> some View {
        ZStack {
            // 1. Dynamic Outer Glowing Aura
            Circle()
                .fill(
                    RadialGradient(
                        colors: [glowColor, glowColor.opacity(0.1), .clear],
                        center: .center,
                        startRadius: 0,
                        endRadius: 180
                    )
                )
                .frame(width: 320, height: 320)
                .blur(radius: 20)
                .scaleEffect(targetScale * 1.15)
            
            // 2. Secondary Floating Ring (Micro-animation)
            Circle()
                .stroke(
                    LinearGradient(
                        colors: phaseColors.map { $0.opacity(0.25) },
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 2
                )
                .frame(width: 250, height: 250)
                .scaleEffect(targetScale * (breathingPulse ? 1.03 : 0.98))
                .rotationEffect(.degrees(breathingPulse ? 360 : 0))
            
            // 3. Main Glassmorphic Breathing Ring
            Circle()
                .fill(
                    LinearGradient(
                        colors: phaseColors.map { $0.opacity(0.15) },
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .frame(width: 230, height: 230)
                .overlay(
                    Circle()
                        .stroke(
                            LinearGradient(
                                colors: phaseColors,
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 3
                        )
                )
                .shadow(color: phaseColors.first?.opacity(0.3) ?? .clear, radius: 15, x: 0, y: 8)
                .scaleEffect(targetScale)
            
            // 4. Central Visual Core (Programmatic Lotus Logo)
            if animationStyle == .pulsing {
                LotusLogo(size: 100, color: phaseColors.first ?? .orange)
                    .scaleEffect(targetScale * 0.9)
            } else {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [phaseColors.first ?? .teal, (phaseColors.first ?? .teal).opacity(0.3)],
                            center: .center,
                            startRadius: 0,
                            endRadius: 40
                        )
                    )
                    .frame(width: 80, height: 80)
                    .scaleEffect(targetScale)
                    .shadow(color: phaseColors.first?.opacity(0.5) ?? .clear, radius: 10)
            }
        }
        .frame(width: 340, height: 340)
    }
    
    // MARK: - Trim Calculations
    
    private func leftTrimRange(progress: Double, start: CGFloat, end: CGFloat, length: CGFloat) -> (from: CGFloat, to: CGFloat) {
        if phase == .holdIn {
            return (start, end)
        }
        if phase == .holdOut {
            return (start, start)
        }
        guard activeNostril == .left else { return (start, start) }
        
        switch phase {
        case .inhale:
            // Fill up continuously: from bottom (start) to top (end)
            return (start, start + length * CGFloat(progress))
        case .exhale:
            // Empty down continuously: from top (end) to bottom (start)
            return (start, start + length * CGFloat(1.0 - progress))
        default:
            return (start, start)
        }
    }
    
    private func rightTrimRange(progress: Double, start: CGFloat, end: CGFloat, length: CGFloat) -> (from: CGFloat, to: CGFloat) {
        if phase == .holdIn {
            return (start, end)
        }
        if phase == .holdOut {
            return (start, start)
        }
        guard activeNostril == .right else { return (start, start) }
        
        switch phase {
        case .inhale:
            // Fill up continuously: from bottom (end) to top (start)
            return (end - length * CGFloat(progress), end)
        case .exhale:
            // Empty down continuously: from top (start) to bottom (end)
            return (start + length * CGFloat(progress), end)
        default:
            return (start, start)
        }
    }
}

#Preview {
    ZStack {
        Color(white: 0.05).ignoresSafeArea()
        VStack(spacing: 40) {
            // Preview Nadi Shodhana style (Left Inhale)
            BreathingRing(
                phase: .inhale,
                secondsElapsed: 2,
                stepDuration: 4,
                isPaused: false,
                animationStyle: .pulsing,
                practiceType: .nadiShodhana,
                activeNostril: .left
            )
            
            // Preview Nadi Shodhana style (Right Exhale)
            BreathingRing(
                phase: .exhale,
                secondsElapsed: 2,
                stepDuration: 4,
                isPaused: false,
                animationStyle: .pulsing,
                practiceType: .nadiShodhana,
                activeNostril: .right
            )
        }
    }
}
