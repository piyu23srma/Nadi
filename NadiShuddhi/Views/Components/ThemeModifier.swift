import SwiftUI

/// A ViewModifier that overrides the color scheme based on the user's preferences.
public struct ThemeModifier: ViewModifier {
    public let themeString: String
    
    public init(themeString: String) {
        self.themeString = themeString
    }
    
    public var colorScheme: ColorScheme? {
        switch themeString {
        case "dark":
            return .dark
        case "light":
            return .light
        default:
            return nil
        }
    }
    
    public func body(content: Content) -> some View {
        content
            .preferredColorScheme(colorScheme)
    }
}

public extension View {
    /// Applies the preferred color scheme based on a string representation ("dark", "light", or "system").
    func applyTheme(_ themeString: String) -> some View {
        self.modifier(ThemeModifier(themeString: themeString))
    }
}
