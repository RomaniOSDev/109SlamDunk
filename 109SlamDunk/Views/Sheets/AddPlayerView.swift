import SwiftUI

struct AddPlayerView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var viewModel: SlamDunkViewModel

    @State private var name = ""
    @State private var numberText = ""
    @State private var position = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Player") {
                    TextField("Name", text: $name)
                    TextField("Number (optional)", text: $numberText)
                        .keyboardType(.numberPad)
                    TextField("Position (PG, SG, SF, PF, C)", text: $position)
                }
            }
            .navigationTitle("New Player")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundColor(.slamAccent)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        let number = Int(numberText)
                        viewModel.addPlayer(name: name, number: number, position: position.isEmpty ? nil : position)
                        if let player = viewModel.players.last {
                            viewModel.selectPlayer(player)
                        }
                        dismiss()
                    }
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    .foregroundColor(.slamAccent)
                }
            }
        }
    }
}
