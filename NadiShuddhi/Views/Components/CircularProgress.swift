import SwiftUI

/// A highly polished circular progress indicator used to display countdowns or session completions.
public struct CircularProgress: View {
    public let progress: Double // Normalized value between 0.0 and 1.0
    public let text: String      // Central text (e.g. seconds countdown)
    public let subtext: String   // Central subtext (e.g. active nostril or phase)
    public var size: CGFloat = 280
    public var strokeWidth: CGFloat = 6
    public var color: Color = .teal
    
    public init(
        progress: Double,
        text: String,
        subtext: String,
        size: CGFloat = 280,
        strokeWidth: CGFloat = 6,
        color: Color = .teal
    ) {
        self.progress = progress
        self.text = text
        self.subtext = subtext
        self.size = size
        self.strokeWidth = strokeWidth
        self.color = color
    }
    
    public var body: some View {
        ZStack {
            // Background Track
            Circle()
                .stroke(color.opacity(0.12), lineWidth: strokeWidth)
            
            // Foreground Trimmed Progress Ring
            Circle()
                .trim(from: 0.0, to: CGFloat(min(progress, 1.0)))
                .stroke(
                    color,
                    style: StrokeStyle(lineWidth: strokeWidth, lineCap: .round)
                )
                .rotationEffect(Angle(degrees: -90)) // Start from top center
                .animation(.linear(duration: 0.3), value: progress) // Snappy yet smooth
            
            // Central Info Typography
            VStack(spacing: 2) {
                Text(text)
                    .font(.system(size: 56, weight: .light, design: .rounded))
                    .foregroundColor(.primary)
                
                if !subtext.isEmpty {
                    Text(subtext)
                        .font(.system(size: 11, weight: .semibold, design: .rounded))
                        .foregroundColor(.secondary)
                        .textCase(.uppercase)
                        .tracking(1.8)
                }
            }
        }
        .frame(width: size, height: size)
    }
}

#Preview {
    ZStack {
        Color.black.ignoresSafeArea()
        CircularProgress(
            progress: 0.75,
            text: "6",
            subtext: "Inhale Left",
            color: .teal
        )
    }
}
