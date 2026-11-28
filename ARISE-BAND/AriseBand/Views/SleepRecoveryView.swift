import SwiftUI

struct SleepRecoveryView: View {
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 18) {
                HUDSectionHeader(tag: "VITALS RESTORATION", title: "Sleep & Recovery", accent: HunterTheme.surgeViolet)
                
                CircularStatGauge(
                    title: "Last Night Sleep Duration",
                    valueText: "No data available",
                    subtitle: "Target Goal: 7h 30m • Sync via HealthKit or Band",
                    progress: nil,
                    icon: "moon.zzz.fill",
                    accent: HunterTheme.surgeViolet
                )
                
                HUDPanel(accent: HunterTheme.surgeViolet) {
                    HUDSectionHeader(tag: "CONSISTENCY & RECOVERY", title: "Recovery Telemetry", accent: HunterTheme.surgeViolet)
                    
                    Text("Sleep duration, bedtime consistency, and sleep history will appear here once Apple Health Sleep Analysis or your smartband's sleep protocol is connected.")
                        .font(.system(size: 13))
                        .foregroundStyle(HunterTheme.textSecondary)
                    
                    Text("Note: ARISE BAND displays factual sleep duration and consistency metrics without fabricating clinical or medical readiness scores.")
                        .font(.system(size: 11))
                        .foregroundStyle(HunterTheme.textMuted)
                }
            }
            .padding(16)
        }
    }
}
