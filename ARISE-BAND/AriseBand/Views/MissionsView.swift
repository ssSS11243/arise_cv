import SwiftUI
import SwiftData

struct MissionsView: View {
    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject private var systemEngine: HunterSystemEngine

    @Query private var profiles: [HunterProfile]
    @Query(sort: \QuestRecord.sortOrder) private var quests: [QuestRecord]
    @Query(sort: \QuestHistoryEntry.completedAt, order: .reverse) private var history: [QuestHistoryEntry]

    @State private var showAddSheet = false
    @State private var newTitle = ""
    @State private var newTarget = "1 session"
    @State private var newXP = 100
    @State private var newStat = "DISC"
    @State private var newDifficulty = "NORMAL"

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 16) {
                HStack {
                    HUDSectionHeader(tag: "DAILY DIRECTIVES", title: "Quest Log")
                    Button {
                        HapticEngine.tap()
                        showAddSheet = true
                    } label: {
                        Label("ADD", systemImage: "plus")
                            .font(.system(size: 11, weight: .bold, design: .monospaced))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(HunterTheme.neonCyan, in: Capsule())
                            .foregroundStyle(HunterTheme.voidBlack)
                    }
                }

                ForEach(quests) { quest in
                    HUDPanel(accent: quest.isCompletedToday ? HunterTheme.emeraldPulse : HunterTheme.electricBlue, padding: 14) {
                        HStack(spacing: 12) {
                            Button {
                                if let profile = profiles.first {
                                    systemEngine.toggleQuest(quest, profile: profile, context: modelContext)
                                }
                            } label: {
                                Image(systemName: quest.isCompletedToday ? "checkmark.circle.fill" : "circle")
                                    .font(.title2)
                                    .foregroundStyle(quest.isCompletedToday ? HunterTheme.emeraldPulse : HunterTheme.neonCyan)
                            }

                            VStack(alignment: .leading, spacing: 4) {
                                HStack {
                                    Text(quest.difficulty)
                                        .font(.system(size: 9, weight: .black, design: .monospaced))
                                        .padding(.horizontal, 6)
                                        .padding(.vertical, 2)
                                        .background(HunterTheme.neonCyan.opacity(0.15), in: Capsule())
                                        .foregroundStyle(HunterTheme.neonCyan)

                                    Text("+1 \(quest.statCode)")
                                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                                        .foregroundStyle(HunterTheme.emeraldPulse)
                                }

                                Text(quest.title)
                                    .font(.system(size: 15, weight: .bold))
                                    .foregroundStyle(HunterTheme.textPrimary)

                                Text("Target: \(quest.targetLabel)")
                                    .font(.system(size: 12))
                                    .foregroundStyle(HunterTheme.textSecondary)
                            }
                            Spacer()
                            Text("+\(quest.baseXP) XP")
                                .font(.system(size: 13, weight: .black, design: .monospaced))
                                .foregroundStyle(HunterTheme.amberAlert)
                        }
                    }
                }

                if !history.isEmpty {
                    HUDSectionHeader(tag: "ARCHIVE", title: "Completed Mission History", accent: HunterTheme.emeraldPulse)

                    ForEach(history.prefix(10)) { entry in
                        HUDPanel(accent: HunterTheme.emeraldPulse, padding: 12) {
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(entry.questTitle)
                                        .font(.system(size: 13, weight: .bold))
                                        .foregroundStyle(HunterTheme.textPrimary)
                                    Text(entry.completedAt.formatted(date: .abbreviated, time: .shortened))
                                        .font(.system(size: 11))
                                        .foregroundStyle(HunterTheme.textMuted)
                                }
                                Spacer()
                                Text("+\(entry.xpAwarded) XP")
                                    .font(.system(size: 12, weight: .bold, design: .monospaced))
                                    .foregroundStyle(HunterTheme.emeraldPulse)
                            }
                        }
                    }
                }
            }
            .padding(16)
        }
        .sheet(isPresented: $showAddSheet) {
            NavigationStack {
                Form {
                    Section("Quest Details") {
                        TextField("Quest Title (e.g., Cold Shower)", text: $newTitle)
                        TextField("Target (e.g., 5 minutes)", text: $newTarget)
                        Picker("Difficulty", selection: $newDifficulty) {
                            Text("EASY").tag("EASY")
                            Text("NORMAL").tag("NORMAL")
                            Text("HARD").tag("HARD")
                        }
                        Picker("Stat Boost", selection: $newStat) {
                            Text("STR").tag("STR")
                            Text("VIT").tag("VIT")
                            Text("END").tag("END")
                            Text("AGI").tag("AGI")
                            Text("DISC").tag("DISC")
                            Text("WIS").tag("WIS")
                        }
                        Stepper("Base XP: \(newXP)", value: $newXP, in: 20...500, step: 10)
                    }
                }
                .navigationTitle("New Custom Quest")
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel") { showAddSheet = false }
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Save") {
                            guard !newTitle.trimmingCharacters(in: .whitespaces).isEmpty else { return }
                            systemEngine.addCustomQuest(
                                title: newTitle,
                                category: newStat,
                                targetLabel: newTarget,
                                baseXP: newXP,
                                statCode: newStat,
                                difficulty: newDifficulty,
                                context: modelContext
                            )
                            newTitle = ""
                            showAddSheet = false
                        }
                    }
                }
            }
            .presentationDetents([.medium])
        }
    }
}
