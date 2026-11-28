import SwiftUI
import SwiftData

struct DashboardView: View {
    var onNavigate: (AppDestination) -> Void

    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject private var systemEngine: HunterSystemEngine

    @Query private var profiles: [HunterProfile]
    @Query(sort: \QuestRecord.sortOrder) private var quests: [QuestRecord]

    private var profile: HunterProfile? { profiles.first }

    private var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE, MMM d, yyyy"
        return formatter.string(from: Date()).uppercased()
    }

    private var completedCount: Int {
        quests.filter { $0.isCompletedToday }.count
    }

    private var completionRatio: Double {
        guard !quests.isEmpty else { return 0 }
        return Double(completedCount) / Double(quests.count)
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

                Text("WELCOME BACK, \(profile?.hunterName ?? "HUNTER")")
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
        let currentLevel = profile?.level ?? 1
        let rank = systemEngine.rank(for: currentLevel)
        let xpProgress = profile.map { systemEngine.xpProgressInCurrentLevel(profile: $0) } ?? (0, 500, 0.0)

        return HUDPanel(accent: rank.badgeColor) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 8) {
                        Text(rank.rawValue)
                            .font(.system(size: 12, weight: .black, design: .monospaced))
                            .padding(.horizontal, 10)
                            .padding(.vertical, 4)
                            .background(rank.badgeColor.opacity(0.18), in: Capsule())
                            .overlay(Capsule().strokeBorder(rank.badgeColor, lineWidth: 1))
                            .foregroundStyle(rank.badgeColor)

                        Text(rank.title.uppercased())
                            .font(.system(size: 12, weight: .bold, design: .monospaced))
                            .foregroundStyle(HunterTheme.textSecondary)
                    }

                    HStack(alignment: .firstTextBaseline, spacing: 10) {
                        Text("LEVEL \(String(format: "%02d", currentLevel))")
                            .font(.system(size: 32, weight: .black, design: .rounded))
                            .foregroundStyle(HunterTheme.textPrimary)

                        if let unspent = profile?.unspentStatPoints, unspent > 0 {
                            Button {
                                onNavigate(.status)
                            } label: {
                                Text("+\(unspent) PTS")
                                    .font(.system(size: 11, weight: .black, design: .monospaced))
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 3)
                                    .background(HunterTheme.amberAlert, in: Capsule())
                                    .foregroundStyle(HunterTheme.voidBlack)
                            }
                        }
                    }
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
                    Text("XP PROGRESS TO LEVEL \(String(format: "%02d", currentLevel + 1))")
                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                        .foregroundStyle(HunterTheme.textSecondary)
                    Spacer()
                    Text("\(xpProgress.current) / \(xpProgress.required) XP")
                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                        .foregroundStyle(HunterTheme.neonCyan)
                }
                HUDProgressBar(progress: max(0.03, xpProgress.fraction), accent: HunterTheme.neonCyan, height: 9)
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
                CircularStatGauge(title: "Steps Today", valueText: "No data available", subtitle: "HealthKit in Stage 3", progress: nil, icon: "figure.walk", accent: HunterTheme.neonCyan)
                CircularStatGauge(title: "Distance", valueText: "No data available", subtitle: "Walking + Running", progress: nil, icon: "map.fill", accent: HunterTheme.electricBlue)
                CircularStatGauge(title: "Active Calories", valueText: "No data available", subtitle: "Burned today", progress: nil, icon: "flame.fill", accent: HunterTheme.amberAlert)
                CircularStatGauge(title: "Heart Rate", valueText: "No data available", subtitle: "Latest BPM reading", progress: nil, icon: "heart.fill", accent: HunterTheme.crimsonDanger)
                CircularStatGauge(title: "Sleep Duration", valueText: "No data available", subtitle: "Last sleep session", progress: nil, icon: "bed.double.fill", accent: HunterTheme.surgeViolet)
                CircularStatGauge(title: "Band Battery", valueText: "No data available", subtitle: "BLE in Stage 4", progress: nil, icon: "battery.50percent", accent: HunterTheme.emeraldPulse)
            }
        }
    }

    private var dailyMissionsCard: some View {
        HUDPanel(accent: HunterTheme.electricBlue) {
            HStack {
                HUDSectionHeader(tag: "SYSTEM DIRECTIVES", title: "Daily Quests (\(completedCount)/\(quests.count))", accent: HunterTheme.electricBlue)
                Button("ALL") {
                    onNavigate(.missions)
                }
                .font(.system(size: 11, weight: .bold, design: .monospaced))
                .foregroundStyle(HunterTheme.neonCyan)
            }

            VStack(spacing: 10) {
                ForEach(quests.prefix(4)) { quest in
                    Button {
                        if let profile {
                            systemEngine.toggleQuest(quest, profile: profile, context: modelContext)
                        }
                    } label: {
                        HStack(spacing: 12) {
                            Image(systemName: quest.isCompletedToday ? "checkmark.square.fill" : "square")
                                .font(.system(size: 20))
                                .foregroundStyle(quest.isCompletedToday ? HunterTheme.emeraldPulse : HunterTheme.neonCyan)

                            VStack(alignment: .leading, spacing: 2) {
                                Text(quest.title)
                                    .font(.system(size: 14, weight: .semibold))
                                    .strikethrough(quest.isCompletedToday)
                                    .foregroundStyle(quest.isCompletedToday ? HunterTheme.textMuted : HunterTheme.textPrimary)
                                Text("\(quest.targetLabel) • +1 \(quest.statCode)")
                                    .font(.system(size: 11, design: .monospaced))
                                    .foregroundStyle(HunterTheme.textSecondary)
                            }
                            Spacer()
                            Text("+\(quest.baseXP) XP")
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
            HUDSectionHeader(tag: "7-DAY CYCLE", title: "Streak & Progression Summary")

            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("ACTIVE STREAK: \(profile?.currentStreak ?? 0) DAYS")
                        .font(.system(size: 13, weight: .black, design: .monospaced))
                        .foregroundStyle(HunterTheme.emeraldPulse)
                    Text("Total XP: \(profile?.totalXP ?? 0) • Workouts Logged: \(profile?.totalWorkouts ?? 0)")
                        .font(.system(size: 12))
                        .foregroundStyle(HunterTheme.textSecondary)
                }
                Spacer()
                Image(systemName: "flame.fill")
                    .font(.title2)
                    .foregroundStyle(HunterTheme.amberAlert)
            }
        }
    }
}
