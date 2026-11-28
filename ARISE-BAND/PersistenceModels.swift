import Foundation
import SwiftData

@Model
final class HunterProfile {
    var hunterName: String
    var totalXP: Int
    var level: Int
    var unspentStatPoints: Int
    var strength: Int
    var vitality: Int
    var endurance: Int
    var agility: Int
    var discipline: Int
    var wisdom: Int
    var currentStreak: Int
    var lastQuestResetDay: String
    var lastStreakCreditDay: String
    var totalWorkouts: Int
    var totalStepsRecorded: Int
    var dailyStepGoal: Int
    var xpMultiplier: Double

    init(
        hunterName: String = "VENU",
        totalXP: Int = 0,
        level: Int = 1,
        unspentStatPoints: Int = 0,
        strength: Int = 10,
        vitality: Int = 10,
        endurance: Int = 10,
        agility: Int = 10,
        discipline: Int = 10,
        wisdom: Int = 10,
        currentStreak: Int = 0,
        lastQuestResetDay: String = "",
        lastStreakCreditDay: String = "",
        totalWorkouts: Int = 0,
        totalStepsRecorded: Int = 0,
        dailyStepGoal: Int = 8000,
        xpMultiplier: Double = 1.0
    ) {
        self.hunterName = hunterName
        self.totalXP = totalXP
        self.level = level
        self.unspentStatPoints = unspentStatPoints
        self.strength = strength
        self.vitality = vitality
        self.endurance = endurance
        self.agility = agility
        self.discipline = discipline
        self.wisdom = wisdom
        self.currentStreak = currentStreak
        self.lastQuestResetDay = lastQuestResetDay
        self.lastStreakCreditDay = lastStreakCreditDay
        self.totalWorkouts = totalWorkouts
        self.totalStepsRecorded = totalStepsRecorded
        self.dailyStepGoal = dailyStepGoal
        self.xpMultiplier = xpMultiplier
    }
}

@Model
final class QuestRecord {
    var id: UUID
    var title: String
    var category: String
    var targetLabel: String
    var baseXP: Int
    var statCode: String
    var difficulty: String
    var isCompletedToday: Bool
    var sortOrder: Int

    init(
        id: UUID = UUID(),
        title: String,
        category: String,
        targetLabel: String,
        baseXP: Int,
        statCode: String,
        difficulty: String,
        isCompletedToday: Bool = false,
        sortOrder: Int = 0
    ) {
        self.id = id
        self.title = title
        self.category = category
        self.targetLabel = targetLabel
        self.baseXP = baseXP
        self.statCode = statCode
        self.difficulty = difficulty
        self.isCompletedToday = isCompletedToday
        self.sortOrder = sortOrder
    }
}

@Model
final class QuestHistoryEntry {
    var id: UUID
    var questTitle: String
    var xpAwarded: Int
    var statCode: String
    var completedAt: Date

    init(
        id: UUID = UUID(),
        questTitle: String,
        xpAwarded: Int,
        statCode: String,
        completedAt: Date = Date()
    ) {
        self.id = id
        self.questTitle = questTitle
        self.xpAwarded = xpAwarded
        self.statCode = statCode
        self.completedAt = completedAt
    }
}

@Model
final class WorkoutLogEntry {
    var id: UUID
    var exerciseName: String
    var setsCompleted: Int
    var repsPerSet: Int
    var durationSeconds: Int
    var xpEarned: Int
    var primaryStat: String
    var loggedAt: Date

    init(
        id: UUID = UUID(),
        exerciseName: String,
        setsCompleted: Int,
        repsPerSet: Int,
        durationSeconds: Int,
        xpEarned: Int,
        primaryStat: String,
        loggedAt: Date = Date()
    ) {
        self.id = id
        self.exerciseName = exerciseName
        self.setsCompleted = setsCompleted
        self.repsPerSet = repsPerSet
        self.durationSeconds = durationSeconds
        self.xpEarned = xpEarned
        self.primaryStat = primaryStat
        self.loggedAt = loggedAt
    }
}

@Model
final class AchievementRecord {
    var code: String
    var title: String
    var requirementText: String
    var xpBonus: Int
    var icon: String
    var isUnlocked: Bool
    var unlockedAt: Date?

    init(
        code: String,
        title: String,
        requirementText: String,
        xpBonus: Int,
        icon: String,
        isUnlocked: Bool = false,
        unlockedAt: Date? = nil
    ) {
        self.code = code
        self.title = title
        self.requirementText = requirementText
        self.xpBonus = xpBonus
        self.icon = icon
        self.isUnlocked = isUnlocked
        self.unlockedAt = unlockedAt
    }
}
