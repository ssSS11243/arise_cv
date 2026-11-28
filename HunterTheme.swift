import SwiftUI

enum HunterTheme {
    static let voidBlack = Color(red: 0.02, green: 0.03, blue: 0.05)
    static let panelDark = Color(red: 0.05, green: 0.08, blue: 0.13)
    static let panelElevated = Color(red: 0.08, green: 0.12, blue: 0.19)
    static let neonCyan = Color(red: 0.00, green: 0.90, blue: 1.00)
    static let electricBlue = Color(red: 0.12, green: 0.45, blue: 1.00)
    static let surgeViolet = Color(red: 0.48, green: 0.25, blue: 1.00)
    static let emeraldPulse = Color(red: 0.05, green: 0.88, blue: 0.55)
    static let amberAlert = Color(red: 1.00, green: 0.72, blue: 0.10)
    static let crimsonDanger = Color(red: 1.00, green: 0.22, blue: 0.34)
    static let textPrimary = Color.white
    static let textSecondary = Color(red: 0.62, green: 0.72, blue: 0.84)
    static let textMuted = Color(red: 0.38, green: 0.47, blue: 0.58)

    static let cyanBlueGradient = LinearGradient(
        colors: [neonCyan, electricBlue],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let cardFillGradient = LinearGradient(
        colors: [panelElevated.opacity(0.85), panelDark.opacity(0.95)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}

enum HapticEngine {
    static func tap() {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }
    static func systemAlert() {
        UINotificationFeedbackGenerator().notificationOccurred(.success)
    }
}
