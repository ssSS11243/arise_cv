import SwiftUI

struct StatisticsView: View {
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 18) {
                HUDSectionHeader(tag: "ANALYTICS ARCHIVE", title: "Hunter Statistics")
                
                HUDPanel(accent: HunterTheme.neonCyan) {
                    Text("NO HISTORICAL DATA RECORDED YET")
                        .font(.system(size: 12, weight: .bold, design: .monospaced))
                        .foregroundStyle(HunterTheme.neonCyan)
                    Text("Complete daily quests, log bodyweight workouts, or authorize Apple Health in Stage 3 to populate step trends, XP velocity, and workout volume charts.")
                        .font(.system(size: 13))
                        .foregroundStyle(HunterTheme.textSecondary)
                }
            }
            .padding(16)
        }
    }
}
