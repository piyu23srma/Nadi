import SwiftUI

// MARK: - Shared Color Tokens
public extension Color {
    static let slate = Color(red: 0.45, green: 0.55, blue: 0.65)
    static let amber = Color(red: 0.95, green: 0.60, blue: 0.30)
}

/// Shared Mobbin-inspired Clean Modern Wellness design tokens and helpers.
public enum NadiTheme {
    public static let accent: Color = .teal
    public static let warmAmber = Color(red: 0.94, green: 0.58, blue: 0.28)
    public static let sanctuaryDarkTop = Color(red: 0.05, green: 0.07, blue: 0.12)
    public static let sanctuaryDarkBottom = Color(red: 0.08, green: 0.12, blue: 0.19)
    
    public static var groupedBackground: Color {
        Color(uiColor: .systemGroupedBackground)
    }
    
    public static var cardBackground: Color {
        Color(uiColor: .secondarySystemGroupedBackground)
    }
    
    public static var tertiarySurface: Color {
        Color(uiColor: .tertiarySystemGroupedBackground)
    }
    
    public static var hairlineBorder: Color {
        Color.primary.opacity(0.06)
    }
}

// MARK: - Shared Card Modifier
public struct NadiCardModifier: ViewModifier {
    public let cornerRadius: CGFloat
    public let isSelected: Bool
    public let accentColor: Color
    
    public init(cornerRadius: CGFloat = 20, isSelected: Bool = false, accentColor: Color = .teal) {
        self.cornerRadius = cornerRadius
        self.isSelected = isSelected
        self.accentColor = accentColor
    }
    
    public func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(NadiTheme.cardBackground)
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(
                        isSelected ? accentColor : NadiTheme.hairlineBorder,
                        lineWidth: isSelected ? 1.75 : 1
                    )
            )
            .shadow(color: Color.black.opacity(0.04), radius: 12, x: 0, y: 4)
    }
}

public extension View {
    /// Applies a clean Mobbin-style bento card surface with subtle hairline border and soft elevation.
    func nadiCard(cornerRadius: CGFloat = 20, isSelected: Bool = false, accent: Color = .teal) -> some View {
        modifier(NadiCardModifier(cornerRadius: cornerRadius, isSelected: isSelected, accentColor: accent))
    }
}

// MARK: - Section Header
public struct NadiSectionHeader: View {
    public let title: String
    public var trailingText: String? = nil
    public var action: (() -> Void)? = nil
    
    public init(title: String, trailingText: String? = nil, action: (() -> Void)? = nil) {
        self.title = title
        self.trailingText = trailingText
        self.action = action
    }
    
    public var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title)
                .font(.system(.caption, design: .rounded))
                .fontWeight(.semibold)
                .foregroundColor(.secondary)
                .textCase(.uppercase)
                .tracking(1.1)
            
            Spacer()
            
            if let trailingText, let action {
                Button(action: action) {
                    Text(trailingText)
                        .font(.system(.caption, design: .rounded))
                        .fontWeight(.semibold)
                        .foregroundColor(.teal)
                }
            }
        }
    }
}

// MARK: - PracticeType Presentation Helpers
public extension PracticeType {
    var iconName: String {
        switch self {
        case .nadiShodhana: return "arrow.left.arrow.right"
        case .bhramari: return "waveform.path"
        case .suryaBhedi: return "sun.max.fill"
        case .chandraBhedi: return "moon.fill"
        }
    }
    
    var accentColor: Color {
        switch self {
        case .nadiShodhana: return .teal
        case .bhramari: return .purple
        case .suryaBhedi: return .orange
        case .chandraBhedi: return .indigo
        }
    }
    
    var shortSubtitle: String {
        switch self {
        case .nadiShodhana: return "Alternate nostril balance with retention"
        case .bhramari: return "Soothing humming breath for calm"
        case .suryaBhedi: return "Right-nostril energizing breath"
        case .chandraBhedi: return "Left-nostril cooling & calming breath"
        }
    }
}
