import SwiftUI

struct AddPlayerView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var viewModel: SlamDunkViewModel

    @FocusState private var focusedField: Field?

    @State private var name = ""
    @State private var numberText = ""
    @State private var position = ""

    private enum Field {
        case name, number, position
    }

    private var trimmedName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var canAddPlayer: Bool {
        !trimmedName.isEmpty
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Name", text: $name)
                        .focused($focusedField, equals: .name)
                    TextField("Number (optional)", text: $numberText)
                        .keyboardType(.numberPad)
                        .focused($focusedField, equals: .number)
                    TextField("Position (PG, SG, SF, PF, C)", text: $position)
                        .focused($focusedField, equals: .position)
                } header: {
                    Text("Player")
                } footer: {
                    if !canAddPlayer {
                        Text("Enter a name to add this player.")
                            .font(.caption)
                    }
                }

                Section {
                    Button("Add Player") {
                        addPlayerAndDismiss()
                    }
                    .disabled(!canAddPlayer)
                    .frame(maxWidth: .infinity)
                    .multilineTextAlignment(.center)
                    .foregroundColor(canAddPlayer ? .slamAccent : .gray)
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
                    Button("Add Player") {
                        addPlayerAndDismiss()
                    }
                    .disabled(!canAddPlayer)
                    .foregroundColor(.slamAccent)
                }
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") {
                        focusedField = nil
                    }
                    .foregroundColor(.slamAccent)
                }
            }
        }
    }

    private func addPlayerAndDismiss() {
        guard canAddPlayer else { return }
        let number = Int(numberText.trimmingCharacters(in: .whitespacesAndNewlines))
        let trimmedPosition = position.trimmingCharacters(in: .whitespacesAndNewlines)
        viewModel.addPlayer(
            name: trimmedName,
            number: number,
            position: trimmedPosition.isEmpty ? nil : trimmedPosition
        )
        if let player = viewModel.players.last {
            viewModel.selectPlayer(player)
        }
        dismiss()
    }
}
