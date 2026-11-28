import SwiftUI

struct SettingsView: View {
    @State private var dailyStepGoal: Double = 8000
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
                
                // Targets & XP
                HUDPanel(accent: HunterTheme.neonCyan) {
                    Text("DAILY TARGETS")
                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                        .foregroundStyle(HunterTheme.neonCyan)
                    
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Text("Daily Step Target")
                                .foregroundStyle(HunterTheme.textPrimary)
                            Spacer()
                            Text("\(Int(dailyStepGoal)) steps")
                                .font(.system(size: 13, weight: .bold, design: .monospaced))
                                .foregroundStyle(HunterTheme.neonCyan)
                        }
                        Slider(value: $dailyStepGoal, in: 3000...20000, step: 500)
                            .tint(HunterTheme.neonCyan)
                    }
                }
                
                // Notification Toggles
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
                
                // Privacy & Data Reset
                HUDPanel(accent: HunterTheme.crimsonDanger) {
                    Text("DATA SOVEREIGNTY & PRIVACY")
                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                        .foregroundStyle(HunterTheme.crimsonDanger)
                    
                    Text("• 100% local on-device storage. Zero accounts, cloud uploads, or tracking.\n• HealthKit and Bluetooth data never leave your iPhone.")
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
            Button("Reset", role: .destructive) {}
        } message: {
            Text("This will clear your local level, XP, quests, and workout logs once persistence is active in Stage 2.")
        }
    }
}
