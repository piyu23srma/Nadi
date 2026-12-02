import SwiftUI

/// Clean Modern Wellness onboarding screen introducing NadiShuddhi.
public struct WelcomeView: View {
    @AppStorage("hasSeenWelcome") private var hasSeenWelcome = false
    @State private var animateLotus = false
    @State private var fadeInContent = false
    
    public init() {}
    
    public var body: some View {
        ZStack {
            NadiTheme.groupedBackground.ignoresSafeArea()
            
            // Soft ambient top glow
            RadialGradient(
                colors: [Color.teal.opacity(0.14), Color.clear],
                center: .top,
                startRadius: 20,
                endRadius: 380
            )
            .ignoresSafeArea()
            
            VStack(spacing: 0) {
                ScrollView(showsIndicators: false) {
                    VStack(spacing: 28) {
                        Spacer(minLength: 24)
                        
                        // Hero Emblem
                        ZStack {
                            Circle()
                                .fill(Color.teal.opacity(0.08))
                                .frame(width: 170, height: 170)
                            
                            LotusLogo(size: 120)
                                .scaleEffect(animateLotus ? 1.04 : 0.96)
                        }
                        .opacity(fadeInContent ? 1.0 : 0.0)
                        
                        // Brand Title
                        VStack(spacing: 8) {
                            Text("नाडी शुद्धि")
                                .font(.system(.subheadline, design: .serif))
                                .foregroundColor(.amber)
                                .tracking(2.5)
                            
                            Text("NadiShuddhi")
                                .font(.system(size: 36, weight: .bold, design: .rounded))
                                .foregroundColor(.primary)
                            
                            Text("Your daily sanctuary for pranayama & mindful breathwork.")
                                .font(.system(.subheadline, design: .rounded))
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 28)
                                .lineSpacing(3)
                        }
                        .opacity(fadeInContent ? 1.0 : 0.0)
                        
                        // Feature Bento Highlights
                        VStack(spacing: 12) {
                            featureRow(
                                icon: "arrow.left.arrow.right",
                                color: .teal,
                                title: "Guided Pranayama",
                                subtitle: "Nadi Shodhana, Surya Bhedi, Chandra Bhedi, and Bhramari with custom retention."
                            )
                            
                            featureRow(
                                icon: "waveform.and.mic",
                                color: .indigo,
                                title: "Synthesized Sound & Voice",
                                subtitle: "Harmonic singing bowls, soft voice cues, and gentle haptics for eyes-closed focus."
                            )
                            
                            featureRow(
                                icon: "lungs.fill",
                                color: .orange,
                                title: "Capacity & Streaks",
                                subtitle: "Measure nostril & lung capacity and track consistency with native Swift Charts."
                            )
                        }
                        .padding(.horizontal, 20)
                        .opacity(fadeInContent ? 1.0 : 0.0)
                    }
                    .padding(.bottom, 24)
                }
                
                // Bottom CTA
                VStack(spacing: 12) {
                    Button(action: {
                        HapticManager.shared.triggerPhaseChange()
                        withAnimation(.easeInOut(duration: 0.45)) {
                            hasSeenWelcome = true
                        }
                    }) {
                        HStack(spacing: 8) {
                            Text("Get Started")
                                .font(.system(.headline, design: .rounded))
                                .fontWeight(.bold)
                            Image(systemName: "arrow.right")
                                .font(.system(.subheadline, weight: .bold))
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 17)
                        .background(Color.teal)
                        .clipShape(Capsule())
                        .shadow(color: Color.teal.opacity(0.28), radius: 14, y: 6)
                    }
                    .accessibilityLabel("Get started with NadiShuddhi")
                }
                .padding(.horizontal, 24)
                .padding(.vertical, 16)
            }
        }
        .onAppear {
            withAnimation(.easeOut(duration: 0.8)) {
                fadeInContent = true
            }
            withAnimation(.easeInOut(duration: 3.2).repeatForever(autoreverses: true)) {
                animateLotus = true
            }
        }
    }
    
    private func featureRow(icon: String, color: Color, title: String, subtitle: String) -> some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(color)
                .frame(width: 44, height: 44)
                .background(color.opacity(0.12))
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.system(.subheadline, design: .rounded))
                    .fontWeight(.bold)
                    .foregroundColor(.primary)
                
                Text(subtitle)
                    .font(.system(.caption, design: .rounded))
                    .foregroundColor(.secondary)
                    .lineSpacing(2)
            }
            
            Spacer(minLength: 0)
        }
        .padding(14)
        .nadiCard(cornerRadius: 18)
    }
}

#Preview {
    WelcomeView()
}
