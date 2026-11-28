import SwiftUI

struct WorkoutsView: View {
    @State private var timerSeconds: Int = 0
    @State private var isTimerRunning = false
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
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
                
                // Active Workout / Rest Timer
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
                
                // Exercise Modules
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
                                Text(item.defaultReps)
                                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                                    .foregroundStyle(HunterTheme.neonCyan)
                            }
                            Spacer()
                            VStack(alignment: .trailing, spacing: 4) {
                                Text("+\(item.xpPerSet) XP/SET")
                                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                                    .foregroundStyle(HunterTheme.emeraldPulse)
                                Text(item.primaryStat)
                                    .font(.system(size: 10, weight: .black, design: .monospaced))
                                    .foregroundStyle(HunterTheme.textMuted)
                            }
                        }
                    }
                }
            }
            .padding(16)
        }
    }
    
    private func formatTime(_ totalSeconds: Int) -> String {
        let mins = totalSeconds / 60
        let secs = totalSeconds % 60
        return String(format: "%02d:%02d", mins, secs)
    }
}
