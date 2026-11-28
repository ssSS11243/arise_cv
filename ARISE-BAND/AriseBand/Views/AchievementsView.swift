import SwiftUI
import SwiftData

struct AchievementsView: View {
    @Query(sort: \AchievementRecord.xpBonus) private var achievements: [AchievementRecord]

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 16) {
                HUDSectionHeader(tag: "TITLES & MILESTONES", title: "Hunter Achievements", accent: HunterTheme.amberAlert)

                ForEach(achievements) { badge in
                    HUDPanel(accent: badge.isUnlocked ? HunterTheme.amberAlert : HunterTheme.textMuted, padding: 14) {
                        HStack(spacing: 14) {
                            Image(systemName: badge.isUnlocked ? "checkmark.seal.fill" : badge.icon)
                                .font(.title2)
                                .foregroundStyle(badge.isUnlocked ? HunterTheme.amberAlert : HunterTheme.textMuted)
                                .frame(width: 36)

                            VStack(alignment: .leading, spacing: 3) {
                                Text(badge.title)
                                    .font(.system(size: 15, weight: .bold))
                                    .foregroundStyle(HunterTheme.textPrimary)
                                Text(badge.requirementText)
                                    .font(.system(size: 12))
                                    .foregroundStyle(HunterTheme.textSecondary)
                            }
                            Spacer()
                            Text(badge.isUnlocked ? "UNLOCKED" : "+\(badge.xpBonus) XP")
                                .font(.system(size: 11, weight: .bold, design: .monospaced))
                                .foregroundStyle(badge.isUnlocked ? HunterTheme.emeraldPulse : HunterTheme.amberAlert)
                        }
                    }
                }
            }
            .padding(16)
        }
    }
}
