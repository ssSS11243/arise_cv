import SwiftUI
import SwiftData

struct StatisticsView: View {
    @Query private var profiles: [HunterProfile]
    @Query private var workoutLogs: [WorkoutLogEntry]
    @Query private var questHistory: [QuestHistoryEntry]

    var body: some View {
        let profile = profiles.first
        ScrollView(showsIndicators: false) {
            VStack(spacing: 18) {
                HUDSectionHeader(tag: "ANALYTICS ARCHIVE", title: "Hunter Statistics")
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                    statBox("TOTAL XP", "\(profile?.totalXP ?? 0)", HunterTheme.neonCyan)
                    statBox("QUESTS CLEARED", "\(questHistory.count)", HunterTheme.emeraldPulse)
                    statBox("WORKOUT SESSIONS", "\(workoutLogs.count)", HunterTheme.crimsonDanger)
                    statBox("CURRENT STREAK", "\(profile?.currentStreak ?? 0) DAYS", HunterTheme.amberAlert)
                }
            }
            .padding(16)
        }
    }

    private func statBox(_ title: String, _ value: String, _ color: Color) -> some View {
        HUDPanel(accent: color) {
            Text(title).font(.system(size: 10, weight: .bold, design: .monospaced)).foregroundStyle(HunterTheme.textSecondary)
            Text(value).font(.system(size: 26, weight: .black, design: .monospaced)).foregroundStyle(color)
        }
    }
}
