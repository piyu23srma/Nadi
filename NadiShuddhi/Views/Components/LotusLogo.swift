import SwiftUI

/// A custom SwiftUI Shape representing a single lotus petal.
public struct LotusPetal: Shape {
    public func path(in rect: CGRect) -> Path {
        var path = Path()
        // Start at the bottom center of the boundary
        path.move(to: CGPoint(x: rect.midX, y: rect.maxY))
        // Left curve to the top point
        path.addQuadCurve(to: CGPoint(x: rect.midX, y: rect.minY), control: CGPoint(x: rect.minX, y: rect.midY))
        // Right curve back to the bottom point
        path.addQuadCurve(to: CGPoint(x: rect.midX, y: rect.maxY), control: CGPoint(x: rect.maxX, y: rect.midY))
        return path
    }
}

/// A programmatic, vector-based Lotus Flower logo.
/// Creates a premium, high-fidelity visual emblem using pure SwiftUI.
public struct LotusLogo: View {
    public var size: CGFloat = 120
    public var color: Color = Color(red: 0.95, green: 0.60, blue: 0.30) // Soft yoga amber/gold
    
    @State private var isAnimating = false
    
    public init(size: CGFloat = 120, color: Color = Color(red: 0.95, green: 0.60, blue: 0.30)) {
        self.size = size
        self.color = color
    }
    
    public var body: some View {
        ZStack {
            // Subtle glowing background aura
            Circle()
                .fill(
                    RadialGradient(
                        colors: [color.opacity(0.2), color.opacity(0)],
                        center: .center,
                        startRadius: 0,
                        endRadius: size * 0.8
                    )
                )
                .frame(width: size * 1.5, height: size * 1.5)
                .scaleEffect(isAnimating ? 1.15 : 0.95)
                .animation(.easeInOut(duration: 4.0).repeatForever(autoreverses: true), value: isAnimating)
            
            // Programmatic petals
            Group {
                // Bottom foundation leaves (Greenish/Teal accent)
                LotusPetal()
                    .fill(
                        LinearGradient(
                            colors: [Color.teal.opacity(0.4), Color.teal.opacity(0.1)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: size * 0.22, height: size * 0.65)
                    .rotationEffect(.degrees(-75), anchor: .bottom)
                
                LotusPetal()
                    .fill(
                        LinearGradient(
                            colors: [Color.teal.opacity(0.4), Color.teal.opacity(0.1)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: size * 0.22, height: size * 0.65)
                    .rotationEffect(.degrees(75), anchor: .bottom)
                
                // Outer side petals (Warm gold/rose)
                LotusPetal()
                    .fill(
                        LinearGradient(
                            colors: [color.opacity(0.6), color.opacity(0.2)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: size * 0.25, height: size * 0.75)
                    .rotationEffect(.degrees(-45), anchor: .bottom)
                
                LotusPetal()
                    .fill(
                        LinearGradient(
                            colors: [color.opacity(0.6), color.opacity(0.2)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: size * 0.25, height: size * 0.75)
                    .rotationEffect(.degrees(45), anchor: .bottom)
                
                // Inner side petals
                LotusPetal()
                    .fill(
                        LinearGradient(
                            colors: [color.opacity(0.8), color.opacity(0.3)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: size * 0.26, height: size * 0.82)
                    .rotationEffect(.degrees(-22.5), anchor: .bottom)
                
                LotusPetal()
                    .fill(
                        LinearGradient(
                            colors: [color.opacity(0.8), color.opacity(0.3)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: size * 0.26, height: size * 0.82)
                    .rotationEffect(.degrees(22.5), anchor: .bottom)
                
                // Center main petal
                LotusPetal()
                    .fill(
                        LinearGradient(
                            colors: [color, color.opacity(0.4)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: size * 0.28, height: size * 0.9)
            }
            .offset(y: size * 0.15) // Re-center alignment to anchor bottom of petals
            
            // Golden center core
            Circle()
                .fill(color)
                .frame(width: size * 0.08, height: size * 0.08)
                .offset(y: size * 0.15)
                .shadow(color: color, radius: 4)
        }
        .frame(width: size, height: size)
        .onAppear {
            isAnimating = true
        }
    }
}

#Preview {
    ZStack {
        Color(white: 0.1)
            .ignoresSafeArea()
        LotusLogo(size: 150)
    }
}
