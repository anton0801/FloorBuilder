import SwiftUI

// MARK: - Color Palette
extension Color {
    // Primary Brand
    static let fbPrimary       = Color(hex: "#1B3A5C")   // Deep Navy
    static let fbSecondary     = Color(hex: "#2D6A9F")   // Steel Blue
    static let fbAccent        = Color(hex: "#F4A623")   // Construction Gold
    static let fbAccentWarm    = Color(hex: "#E8621A")   // Safety Orange
    
    // Backgrounds
    static let fbBg            = Color(hex: "#F5F7FA")   // Light Gray
    static let fbBgDark        = Color(hex: "#0D1F33")   // Dark Navy
    static let fbSurface       = Color(hex: "#FFFFFF")
    static let fbSurfaceDark   = Color(hex: "#152A44")
    
    // Semantic
    static let fbSuccess       = Color(hex: "#27AE60")
    static let fbWarning       = Color(hex: "#F39C12")
    static let fbDanger        = Color(hex: "#E74C3C")
    static let fbInfo          = Color(hex: "#3498DB")
    
    // Text
    static let fbTextPrimary   = Color(hex: "#1A2332")
    static let fbTextSecondary = Color(hex: "#6B7C93")
    static let fbTextMuted     = Color(hex: "#A0AEC0")
    
    // Floor Status Colors
    static let floorCompleted  = Color(hex: "#27AE60")
    static let floorInProgress = Color(hex: "#F4A623")
    static let floorPending    = Color(hex: "#95A5A6")
    static let floorRoof       = Color(hex: "#8E44AD")
    
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(.sRGB,
                  red:   Double(r) / 255,
                  green: Double(g) / 255,
                  blue:  Double(b) / 255,
                  opacity: Double(a) / 255)
    }
}

// MARK: - Gradients
extension LinearGradient {
    static let primaryGradient = LinearGradient(
        colors: [Color.fbPrimary, Color.fbSecondary],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    static let accentGradient = LinearGradient(
        colors: [Color.fbAccent, Color.fbAccentWarm],
        startPoint: .leading,
        endPoint: .trailing
    )
    static let heroGradient = LinearGradient(
        colors: [Color(hex: "#0D1F33"), Color(hex: "#1B3A5C"), Color(hex: "#2D6A9F")],
        startPoint: .top,
        endPoint: .bottom
    )
    static let cardGradient = LinearGradient(
        colors: [Color.fbSurface, Color(hex: "#EEF2F7")],
        startPoint: .top,
        endPoint: .bottom
    )
}

// MARK: - Typography
struct FBFont {
    static func largeTitle() -> Font { .system(size: 34, weight: .bold, design: .rounded) }
    static func title()      -> Font { .system(size: 28, weight: .bold, design: .rounded) }
    static func title2()     -> Font { .system(size: 22, weight: .semibold, design: .rounded) }
    static func title3()     -> Font { .system(size: 20, weight: .semibold, design: .rounded) }
    static func headline()   -> Font { .system(size: 17, weight: .semibold, design: .rounded) }
    static func body()       -> Font { .system(size: 16, weight: .regular, design: .rounded) }
    static func callout()    -> Font { .system(size: 15, weight: .medium, design: .rounded) }
    static func subheadline()-> Font { .system(size: 14, weight: .medium, design: .rounded) }
    static func footnote()   -> Font { .system(size: 13, weight: .regular, design: .rounded) }
    static func caption()    -> Font { .system(size: 12, weight: .regular, design: .rounded) }
    static func caption2()   -> Font { .system(size: 11, weight: .medium, design: .rounded) }
}

// MARK: - Animation
extension Animation {
    static let springy = Animation.spring(response: 0.4, dampingFraction: 0.7)
    static let smooth = Animation.easeInOut(duration: 0.3)
    static let quick = Animation.easeOut(duration: 0.2)
}

// MARK: - Shadow
struct FBShadow: ViewModifier {
    var radius: CGFloat = 8
    var y: CGFloat = 4
    var opacity: Double = 0.08
    func body(content: Content) -> some View {
        content.shadow(color: Color.fbPrimary.opacity(opacity), radius: radius, x: 0, y: y)
    }
}

extension View {
    func fbShadow(radius: CGFloat = 8, y: CGFloat = 4, opacity: Double = 0.08) -> some View {
        modifier(FBShadow(radius: radius, y: y, opacity: opacity))
    }
}

// MARK: - Card Style
struct FBCardStyle: ViewModifier {
    @Environment(\.colorScheme) var colorScheme
    var cornerRadius: CGFloat = 16
    
    func body(content: Content) -> some View {
        content
            .background(colorScheme == .dark ? Color.fbSurfaceDark : Color.fbSurface)
            .cornerRadius(cornerRadius)
            .fbShadow()
    }
}

extension View {
    func fbCard(cornerRadius: CGFloat = 16) -> some View {
        modifier(FBCardStyle(cornerRadius: cornerRadius))
    }
}

// MARK: - Priority Color
extension String {
    var priorityColor: Color {
        switch self.lowercased() {
        case "high":   return .fbDanger
        case "medium": return .fbWarning
        case "low":    return .fbSuccess
        default:       return .fbTextSecondary
        }
    }
}
