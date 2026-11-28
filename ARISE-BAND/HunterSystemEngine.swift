import Foundation
import SwiftData
import SwiftUI
import Combine

@MainActor
final class HunterSystemEngine: ObservableObject {
    @Published var activeBannerTitle: String?
    @Published var activeBannerSubtitle: String?
    @Published var isLevelUpBanner: Bool = false

    func bootstrapIfNeeded(context: ModelContext) {
        let profileDescriptor = FetchDescriptor<HunterProfile>()
        let existingProfiles = (try? context.fetch(profileDescriptor)) ?? []
        let profile: HunterProfile
        if let first = existingProfiles.first {
            profile = first
        } else {
            let newProfile = HunterProfile(lastQuestResetDay: Self.dayKey(for: Date()))
            context.insert(newProfile)
            profile = newProfile
        }

        let questDescriptor = FetchDescriptor<QuestRecord>()
        if ((try? context.fetch(questDescriptor)) ?? []).isEmpty {
            seedDefaultQuests(context: context)
        }

        let achievementDescriptor = FetchDescriptor<AchievementRecord>()
        if ((try? context.fetch(achievementDescriptor)) ?? []).isEmpty {
            seedDefaultAchievements(context: context)
        }

        performMidnightResetIfNeeded(profile: profile, context: context)
        try? context.save()
    }

    func performMidnightResetIfNeeded(profile: HunterProfile, context: ModelContext) {
        let todayKey = Self.dayKey(for: Date())
        guard profile.lastQuestResetDay != todayKey else { return }

        if let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: Date()) {
            let yesterdayKey = Self.dayKey(for: yesterday)
            if profile.lastStreakCreditDay != yesterdayKey && profile.lastStreakCreditDay != todayKey {
                profile.currentStreak = 0
            }
        }

