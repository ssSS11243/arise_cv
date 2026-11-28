import SwiftUI
import SwiftData
import Combine

struct WorkoutsView: View {
    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject private var systemEngine: HunterSystemEngine

    @Query private var profiles: [HunterProfile]
    @Query(sort: \WorkoutLogEntry.loggedAt, order: .reverse) private var workoutLogs: [WorkoutLogEntry]

    @State private var timerSeconds: Int = 0
    @State private var isTimerRunning = false
    @State private var selectedExercise: BodyweightExercise?
    @State private var logSets: Int = 3
    @State private var logReps: Int = 15

    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    private let exercises: [BodyweightExercise] = [
        BodyweightExercise(name: "Push-Ups", targetMuscle: "Chest • Triceps • Front Delts", defaultReps: "4 Sets × 15 Reps", xpPerSet: 35, primaryStat: "STR", requiresEquipment: false),
        BodyweightExercise(name: "Bodyweight Squats", targetMuscle: "Quads • Glutes • Core", defaultReps: "4 Sets × 20 Reps", xpPerSet: 35, primaryStat: "STR", requiresEquipment: false),
        BodyweightExercise(name: "Walking Lunges", targetMuscle: "Legs • Balance • Mobility", defaultReps: "3 Sets × 12/leg", xpPerSet: 30, primaryStat: "AGI", requiresEquipment: false),
        BodyweightExercise(name: "Forearm Plank", targetMuscle: "Core Stability • Posture", defaultReps: "3 Sets × 60 Sec", xpPerSet: 30, primaryStat: "VIT", requiresEquipment: false),
        BodyweightExercise(name: "Burpees", targetMuscle: "Full-Body Conditioning", defaultReps: "3 Sets × 12 Reps", xpPerSet: 45, primaryStat: "END", requiresEquipment: false),
        BodyweightExercise(name: "Pull-Ups (Optional Bar)", targetMuscle: "Lats • Biceps • Upper Back", defaultReps: "4 Sets × 8 Reps", xpPerSet: 50, primaryStat: "STR", requiresEquipment: true)
    ]

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 18) {
                HUDSectionHeader(tag: "COMBAT CONDITIONING", title: "Bodyweight Training")

                HUDPanel(accent: HunterTheme.crimsonDanger) {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("SESSION / REST CHRONOMETER")
                                .font(.system(size: 10, weight: .bold, design: .monospaced))
                                .foregroundStyle(HunterTheme.crimsonDanger)
                            Text(formatTime(timerSeconds))
                                .font(.system(size: 36, weight: .black, design: .monospaced))
                                .foregroundStyle(HunterTheme.textPrimary)
                        }
                        Spacer()
                        HStack(spacing: 10) {
                            Button {
                                HapticEngine.tap()
                                isTimerRunning.toggle()
                            } label: {
                                Image(systemName: isTimerRunning ? "pause.fill" : "play.fill")
                                    .font(.headline)
                                    .foregroundStyle(HunterTheme.voidBlack)
                                    .padding(14)
                                    .background(HunterTheme.neonCyan, in: Circle())
                            }

                            Button {
                                HapticEngine.tap()
                                isTimerRunning = false
                                timerSeconds = 0
                            } label: {
                                Image(systemName: "arrow.counterclockwise")
                                    .font(.headline)
                                    .foregroundStyle(HunterTheme.textPrimary)
                                    .padding(14)
                                    .background(HunterTheme.panelElevated, in: Circle())
                            }
                        }
                    }
                }
                .onReceive(timer) { _ in
                    if isTimerRunning {
                        timerSeconds += 1
                    }
                }

                ForEach(exercises) { item in
                    HUDPanel(accent: HunterTheme.neonCyan, padding: 14) {
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                HStack {
                                    Text(item.name)
                                        .font(.system(size: 16, weight: .bold))
                                        .foregroundStyle(HunterTheme.textPrimary)
                                    if item.requiresEquipment {
                                        Text("BAR")
                                            .font(.system(size: 9, weight: .bold, design: .monospaced))
                                            .padding(.horizontal, 6)
                                            .padding(.vertical, 2)
                                            .background(HunterTheme.amberAlert.opacity(0.2), in: Capsule())
                                            .foregroundStyle(HunterTheme.amberAlert)
                                    }
                                }
                                Text(item.targetMuscle)
                                    .font(.system(size: 12))
                                    .foregroundStyle(HunterTheme.textSecondary)
                                Text("\(item.defaultReps) • +\(item.xpPerSet) XP/set (\(item.primaryStat))")
                                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                                    .foregroundStyle(HunterTheme.neonCyan)
                            }
                            Spacer()
                            Button {
                                HapticEngine.tap()
                                logSets = 3
                                logReps = 15
                                selectedExercise = item
                            } label: {
                                Text("LOG")
                                    .font(.system(size: 12, weight: .black, design: .monospaced))
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 8)
                                    .background(HunterTheme.cyanBlueGradient, in: RoundedRectangle(cornerRadius: 10))
                                    .foregroundStyle(HunterTheme.voidBlack)
                            }
                        }
                    }
                }

                if !workoutLogs.isEmpty {
                    HUDSectionHeader(tag: "COMBAT LOG", title: "Recent Workout History", accent: HunterTheme.emeraldPulse)

                    ForEach(workoutLogs.prefix(8)) { log in
                        HUDPanel(accent: HunterTheme.emeraldPulse, padding: 12) {
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("\(log.exerciseName) — \(log.setsCompleted) × \(log.repsPerSet)")
                                        .font(.system(size: 13, weight: .bold))
                                        .foregroundStyle(HunterTheme.textPrimary)
                                    Text(log.loggedAt.formatted(date: .abbreviated, time: .shortened))
                                        .font(.system(size: 11))
                                        .foregroundStyle(HunterTheme.textMuted)
                                }
                                Spacer()
                                Text("+\(log.xpEarned) XP")
                                    .font(.system(size: 12, weight: .bold, design: .monospaced))
                                    .foregroundStyle(HunterTheme.emeraldPulse)
                            }
                        }
                    }
                }
            }
            .padding(16)
        }
        .sheet(item: $selectedExercise) { exercise in
            NavigationStack {
                Form {
                    Section(exercise.name) {
                        Stepper("Sets Completed: \(logSets)", value: $logSets, in: 1...15)
                        Stepper("Reps / Seconds per Set: \(logReps)", value: $logReps, in: 1...200)
                        Text("Reward: +\(logSets * exercise.xpPerSet) Base XP • +1 \(exercise.primaryStat)")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                .navigationTitle("Log Workout Set")
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel") { selectedExercise = nil }
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Complete") {
                            if let profile = profiles.first {
                                systemEngine.logWorkout(
                                    exerciseName: exercise.name,
                                    sets: logSets,
                                    repsPerSet: logReps,
                                    durationSeconds: timerSeconds,
                                    xpPerSet: exercise.xpPerSet,
                                    primaryStat: exercise.primaryStat,
                                    profile: profile,
                                    context: modelContext
                                )
                            }
                            selectedExercise = nil
                        }
                    }
                }
            }
            .presentationDetents([.medium])
        }
    }

    private func formatTime(_ totalSeconds: Int) -> String {
        let mins = totalSeconds / 60
        let secs = totalSeconds % 60
        return String(format: "%02d:%02d", mins, secs)
    }
}
