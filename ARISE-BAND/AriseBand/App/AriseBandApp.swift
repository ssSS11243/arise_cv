import SwiftUI
import SwiftData

@main
struct AriseBandApp: App {
    @StateObject private var systemEngine = HunterSystemEngine()

    var body: some Scene {
        WindowGroup {
            MainTabView()
                .environmentObject(systemEngine)
                .preferredColorScheme(.dark)
        }
        .modelContainer(for: [
            HunterProfile.self,
            QuestRecord.self,
            QuestHistoryEntry.self,
            WorkoutLogEntry.self,
            AchievementRecord.self
        ])
    }
}
