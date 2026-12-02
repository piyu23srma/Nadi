import SwiftUI

/// Clean Apple Health / Mobbin-inspired bento metric card used to display statistics and streaks.
public struct StatCard: View {
    public let title: String
    public let value: String
    public let unit: String
    public let iconName: String
    public let accentColor: Color
    
    public init(
        title: String,
        value: String,
        unit: String,
        iconName: String,
        accentColor: Color = .amber
    ) {
        self.title = title
        self.value = value
        self.unit = unit
        self.iconName = iconName
        self.accentColor = accentColor
    }
    
    public var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 8) {
                Image(systemName: iconName)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(accentColor)
                    .frame(width: 28, height: 28)
                    .background(accentColor.opacity(0.12))
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                
                Text(title)
                    .font(.system(.caption, design: .rounded))
                    .fontWeight(.semibold)
                    .foregroundColor(.secondary)
                    .lineLimit(1)
                
                Spacer(minLength: 0)
            }
            
            HStack(alignment: .lastTextBaseline, spacing: 4) {
                Text(value)
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .monospacedDigit()
                    .foregroundColor(.primary)
                
                if !unit.isEmpty {
                    Text(unit)
                        .font(.system(.caption, design: .rounded))
                        .fontWeight(.semibold)
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding(16)
        .nadiCard(cornerRadius: 20)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(title): \(value) \(unit)")
    }
}

#Preview {
    ZStack {
        NadiTheme.groupedBackground.ignoresSafeArea()
        HStack(spacing: 12) {
            StatCard(
                title: "Sessions",
                value: "42",
                unit: "total",
                iconName: "lungs.fill",
                accentColor: .teal
            )
            StatCard(
                title: "Streak",
                value: "7",
                unit: "days",
                iconName: "flame.fill",
                accentColor: .orange
            )
        }
        .padding()
    }
}
