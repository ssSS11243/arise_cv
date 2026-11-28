import SwiftUI

struct AchievementsView: View {
    private let badges: [AchievementBadge] = [
        AchievementBadge(title: "First Awakening", requirement: "Initialize ARISE BAND & complete first quest", xpBonus: 100, icon: "sparkles", isUnlocked: false),
        AchievementBadge(title: "Iron Discipline", requirement: "Maintain a 7-day daily quest streak", xpBonus: 300, icon: "flame.fill", isUnlocked: false),
        AchievementBadge(title: "10K Strider", requirement: "Record 10,000 verified steps in a single day", xpBonus: 250, icon: "figure.run", isUnlocked: false),
        AchievementBadge(title: "Neural Link", requirement: "Pair and read live telemetry from your smartband", xpBonus: 200, icon: "antenna.radiowaves.left.and.right", isUnlocked: false)
    ]
    
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 16) {
                HUDSectionHeader(tag: "TITLES & MILESTONES", title: "Hunter Achievements", accent: HunterTheme.amberAlert)
                
                ForEach(badges) { badge in
                    HUDPanel(accent: badge.isUnlocked ? HunterTheme.amberAlert : HunterTheme.textMuted, padding: 14) {
                        HStack(spacing: 14) {
                            Image(systemName: badge.icon)
                                .font(.title2)
                                .foregroundStyle(badge.isUnlocked ? HunterTheme.amberAlert : HunterTheme.textMuted)
                                .frame(width: 36)
                            
                            VStack(alignment: .leading, spacing: 3) {
                                Text(badge.title)
                                    .font(.system(size: 15, weight: .bold))
                                    .foregroundStyle(HunterTheme.textPrimary)
                                Text(badge.requirement)
                                    .font(.system(size: 12))
                                    .foregroundStyle(HunterTheme.textSecondary)
                            }
                            Spacer()
                            Text("+\(badge.xpBonus) XP")
                                .font(.system(size: 11, weight: .bold, design: .monospaced))
                                .foregroundStyle(HunterTheme.amberAlert)
                        }
                    }
                }
            }
            .padding(16)
        }
    }
}
