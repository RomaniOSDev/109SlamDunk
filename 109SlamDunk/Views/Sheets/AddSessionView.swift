import SwiftUI

struct AddSessionView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var viewModel: SlamDunkViewModel

    @State private var selectedPlayerID: UUID?
    @State private var zone: ShotZone = .midRange
    @State private var madeText = "10"
    @State private var missedText = "10"
    @State private var durationText = "45"
    @State private var notes = ""

    var body: some View {
        NavigationView {
            Form {
                Section("Session") {
                    Picker("Player", selection: $selectedPlayerID) {
                        Text("Select player").tag(Optional<UUID>.none)
                        ForEach(viewModel.players) { player in
                            Text(player.name).tag(Optional(player.id))
                        }
                    }

                    Picker("Main zone", selection: $zone) {
                        ForEach(ShotZone.allCases, id: \.self) { item in
                            Text(item.rawValue).tag(item)
                        }
                    }

                    TextField("Made shots", text: $madeText)
                        .keyboardType(.numberPad)
                    TextField("Missed shots", text: $missedText)
                        .keyboardType(.numberPad)
                    TextField("Duration (min)", text: $durationText)
                        .keyboardType(.numberPad)
                    TextField("Notes", text: $notes)
                }
            }
            .navigationTitle("New Session")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundColor(.slamAccent)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Start") {
                        guard
                            let playerId = selectedPlayerID,
                            let player = viewModel.players.first(where: { $0.id == playerId })
                        else { return }

                        let made = max(Int(madeText) ?? 0, 0)
                        let missed = max(Int(missedText) ?? 0, 0)
                        let duration = max(Int(durationText) ?? 1, 1)

                        var shots: [Shot] = []
                        shots.append(contentsOf: (0..<made).map { _ in
                            Shot(
                                id: UUID(),
                                date: Date(),
                                zone: zone,
                                result: .made,
                                playerName: player.name,
                                isGameShot: false,
                                notes: nil
                            )
                        })
                        shots.append(contentsOf: (0..<missed).map { _ in
                            Shot(
                                id: UUID(),
                                date: Date(),
                                zone: zone,
                                result: .missed,
                                playerName: player.name,
                                isGameShot: false,
                                notes: nil
                            )
                        })

                        let session = ShootingSession(
                            id: UUID(),
                            date: Date(),
                            playerId: player.id,
                            playerName: player.name,
                            shots: shots,
                            duration: duration,
                            notes: notes.isEmpty ? nil : notes
                        )
                        viewModel.addSession(session)
                        dismiss()
                    }
                    .disabled(selectedPlayerID == nil)
                    .foregroundColor(.slamAccent)
                }
            }
        }
    }
}
