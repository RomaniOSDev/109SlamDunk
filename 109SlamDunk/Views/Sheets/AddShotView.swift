import SwiftUI

struct AddShotView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var viewModel: SlamDunkViewModel
    let player: Player

    @State private var zone: ShotZone = .paint
    @State private var result: ShotResult = .made
    @State private var isGameShot = false
    @State private var notes = ""

    var body: some View {
        NavigationView {
            Form {
                Section {
                    Picker("Shot Zone", selection: $zone) {
                        ForEach(ShotZone.allCases, id: \.self) { zone in
                            Text(zone.rawValue).tag(zone)
                        }
                    }
                    .tint(.slamAccent)

                    Picker("Result", selection: $result) {
                        Text("Made").tag(ShotResult.made)
                        Text("Missed").tag(ShotResult.missed)
                    }
                    .pickerStyle(.segmented)
                    .tint(.slamAccent)
                }

                Section("Context") {
                    Toggle("Game Shot", isOn: $isGameShot)
                        .tint(.slamAccent)

                    TextField("Notes", text: $notes)
                }
            }
            .background(Color.slamBackground)
            .navigationTitle("New Shot")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundColor(.slamAccent)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save Shot") {
                        viewModel.addShot(
                            to: player.id,
                            zone: zone,
                            result: result,
                            isGameShot: isGameShot,
                            notes: notes
                        )
                        dismiss()
                    }
                    .foregroundColor(.slamAccent)
                }
            }
        }
    }
}
