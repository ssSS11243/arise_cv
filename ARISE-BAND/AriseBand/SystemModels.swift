import Foundation
import SwiftUI

enum AppDestination: String, CaseIterable, Identifiable {
    case dashboard = "Dashboard"
    case status = "Hunter Status"
    case smartband = "Smartband"
    case missions = "Missions"
    case workouts = "Workouts"
    case sleep = "Sleep & Recovery"
    case statistics = "Statistics"
    case achievements = "Achievements"
    case settings = "Settings"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .dashboard: return "gauge.with.dots.needle.33percent"
        case .status: return "person.crop.square.filled.and.at.rectangle"
        case .smartband: return "applewatch.radiowaves.left.and.right"
        case .missions: return "checklist"
        case .workouts: return "figure.strengthtraining.traditional"
        case .sleep: return "moon.stars.fill"
        case .statistics: return "chart.xyaxis.line"
        case .achievements: return "trophy.fill"
        case .settings: return "slider.horizontal.3"
        }
    }

    var primaryDockTab: Bool {
        switch self {
        case .dashboard, .status, .missions, .workouts, .smartband:
            return true
        default:
            return false
        }
    }
}

enum HunterRank: String, CaseIterable {
    case e = "E-RANK"
    case d = "D-RANK"
    case c = "C-RANK"
    case b = "B-RANK"
    case a = "A-RANK"
    case s = "S-RANK"

    var title: String {
        switch self {
        case .e: return "Awakened Initiate"
        case .d: return "Iron Vanguard"
        case .c: return "Shadow Tracker"
        case .b: return "Cybernetic Warden"
        case .a: return "Apex Commander"
        case .s: return "Sovereign Monarch"
        }
    }

    var badgeColor: Color {
        switch self {
        case .e: return HunterTheme.textSecondary
        case .d: return HunterTheme.emeraldPulse
        case .c: return HunterTheme.neonCyan
        case .b: return HunterTheme.electricBlue
        case .a: return HunterTheme.surgeViolet
        case .s: return HunterTheme.amberAlert
        }
    }
}

struct HunterAttribute: Identifiable {
    let id = UUID()
    let code: String
    let name: String
    let description: String
    var value: Int
    let icon: String
    let color: Color
}

struct DailyQuestItem: Identifiable {
    let id = UUID()
    let title: String
    let category: String
    let targetLabel: String
    let xpReward: Int
    let statBoost: String
    let difficulty: String
    var isCompleted: Bool
}

struct BodyweightExercise: Identifiable {
    let id = UUID()
    let name: String
    let targetMuscle: String
    let defaultReps: String
    let xpPerSet: Int
    let primaryStat: String
    let requiresEquipment: Bool
}

struct AchievementBadge: Identifiable {
    let id = UUID()
    let title: String
    let requirement: String
    let xpBonus: Int
    let icon: String
    var isUnlocked: Bool
}
