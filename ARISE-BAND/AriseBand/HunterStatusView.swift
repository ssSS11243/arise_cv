import SwiftUI
import SwiftData

struct HunterStatusView: View {
    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject private var systemEngine: HunterSystemEngine
    @Query private var profiles: [HunterProfile]

    private var profile: HunterProfile? { profiles.first }

    private var attributeList: [HunterAttribute] {
        let p = profile
        return [
            HunterAttribute(code: "STR", name: "Strength", description: "Bodyweight & resistance output", value: p?.strength ?? 10, icon: "dumbbell.fill", color: HunterTheme.crimsonDanger),
            HunterAttribute(code: "VIT", name: "Vitality", description: "Sleep recovery & hydration", value: p?.vitality ?? 10, icon: "heart.circle.fill", color: HunterTheme.emeraldPulse),
            HunterAttribute(code: "END", name: "Endurance", description: "Daily step volume & cardio", value: p?.endurance ?? 10, icon: "flame.circle.fill", color: HunterTheme.amberAlert),
            HunterAttribute(code: "AGI", name: "Agility", description: "Movement pace & mobility", value: p?.agility ?? 10, icon: "bolt.fill", color: HunterTheme.neonCyan),
            HunterAttribute(code: "DISC", name: "Discipline", description: "Quest consistency & streak", value: p?.discipline ?? 10, icon: "shield.checkered", color: HunterTheme.electricBlue),
            HunterAttribute(code: "WIS", name: "Wisdom", description: "Reading & deep study sessions", value: p?.wisdom ?? 10, icon: "brain.head.profile", color: HunterTheme.surgeViolet)
        ]
    }

    var body: some View {
        let level = profile?.level ?? 1
        let rank = systemEngine.rank(for: level)
        let unspent = profile?.unspentStatPoints ?? 0

        ScrollView(showsIndicators: false) {
            VStack(spacing: 18) {
                HUDSectionHeader(tag: "SYSTEM WINDOW", title: "Hunter Status Sheet")

                HUDPanel(accent: rank.badgeColor) {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("NAME: \(profile?.hunterName ?? "VENU")")
                                .font(.system(size: 12, weight: .bold, design: .monospaced))
                                .foregroundStyle(HunterTheme.neonCyan)
                            Text("LEVEL \(String(format: "%02d", level)) • \(rank.rawValue)")
                                .font(.system(size: 24, weight: .black, design: .rounded))
                                .foregroundStyle(HunterTheme.textPrimary)
                            Text("TITLE: \(rank.title.uppercased())")
                                .font(.system(size: 12, weight: .semibold, design: .monospaced))
                                .foregroundStyle(HunterTheme.textSecondary)
                        }
                        Spacer()
                        VStack(alignment: .trailing, spacing: 4) {
                            Text("STAT POINTS")
                                .font(.system(size: 10, weight: .bold, design: .monospaced))
                                .foregroundStyle(HunterTheme.textSecondary)
                            Text("\(unspent)")
                                .font(.system(size: 30, weight: .black, design: .monospaced))
                                .foregroundStyle(unspent > 0 ? HunterTheme.amberAlert : HunterTheme.textMuted)
                        }
                    }

                    Divider().background(HunterTheme.neonCyan.opacity(0.25))

                    HStack {
                        lifetimeMetric(label: "TOTAL XP", value: "\(profile?.totalXP ?? 0)")
                        Spacer()
                        lifetimeMetric(label: "WORKOUTS", value: "\(profile?.totalWorkouts ?? 0)")
                        Spacer()
                        lifetimeMetric(label: "TOTAL STEPS", value: "\(profile?.totalStepsRecorded ?? 0)")
                        Spacer()
                        lifetimeMetric(label: "STREAK", value: "\(profile?.currentStreak ?? 0)D")
                    }
                }

                VStack(alignment: .leading, spacing: 12) {
                    HUDSectionHeader(tag: "CORE PARAMETERS", title: "Hunter Attributes", accent: HunterTheme.electricBlue)

                    ForEach(attributeList) { attr in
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

                                if unspent > 0, let profile {
                                    Button {
                                        systemEngine.allocateStatPoint(code: attr.code, profile: profile, context: modelContext)
                                    } label: {
                                        Image(systemName: "plus.circle.fill")
                                            .font(.title2)
                                            .foregroundStyle(HunterTheme.amberAlert)
                                    }
                                }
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
