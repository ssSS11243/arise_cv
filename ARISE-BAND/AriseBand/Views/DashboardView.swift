import SwiftUI

struct DashboardView: View {
    var onNavigate: (AppDestination) -> Void
    
    @State private var dailyQuests: [DailyQuestItem] = [
        DailyQuestItem(title: "Reach 8,000 Steps", category: "ENDURANCE", targetLabel: "0 / 8,000 steps", xpReward: 120, statBoost: "+1 END", difficulty: "NORMAL", isCompleted: false),
        DailyQuestItem(title: "Bodyweight Conditioning", category: "STRENGTH", targetLabel: "3 sets required", xpReward: 150, statBoost: "+1 STR", difficulty: "HARD", isCompleted: false),
        DailyQuestItem(title: "Hydration Protocol (2.5L)", category: "VITALITY", targetLabel: "0 / 2,500 ml", xpReward: 60, statBoost: "+1 VIT", difficulty: "EASY", isCompleted: false),
        DailyQuestItem(title: "Focused Study / Reading (20m)", category: "WISDOM", targetLabel: "0 / 20 min", xpReward: 80, statBoost: "+1 WIS", difficulty: "NORMAL", isCompleted: false)
    ]
    
    private var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE, MMM d, yyyy"
        return formatter.string(from: Date()).uppercased()
    }
    
    private var completedCount: Int {
        dailyQuests.filter(\.isCompleted).count
    }
    
    private var completionRatio: Double {
        guard !dailyQuests.isEmpty else { return 0 }
        return Double(completedCount) / Double(dailyQuests.count)
    }
    
    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(spacing: 18) {
                    headerBanner
                    hunterIdentityCard
                    smartbandStatusStrip
                    biometricsSection
                    dailyMissionsCard
                    weeklySummaryCard
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, 24)
            }
            .background(Color.clear)
            .toolbar(.hidden, for: .navigationBar)
        }
    }
    
    private var headerBanner: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 4) {
                Text(formattedDate)
                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                    .foregroundStyle(HunterTheme.neonCyan)
                    .tracking(1.3)
                
                Text("WELCOME BACK, HUNTER")
                    .font(.system(size: 22, weight: .heavy, design: .rounded))
                    .foregroundStyle(HunterTheme.textPrimary)
            }
            Spacer()
            Button {
                HapticEngine.tap()
                onNavigate(.settings)
            } label: {
                Image(systemName: "gearshape.fill")
                    .font(.system(size: 18))
                    .foregroundStyle(HunterTheme.neonCyan)
                    .padding(10)
                    .background(HunterTheme.panelElevated, in: Circle())
                    .overlay(Circle().strokeBorder(HunterTheme.neonCyan.opacity(0.4), lineWidth: 1))
            }
        }
    }
    
    private var hunterIdentityCard: some View {
        HUDPanel(accent: HunterTheme.neonCyan) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 8) {
                        Text(HunterRank.e.rawValue)
                            .font(.system(size: 12, weight: .black, design: .monospaced))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            .background(HunterTheme.neonCyan.opacity(0.18), in: Capsule())
                            .overlay(Capsule().strokeBorder(HunterTheme.neonCyan, lineWidth: 1))
                            .foregroundStyle(HunterTheme.neonCyan)
                        
                        Text(HunterRank.e.title.uppercased())
                            .font(.system(size: 12, weight: .bold, design: .monospaced))
                            .foregroundStyle(HunterTheme.textSecondary)
                    }
                    
                    Text("LEVEL 01")
                        .font(.system(size: 32, weight: .black, design: .rounded))
                        .foregroundStyle(HunterTheme.textPrimary)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text("DAILY SYNC")
                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                        .foregroundStyle(HunterTheme.textSecondary)
                    Text("\(Int(completionRatio * 100))%")
                        .font(.system(size: 26, weight: .black, design: .monospaced))
                        .foregroundStyle(HunterTheme.emeraldPulse)
                }
            }
            
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text("XP PROGRESS TO LEVEL 02")
                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                        .foregroundStyle(HunterTheme.textSecondary)
                    Spacer()
                    Text("0 / 500 XP")
                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                        .foregroundStyle(HunterTheme.neonCyan)
                }
                HUDProgressBar(progress: 0.04, accent: HunterTheme.neonCyan, height: 9)
            }
        }
    }
    
    private var smartbandStatusStrip: some View {
        Button {
            HapticEngine.tap()
            onNavigate(.smartband)
        } label: {
            HUDPanel(accent: HunterTheme.amberAlert, padding: 12) {
                HStack(spacing: 12) {
                    Circle()
                        .fill(HunterTheme.amberAlert)
                        .frame(width: 10, height: 10)
                        .shadow(color: HunterTheme.amberAlert, radius: 5)
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text("SMARTBAND: NOT PAIRED")
                            .font(.system(size: 12, weight: .bold, design: .monospaced))
                            .foregroundStyle(HunterTheme.textPrimary)
                        Text("Tap to scan BLE devices • Battery: No data available")
                            .font(.system(size: 11))
                            .foregroundStyle(HunterTheme.textSecondary)
                    }
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.caption.bold())
                        .foregroundStyle(HunterTheme.amberAlert)
                }
            }
        }
    }
    
    private var biometricsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HUDSectionHeader(tag: "TELEMETRY FEED", title: "Live Biometrics & Activity")
            
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                CircularStatGauge(
                    title: "Steps Today",
                    valueText: "No data available",
                    subtitle: "Connect HealthKit / Band",
                    progress: nil,
                    icon: "figure.walk",
                    accent: HunterTheme.neonCyan
                )
                
                CircularStatGauge(
                    title: "Distance",
                    valueText: "No data available",
                    subtitle: "Walking + Running",
                    progress: nil,
                    icon: "map.fill",
                    accent: HunterTheme.electricBlue
                )
                
                CircularStatGauge(
                    title: "Active Calories",
                    valueText: "No data available",
                    subtitle: "Burned today",
                    progress: nil,
                    icon: "flame.fill",
                    accent: HunterTheme.amberAlert
                )
                
                CircularStatGauge(
                    title: "Heart Rate",
                    valueText: "No data available",
                    subtitle: "Latest BPM reading",
                    progress: nil,
                    icon: "heart.fill",
                    accent: HunterTheme.crimsonDanger
                )
                
                CircularStatGauge(
                    title: "Sleep Duration",
                    valueText: "No data available",
                    subtitle: "Last sleep session",
                    progress: nil,
                    icon: "bed.double.fill",
                    accent: HunterTheme.surgeViolet
                )
                
                CircularStatGauge(
                    title: "Band Battery",
                    valueText: "No data available",
                    subtitle: "BLE Battery Service",
                    progress: nil,
                    icon: "battery.50percent",
                    accent: HunterTheme.emeraldPulse
                )
            }
        }
    }
    
    private var dailyMissionsCard: some View {
        HUDPanel(accent: HunterTheme.electricBlue) {
            HStack {
                HUDSectionHeader(tag: "SYSTEM DIRECTIVES", title: "Daily Quests (\(completedCount)/\(dailyQuests.count))", accent: HunterTheme.electricBlue)
                Button("ALL") {
                    onNavigate(.missions)
                }
                .font(.system(size: 11, weight: .bold, design: .monospaced))
                .foregroundStyle(HunterTheme.neonCyan)
            }
            
            VStack(spacing: 10) {
                ForEach($dailyQuests) { $quest in
                    Button {
                        HapticEngine.systemAlert()
                        withAnimation(.spring(response: 0.28)) {
                            quest.isCompleted.toggle()
                        }
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: quest.isCompleted ? "checkmark.square.fill" : "square")
                                .font(.system(size: 20))
                                .foregroundStyle(quest.isCompleted ? HunterTheme.emeraldPulse : HunterTheme.neonCyan)
                            
                            VStack(alignment: .leading, spacing: 2) {
                                Text(quest.title)
                                    .font(.system(size: 14, weight: .semibold))
                                    .strikethrough(quest.isCompleted)
                                    .foregroundStyle(quest.isCompleted ? HunterTheme.textMuted : HunterTheme.textPrimary)
                                Text("\(quest.targetLabel) • \(quest.statBoost)")
                                    .font(.system(size: 11, design: .monospaced))
                                    .foregroundStyle(HunterTheme.textSecondary)
                            }
                            Spacer()
                            Text("+\(quest.xpReward) XP")
                                .font(.system(size: 11, weight: .bold, design: .monospaced))
                                .foregroundStyle(HunterTheme.neonCyan)
                        }
                        .padding(10)
                        .background(HunterTheme.voidBlack.opacity(0.55), in: RoundedRectangle(cornerRadius: 10))
                    }
                }
            }
        }
    }
    
    private var weeklySummaryCard: some View {
        HUDPanel(accent: HunterTheme.neonCyan) {
            HUDSectionHeader(tag: "7-DAY CYCLE", title: "Weekly Activity Summary")
            
            let days = ["MON", "TUE", "WED", "THU", "FRI", "SAT", "SUN"]
            HStack(alignment: .bottom, spacing: 10) {
                ForEach(days, id: \.self) { day in
                    VStack(spacing: 6) {
                        RoundedRectangle(cornerRadius: 6)
                            .fill(HunterTheme.neonCyan.opacity(0.16))
                            .frame(height: 54)
                            .overlay(
                                RoundedRectangle(cornerRadius: 6)
                                    .strokeBorder(HunterTheme.neonCyan.opacity(0.3), lineWidth: 1)
                            )
                        Text(day)
                            .font(.system(size: 10, weight: .bold, design: .monospaced))
                            .foregroundStyle(HunterTheme.textMuted)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            Text("Awaiting HealthKit or Smartband synchronization to populate weekly bars.")
                .font(.system(size: 11))
                .foregroundStyle(HunterTheme.textMuted)
        }
    }
}
