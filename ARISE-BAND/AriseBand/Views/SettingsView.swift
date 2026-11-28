import SwiftUI
import SwiftData

struct SettingsView: View {
    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject private var systemEngine: HunterSystemEngine
    @Query private var profiles: [HunterProfile]

    @State private var notifyMissions = true
    @State private var notifyWorkouts = true
    @State private var notifySteps = false
    @State private var notifyBedtime = true
    @State private var notifyStreak = true
    @State private var notifyLevelUp = true
    @State private var showResetAlert = false

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 18) {
                HUDSectionHeader(tag: "SYSTEM CONFIGURATION", title: "Settings & Privacy")

                if let profile = profiles.first {
                    HUDPanel(accent: HunterTheme.neonCyan) {
                        Text("PROGRESSION & TARGETS")
                            .font(.system(size: 11, weight: .bold, design: .monospaced))
                            .foregroundStyle(HunterTheme.neonCyan)

                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text("Daily Step Target")
                                    .foregroundStyle(HunterTheme.textPrimary)
                                Spacer()
                                Text("\(profile.dailyStepGoal) steps")
                                    .font(.system(size: 13, weight: .bold, design: .monospaced))
                                    .foregroundStyle(HunterTheme.neonCyan)
                            }
                            Slider(
                                value: Binding(
                                    get: { Double(profile.dailyStepGoal) },
                                    set: {
                                        profile.dailyStepGoal = Int($0)
                                        try? modelContext.save()
                                    }
                                ),
                                in: 3000...20000,
                                step: 500
                            )
                            .tint(HunterTheme.neonCyan)
                        }

                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text("XP Multiplier")
                                    .foregroundStyle(HunterTheme.textPrimary)
                                Spacer()
                                Text(String(format: "%.1fx", profile.xpMultiplier))
                                    .font(.system(size: 13, weight: .bold, design: .monospaced))
                                    .foregroundStyle(HunterTheme.amberAlert)
                            }
                            Slider(
                                value: Binding(
                                    get: { profile.xpMultiplier },
                                    set: {
                                        profile.xpMultiplier = $0
                                        try? modelContext.save()
                                    }
                                ),
                                in: 0.5...2.0,
                                step: 0.1
                            )
                            .tint(HunterTheme.amberAlert)
                        }
                    }
                }

                HUDPanel(accent: HunterTheme.electricBlue) {
                    Text("SYSTEM NOTIFICATIONS (STAGE 6)")
                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                        .foregroundStyle(HunterTheme.electricBlue)

                    Toggle("Daily Mission Reminders", isOn: $notifyMissions)
                    Toggle("Workout Reminders", isOn: $notifyWorkouts)
                    Toggle("Step Goal Reminders", isOn: $notifySteps)
                    Toggle("Bedtime Reminders", isOn: $notifyBedtime)
                    Toggle("Streak Protection Alerts", isOn: $notifyStreak)
                    Toggle("Level-Up & Quest Alerts", isOn: $notifyLevelUp)
                }
                .tint(HunterTheme.neonCyan)
                .font(.system(size: 14))
                .foregroundStyle(HunterTheme.textPrimary)

                HUDPanel(accent: HunterTheme.crimsonDanger) {
                    Text("DATA SOVEREIGNTY & PRIVACY")
                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                        .foregroundStyle(HunterTheme.crimsonDanger)

                    Text("• 100% local SwiftData storage. Zero accounts or cloud servers.\n• HealthKit and Bluetooth data stay strictly on your iPhone.")
                        .font(.system(size: 12))
                        .foregroundStyle(HunterTheme.textSecondary)

                    Button(role: .destructive) {
                        HapticEngine.tap()
                        showResetAlert = true
                    } label: {
                        Text("RESET ALL HUNTER DATA")
                            .font(.system(size: 12, weight: .bold, design: .monospaced))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 10)
                            .background(HunterTheme.crimsonDanger.opacity(0.2), in: RoundedRectangle(cornerRadius: 10))
                    }
                }
            }
            .padding(16)
        }
        .alert("Reset All Data?", isPresented: $showResetAlert) {
            Button("Cancel", role: .cancel) {}
            Button("Reset Everything", role: .destructive) {
                systemEngine.resetAllData(context: modelContext)
            }
        } message: {
            Text("This will permanently erase your level, XP, stat allocations, custom quests, and workout logs on this iPhone.")
        }
    }
}
