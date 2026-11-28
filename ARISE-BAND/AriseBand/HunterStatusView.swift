import SwiftUI

struct HunterStatusView: View {
    @State private var attributes: [HunterAttribute] = [
        HunterAttribute(code: "STR", name: "Strength", description: "Bodyweight & resistance output", value: 10, icon: "dumbbell.fill", color: HunterTheme.crimsonDanger),
        HunterAttribute(code: "VIT", name: "Vitality", description: "Sleep recovery & hydration", value: 10, icon: "heart.circle.fill", color: HunterTheme.emeraldPulse),
        HunterAttribute(code: "END", name: "Endurance", description: "Daily step volume & cardio", value: 10, icon: "flame.circle.fill", color: HunterTheme.amberAlert),
        HunterAttribute(code: "AGI", name: "Agility", description: "Movement pace & mobility", value: 10, icon: "bolt.fill", color: HunterTheme.neonCyan),
        HunterAttribute(code: "DISC", name: "Discipline", description: "Quest consistency & streak", value: 10, icon: "shield.checkered", color: HunterTheme.electricBlue),
        HunterAttribute(code: "WIS", name: "Wisdom", description: "Reading & deep study sessions", value: 10, icon: "brain.head.profile", color: HunterTheme.surgeViolet)
    ]

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 18) {
                HUDSectionHeader(tag: "SYSTEM WINDOW", title: "Hunter Status Sheet")

                HUDPanel(accent: HunterTheme.neonCyan) {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("NAME: VENU")
                                .font(.system(size: 12, weight: .bold, design: .monospaced))
                                .foregroundStyle(HunterTheme.neonCyan)
                            Text("LEVEL 01 • E-RANK")
                                .font(.system(size: 24, weight: .black, design: .rounded))
                                .foregroundStyle(HunterTheme.textPrimary)
                            Text("TITLE: AWAKENED INITIATE")
                                .font(.system(size: 12, weight: .semibold, design: .monospaced))
                                .foregroundStyle(HunterTheme.textSecondary)
                        }
                        Spacer()
                        VStack(alignment: .trailing, spacing: 4) {
                            Text("STAT POINTS")
                                .font(.system(size: 10, weight: .bold, design: .monospaced))
                                .foregroundStyle(HunterTheme.textSecondary)
                            Text("0")
                                .font(.system(size: 30, weight: .black, design: .monospaced))
                                .foregroundStyle(HunterTheme.amberAlert)
                        }
                    }

                    Divider().background(HunterTheme.neonCyan.opacity(0.25))

                    HStack {
                        lifetimeMetric(label: "TOTAL XP", value: "0")
                        Spacer()
                        lifetimeMetric(label: "WORKOUTS", value: "0")
                        Spacer()
                        lifetimeMetric(label: "TOTAL STEPS", value: "0")
                        Spacer()
                        lifetimeMetric(label: "STREAK", value: "0 DAYS")
                    }
                }

                VStack(alignment: .leading, spacing: 12) {
                    HUDSectionHeader(tag: "CORE PARAMETERS", title: "Hunter Attributes", accent: HunterTheme.electricBlue)

                    ForEach(attributes) { attr in
                        HUDPanel(accent: attr.color, padding: 14) {
                            HStack(spacing: 14) {
                                Image(systemName: attr.icon)
                                    .font(.title2)
                                    .foregroundStyle(attr.color)
                                    .frame(width: 36)

                                VStack(alignment: .leading, spacing: 2) {
                                    HStack {
                                        Text(attr.code)
                                            .font(.system(size: 13, weight: .black, design: .monospaced))
                                            .foregroundStyle(attr.color)
                                        Text("— \(attr.name)")
                                            .font(.system(size: 15, weight: .bold))
                                            .foregroundStyle(HunterTheme.textPrimary)
                                    }
                                    Text(attr.description)
                                        .font(.system(size: 12))
                                        .foregroundStyle(HunterTheme.textSecondary)
                                }
                                Spacer()
                                Text("\(attr.value)")
                                    .font(.system(size: 24, weight: .black, design: .monospaced))
                                    .foregroundStyle(HunterTheme.textPrimary)
                            }
                        }
                    }
                }
            }
            .padding(16)
        }
    }

    private func lifetimeMetric(label: String, value: String) -> some View {
        VStack(spacing: 3) {
            Text(value)
                .font(.system(size: 15, weight: .black, design: .monospaced))
                .foregroundStyle(HunterTheme.textPrimary)
            Text(label)
                .font(.system(size: 9, weight: .bold, design: .monospaced))
                .foregroundStyle(HunterTheme.textMuted)
        }
    }
}