        let quests = (try? context.fetch(FetchDescriptor<QuestRecord>())) ?? []
        for quest in quests {
            quest.isCompletedToday = false
        }
        profile.lastQuestResetDay = todayKey
        try? context.save()
    }

    func toggleQuest(_ quest: QuestRecord, profile: HunterProfile, context: ModelContext) {
        performMidnightResetIfNeeded(profile: profile, context: context)

        if quest.isCompletedToday {
            quest.isCompletedToday = false
            try? context.save()
            return
        }

        quest.isCompletedToday = true
        let earnedXP = max(10, Int((Double(quest.baseXP) * profile.xpMultiplier).rounded()))
        incrementStat(code: quest.statCode, amount: 1, profile: profile)
        grantXP(earnedXP, reason: "Quest Cleared: \(quest.title)", profile: profile, context: context)

        let history = QuestHistoryEntry(
            questTitle: quest.title,
            xpAwarded: earnedXP,
            statCode: quest.statCode
        )
        context.insert(history)

        let allQuests = (try? context.fetch(FetchDescriptor<QuestRecord>())) ?? []
        let todayKey = Self.dayKey(for: Date())
        if !allQuests.isEmpty && allQuests.allSatisfy({ $0.isCompletedToday }) && profile.lastStreakCreditDay != todayKey {
            profile.currentStreak += 1
            profile.lastStreakCreditDay = todayKey
            let streakBonus = 50 * min(profile.currentStreak, 10)
            grantXP(streakBonus, reason: "Daily Sweep Streak Bonus (\(profile.currentStreak)d)", profile: profile, context: context)
        }

        evaluateAchievements(profile: profile, context: context)
        try? context.save()
    }

    func addCustomQuest(
        title: String,
        category: String,
        targetLabel: String,
        baseXP: Int,
        statCode: String,
        difficulty: String,
        context: ModelContext
    ) {
        let count = ((try? context.fetch(FetchDescriptor<QuestRecord>())) ?? []).count
        let newQuest = QuestRecord(
            title: title,
            category: category,
            targetLabel: targetLabel,
            baseXP: baseXP,
            statCode: statCode,
            difficulty: difficulty,
            sortOrder: count
        )
        context.insert(newQuest)
        try? context.save()
    }

    func logWorkout(
        exerciseName: String,
        sets: Int,
        repsPerSet: Int,
        durationSeconds: Int,
        xpPerSet: Int,
        primaryStat: String,
        profile: HunterProfile,
        context: ModelContext
    ) {
        let rawXP = max(15, sets * xpPerSet)
        let earnedXP = max(15, Int((Double(rawXP) * profile.xpMultiplier).rounded()))

        profile.totalWorkouts += 1
        incrementStat(code: primaryStat, amount: 1, profile: profile)

        let entry = WorkoutLogEntry(
            exerciseName: exerciseName,
            setsCompleted: sets,
            repsPerSet: repsPerSet,
            durationSeconds: durationSeconds,
            xpEarned: earnedXP,
            primaryStat: primaryStat
        )
        context.insert(entry)

        grantXP(earnedXP, reason: "Workout Logged: \(exerciseName) (\(sets) sets)", profile: profile, context: context)
        evaluateAchievements(profile: profile, context: context)
        try? context.save()
    }

    func allocateStatPoint(code: String, profile: HunterProfile, context: ModelContext) {
        guard profile.unspentStatPoints > 0 else { return }
        profile.unspentStatPoints -= 1
        incrementStat(code: code, amount: 1, profile: profile)
        HapticEngine.tap()
        try? context.save()
    }

    func grantXP(_ amount: Int, reason: String, profile: HunterProfile, context: ModelContext) {
        let oldLevel = profile.level
        profile.totalXP += amount

        var computedLevel = 1
        var remainingXP = profile.totalXP
        while remainingXP >= xpRequiredForLevel(computedLevel) {
            remainingXP -= xpRequiredForLevel(computedLevel)
            computedLevel += 1
        }

        if computedLevel > oldLevel {
            let gainedLevels = computedLevel - oldLevel
            profile.level = computedLevel
            profile.unspentStatPoints += gainedLevels * 3
            HapticEngine.systemAlert()
            showBanner(
                title: "LEVEL UP! LEVEL \(String(format: "%02d", computedLevel))",
                subtitle: "+\(gainedLevels * 3) Stat Points • Rank: \(rank(for: computedLevel).rawValue)",
                isLevelUp: true
            )
        } else {
            HapticEngine.systemAlert()
            showBanner(
                title: "+\(amount) XP ACQUIRED",
                subtitle: reason,
                isLevelUp: false
            )
        }
        try? context.save()
    }

    func xpProgressInCurrentLevel(profile: HunterProfile) -> (current: Int, required: Int, fraction: Double) {
        var remaining = profile.totalXP
        var lvl = 1
        while remaining >= xpRequiredForLevel(lvl) {
            remaining -= xpRequiredForLevel(lvl)
            lvl += 1
        }
        let req = xpRequiredForLevel(lvl)
        return (remaining, req, Double(remaining) / Double(max(1, req)))
    }

    func xpRequiredForLevel(_ level: Int) -> Int {
        return level * 500
    }

    func rank(for level: Int) -> HunterRank {
        switch level {
        case 1...4: return .e
        case 5...9: return .d
        case 10...16: return .c
        case 17...24: return .b
        case 25...34: return .a
        default: return .s
        }
    }

    func resetAllData(context: ModelContext) {
        let profiles = (try? context.fetch(FetchDescriptor<HunterProfile>())) ?? []
        profiles.forEach { context.delete($0) }

        let quests = (try? context.fetch(FetchDescriptor<QuestRecord>())) ?? []
        quests.forEach { context.delete($0) }

        let history = (try? context.fetch(FetchDescriptor<QuestHistoryEntry>())) ?? []
        history.forEach { context.delete($0) }

        let workouts = (try? context.fetch(FetchDescriptor<WorkoutLogEntry>())) ?? []
        workouts.forEach { context.delete($0) }

        let achievements = (try? context.fetch(FetchDescriptor<AchievementRecord>())) ?? []
        achievements.forEach { context.delete($0) }

        try? context.save()
        bootstrapIfNeeded(context: context)
    }

    private func incrementStat(code: String, amount: Int, profile: HunterProfile) {
        switch code.uppercased() {
        case "STR": profile.strength += amount
        case "VIT": profile.vitality += amount
        case "END": profile.endurance += amount
        case "AGI": profile.agility += amount
        case "DISC": profile.discipline += amount
        case "WIS": profile.wisdom += amount
        default: profile.discipline += amount
        }
    }

    private func evaluateAchievements(profile: HunterProfile, context: ModelContext) {
        let achievements = (try? context.fetch(FetchDescriptor<AchievementRecord>())) ?? []
        let historyCount = ((try? context.fetch(FetchDescriptor<QuestHistoryEntry>())) ?? []).count

        for item in achievements where !item.isUnlocked {
            switch item.code {
            case "FIRST_AWAKENING":
                if historyCount >= 1 || profile.totalWorkouts >= 1 {
                    unlock(item, profile: profile)
                }
            case "IRON_DISCIPLINE":
                if profile.currentStreak >= 7 {
                    unlock(item, profile: profile)
                }
            case "COMBAT_ADEPT":
                if profile.totalWorkouts >= 10 {
                    unlock(item, profile: profile)
                }
            case "D_RANK_PROMOTION":
                if profile.level >= 5 {
                    unlock(item, profile: profile)
                }
            default:
                break
            }
        }
    }

    private func unlock(_ badge: AchievementRecord, profile: HunterProfile) {
        badge.isUnlocked = true
        badge.unlockedAt = Date()
        profile.totalXP += badge.xpBonus
    }

    private func showBanner(title: String, subtitle: String, isLevelUp: Bool) {
        withAnimation(.spring(response: 0.35, dampingFraction: 0.78)) {
            activeBannerTitle = title
            activeBannerSubtitle = subtitle
            isLevelUpBanner = isLevelUp
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.8) { [weak self] in
            withAnimation(.easeOut(duration: 0.25)) {
                self?.activeBannerTitle = nil
                self?.activeBannerSubtitle = nil
            }
        }
    }

    private func seedDefaultQuests(context: ModelContext) {
        let defaults: [(String, String, String, Int, String, String)] = [
            ("Reach Daily Step Target", "ENDURANCE", "8,000 steps", 120, "END", "NORMAL"),
            ("Complete Bodyweight Workout", "STRENGTH", "1 full session", 150, "STR", "HARD"),
            ("Full-Body Mobility & Stretch", "AGILITY", "10 minutes", 60, "AGI", "EASY"),
            ("Brisk Outdoor Walk", "ENDURANCE", "30 minutes", 90, "END", "NORMAL"),
            ("Sufficient Recovery Sleep", "VITALITY", "7.5 hours", 100, "VIT", "NORMAL"),
            ("Hydration Protocol (2.5L)", "VITALITY", "2,500 ml", 50, "VIT", "EASY"),
            ("Focused Reading / Study", "WISDOM", "20 minutes", 80, "WIS", "NORMAL")
        ]
        for (idx, q) in defaults.enumerated() {
            context.insert(QuestRecord(
                title: q.0,
                category: q.1,
                targetLabel: q.2,
                baseXP: q.3,
                statCode: q.4,
                difficulty: q.5,
                sortOrder: idx
            ))
        }
    }

    private func seedDefaultAchievements(context: ModelContext) {
        let defaults: [(String, String, String, Int, String)] = [
            ("FIRST_AWAKENING", "First Awakening", "Complete your first quest or bodyweight workout", 100, "sparkles"),
            ("IRON_DISCIPLINE", "Iron Discipline", "Maintain a 7-day daily quest sweep streak", 300, "flame.fill"),
            ("COMBAT_ADEPT", "Combat Adept", "Log 10 bodyweight training sessions", 250, "figure.strengthtraining.traditional"),
            ("D_RANK_PROMOTION", "D-Rank Ascension", "Reach Hunter Level 05", 400, "shield.lefthalf.filled"),
            ("NEURAL_LINK", "Neural Link", "Pair and read live telemetry from your smartband", 200, "antenna.radiowaves.left.and.right")
        ]
        for d in defaults {
            context.insert(AchievementRecord(
                code: d.0,
                title: d.1,
                requirementText: d.2,
                xpBonus: d.3,
                icon: d.4
            ))
        }
    }

    static func dayKey(for date: Date) -> String {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        return f.string(from: date)
    }
}
