import SwiftUI

struct HUDPanel<Content: View>: View {
    var accent: Color = HunterTheme.neonCyan
    var padding: CGFloat = 16
    @ViewBuilder var content: () -> Content
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            content()
        }
        .padding(padding)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(HunterTheme.cardFillGradient)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(
                    LinearGradient(
                        colors: [accent.opacity(0.65), accent.opacity(0.12), accent.opacity(0.4)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        )
        .shadow(color: accent.opacity(0.08), radius: 12, x: 0, y: 4)
    }
}

struct HUDSectionHeader: View {
    let tag: String
    let title: String
    var accent: Color = HunterTheme.neonCyan
    
    var body: some View {
        HStack(spacing: 8) {
            Rectangle()
                .fill(accent)
                .frame(width: 3, height: 18)
                .shadow(color: accent, radius: 4)
            
            VStack(alignment: .leading, spacing: 1) {
                Text(tag.uppercased())
                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                    .foregroundStyle(accent)
                    .tracking(1.4)
                
                Text(title)
                    .font(.system(size: 17, weight: .bold, design: .rounded))
                    .foregroundStyle(HunterTheme.textPrimary)
            }
            Spacer()
        }
    }
}

struct CircularStatGauge: View {
    let title: String
    let valueText: String
    let subtitle: String
    let progress: Double? // nil when no real data is available
    let icon: String
    var accent: Color = HunterTheme.neonCyan
    
    var body: some View {
        HUDPanel(accent: accent, padding: 14) {
            HStack(spacing: 14) {
                ZStack {
                    Circle()
                        .stroke(accent.opacity(0.16), lineWidth: 5)
                    
                    if let progress {
                        Circle()
                            .trim(from: 0, to: min(max(progress, 0), 1))
                            .stroke(
                                accent,
                                style: StrokeStyle(lineWidth: 5, lineCap: .round)
                            )
                            .rotationEffect(.degrees(-90))
                            .shadow(color: accent.opacity(0.6), radius: 4)
                    }
                    
                    Image(systemName: icon)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(progress == nil ? HunterTheme.textMuted : accent)
                }
                .frame(width: 46, height: 46)
                
                VStack(alignment: .leading, spacing: 3) {
                    Text(title.uppercased())
                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                        .foregroundStyle(HunterTheme.textSecondary)
                        .tracking(1.0)
                    
                    Text(valueText)
                        .font(.system(size: valueText == "No data available" ? 13 : 18, weight: .bold, design: .rounded))
                        .foregroundStyle(valueText == "No data available" ? HunterTheme.textMuted : HunterTheme.textPrimary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                    
                    Text(subtitle)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(HunterTheme.textMuted)
                }
                Spacer(minLength: 0)
            }
        }
    }
}

struct HUDProgressBar: View {
    let progress: Double
    var accent: Color = HunterTheme.neonCyan
    var height: CGFloat = 8
    
    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(Color.white.opacity(0.08))
                
                Capsule()
                    .fill(
                        LinearGradient(
                            colors: [accent, HunterTheme.electricBlue],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(width: max(0, min(geo.size.width, geo.size.width * progress)))
                    .shadow(color: accent.opacity(0.7), radius: 6)
            }
        }
        .frame(height: height)
    }
}
