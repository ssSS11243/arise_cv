import SwiftUI

struct MainTabView: View {
    @State private var selectedDestination: AppDestination = .dashboard
    @State private var showSystemDrawer = false
    
    private let primaryTabs: [AppDestination] = [
        .dashboard, .status, .missions, .workouts, .smartband
    ]
    
    var body: some View {
        ZStack(alignment: .bottom) {
            HunterTheme.voidBlack.ignoresSafeArea()
            
            // Ambient HUD Grid Background
            HUDGridBackground()
                .ignoresSafeArea()
            
            // Active Screen
            Group {
                switch selectedDestination {
                case .dashboard:
                    DashboardView(onNavigate: { selectedDestination = $0 })
                case .status:
                    HunterStatusView()
                case .smartband:
                    SmartbandView()
                case .missions:
                    MissionsView()
                case .workouts:
                    WorkoutsView()
                case .sleep:
                    SleepRecoveryView()
                case .statistics:
                    StatisticsView()
                case .achievements:
                    AchievementsView()
                case .settings:
                    SettingsView()
                }
            }
            .padding(.bottom, 76)
            
            // Futuristic Bottom Navigation Bar
            bottomNavigationBar
        }
        .sheet(isPresented: $showSystemDrawer) {
            SystemModuleDrawer(
                selected: $selectedDestination,
                isPresented: $showSystemDrawer
            )
            .presentationDetents([.medium])
            .presentationDragIndicator(.visible)
        }
    }
    
    private var bottomNavigationBar: some View {
        HStack(spacing: 4) {
            ForEach(primaryTabs) { tab in
                Button {
                    HapticEngine.tap()
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.78)) {
                        selectedDestination = tab
                    }
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: tab.icon)
                            .font(.system(size: 17, weight: .semibold))
                        Text(shortLabel(for: tab))
                            .font(.system(size: 10, weight: .bold, design: .monospaced))
                    }
                    .foregroundStyle(selectedDestination == tab ? HunterTheme.neonCyan : HunterTheme.textMuted)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .background(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(selectedDestination == tab ? HunterTheme.neonCyan.opacity(0.14) : Color.clear)
                    )
                }
            }
            
            // More Modules Button (Sleep, Stats, Achievements, Settings)
            Button {
                HapticEngine.tap()
                showSystemDrawer = true
            } label: {
                VStack(spacing: 4) {
                    Image(systemName: "square.grid.2x2.fill")
                        .font(.system(size: 17, weight: .semibold))
                    Text("MORE")
                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                }
                .foregroundStyle(!selectedDestination.primaryDockTab ? HunterTheme.neonCyan : HunterTheme.textMuted)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
                .background(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(!selectedDestination.primaryDockTab ? HunterTheme.neonCyan.opacity(0.14) : Color.clear)
                )
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(HunterTheme.panelDark.opacity(0.96))
                .overlay(
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .strokeBorder(HunterTheme.neonCyan.opacity(0.35), lineWidth: 1)
                )
                .shadow(color: HunterTheme.neonCyan.opacity(0.18), radius: 16, y: 4)
        )
        .padding(.horizontal, 12)
        .padding(.bottom, 6)
    }
    
    private func shortLabel(for destination: AppDestination) -> String {
        switch destination {
        case .dashboard: return "HOME"
        case .status: return "STATUS"
        case .missions: return "QUESTS"
        case .workouts: return "TRAIN"
        case .smartband: return "BAND"
        default: return destination.rawValue.uppercased()
        }
    }
}

struct SystemModuleDrawer: View {
    @Binding var selected: AppDestination
    @Binding var isPresented: Bool
    
    private let secondaryModules: [AppDestination] = [
        .sleep, .statistics, .achievements, .settings
    ]
    
    var body: some View {
        ZStack {
            HunterTheme.voidBlack.ignoresSafeArea()
            
            VStack(alignment: .leading, spacing: 18) {
                HUDSectionHeader(tag: "SYSTEM MODULES", title: "Additional Hunter Interfaces")
                
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                    ForEach(secondaryModules) { module in
                        Button {
                            HapticEngine.tap()
                            selected = module
                            isPresented = false
                        } label: {
                            HUDPanel(accent: selected == module ? HunterTheme.neonCyan : HunterTheme.electricBlue) {
                                HStack {
                                    Image(systemName: module.icon)
                                        .font(.title2)
                                        .foregroundStyle(HunterTheme.neonCyan)
                                    Spacer()
                                }
                                Text(module.rawValue)
                                    .font(.system(size: 15, weight: .bold, design: .rounded))
                                    .foregroundStyle(HunterTheme.textPrimary)
                            }
                        }
                    }
                }
                Spacer()
            }
            .padding(20)
        }
    }
}

struct HUDGridBackground: View {
    var body: some View {
        Canvas { context, size in
            let spacing: CGFloat = 34
            var path = Path()
            for x in stride(from: 0, through: size.width, by: spacing) {
                path.move(to: CGPoint(x: x, y: 0))
                path.addLine(to: CGPoint(x: x, y: size.height))
            }
            for y in stride(from: 0, through: size.height, by: spacing) {
                path.move(to: CGPoint(x: 0, y: y))
                path.addLine(to: CGPoint(x: size.width, y: y))
            }
            context.stroke(path, with: .color(HunterTheme.neonCyan.opacity(0.035)), lineWidth: 0.5)
        }
    }
}
