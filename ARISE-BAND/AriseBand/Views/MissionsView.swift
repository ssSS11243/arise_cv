import SwiftUI

struct MissionsView: View {
    @State private var quests: [DailyQuestItem] = [
        DailyQuestItem(title: "Reach Step Target", category: "ENDURANCE", targetLabel: "8,000 steps", xpReward: 120, statBoost: "+1 END", difficulty: "NORMAL", isCompleted: false),
        DailyQuestItem(title: "Complete a Bodyweight Workout", category: "STRENGTH", targetLabel: "1 full session", xpReward: 150, statBoost: "+1 STR", difficulty: "HARD", isCompleted: false),
        DailyQuestItem(title: "Full-Body Mobility & Stretch", category: "AGILITY", targetLabel: "10 minutes", xpReward: 60, statBoost: "+1 AGI", difficulty: "EASY", isCompleted: false),
        DailyQuestItem(title: "Brisk Outdoor Walk", category: "ENDURANCE", targetLabel: "30 minutes", xpReward: 90, statBoost: "+1 END", difficulty: "NORMAL", isCompleted: false),
        DailyQuestItem(title: "Sufficient Recovery Sleep", category: "VITALITY", targetLabel: "7.5 hours", xpReward: 100, statBoost: "+1 VIT", difficulty: "NORMAL", isCompleted: false),
        DailyQuestItem(title: "Hydration Target", category: "VITALITY", targetLabel: "2.5 Liters", xpReward: 50, statBoost: "+1 VIT", difficulty: "EASY", isCompleted: false),
        DailyQuestItem(title: "Focused Reading / Study", category: "WISDOM", targetLabel: "20 minutes", xpReward: 80, statBoost: "+1 WIS", difficulty: "NORMAL", isCompleted: false)
    ]
    
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 16) {
                HUDSectionHeader(tag: "DAILY & WEEKLY DIRECTIVES", title: "Quest Log")
                
                HUDPanel(accent: HunterTheme.neonCyan) {
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("MIDNIGHT RESET PROTOCOL")
                                .font(.system(size: 11, weight: .bold, design: .monospaced))
                                .foregroundStyle(HunterTheme.neonCyan)
                            Text("Quests reset at 00:00 local time. History is preserved.")
                                .font(.system(size: 12))
                                .foregroundStyle(HunterTheme.textSecondary)
                        }
                        Spacer()
                        Image(systemName: "clock.arrow.2.circlepath")
                            .font(.title2)
                            .foregroundStyle(HunterTheme.neonCyan)
                    }
                }
                
                ForEach($quests) { $quest in
                    HUDPanel(accent: quest.isCompleted ? HunterTheme.emeraldPulse : HunterTheme.electricBlue, padding: 14) {
                        HStack(spacing: 12) {
                            Button {
                                HapticEngine.systemAlert()
                                withAnimation { quest.isCompleted.toggle() }
                            } label: {
                                Image(systemName: quest.isCompleted ? "checkmark.circle.fill" : "circle")
                                    .font(.title2)
                                    .foregroundStyle(quest.isCompleted ? HunterTheme.emeraldPulse : HunterTheme.neonCyan)
                            }
                            
                            VStack(alignment: .leading, spacing: 4) {
                                HStack {
                                    Text(quest.difficulty)
                                        .font(.system(size: 9, weight: .black, design: .monospaced))
                                        .padding(.horizontal, 6)
                                        .padding(.vertical, 2)
                                        .background(HunterTheme.neonCyan.opacity(0.15), in: Capsule())
                                        .foregroundStyle(HunterTheme.neonCyan)
                                    
                                    Text(quest.statBoost)
                                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                                        .foregroundStyle(HunterTheme.emeraldPulse)
                                }
                                
                                Text(quest.title)
                                    .font(.system(size: 15, weight: .bold))
                                    .foregroundStyle(HunterTheme.textPrimary)
                                
                                Text("Target: \(quest.targetLabel)")
                                    .font(.system(size: 12))
                                    .foregroundStyle(HunterTheme.textSecondary)
                            }
                            Spacer()
                            Text("+\(quest.xpReward) XP")
                                .font(.system(size: 13, weight: .black, design: .monospaced))
                                .foregroundStyle(HunterTheme.amberAlert)
                        }
                    }
                }
            }
            .padding(16)
        }
    }
}
