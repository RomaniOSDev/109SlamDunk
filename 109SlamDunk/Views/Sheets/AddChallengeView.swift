import SwiftUI

struct AddChallengeView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var viewModel: SlamDunkViewModel

    @State private var name = ""
    @State private var targetText = "50"
    @State private var useZone = false
    @State private var selectedZone: ShotZone = .threePoint
    @State private var useDeadline = false
    @State private var deadline = Date()

    var body: some View {
        NavigationView {
            Form {
                Section("Challenge") {
                    TextField("Name", text: $name)
                    TextField("Target made shots", text: $targetText)
                        .keyboardType(.numberPad)
                }

                Section("Options") {
                    Toggle("Limit to zone", isOn: $useZone)
                        .tint(.slamAccent)

                    if useZone {
                        Picker("Zone", selection: $selectedZone) {
                            ForEach(ShotZone.allCases, id: \.self) { zone in
                                Text(zone.rawValue).tag(zone)
                            }
                        }
                    }

                    Toggle("Set deadline", isOn: $useDeadline)
                        .tint(.slamAccent)

                    if useDeadline {
                        DatePicker("Deadline", selection: $deadline, displayedComponents: .date)
                    }
                }
            }
            .navigationTitle("New Challenge")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundColor(.slamAccent)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        let challenge = Challenge(
                            id: UUID(),
                            name: name,
                            target: max(Int(targetText) ?? 1, 1),
                            zone: useZone ? selectedZone : nil,
                            deadline: useDeadline ? deadline : nil,
                            isCompleted: false,
                            progress: 0,
                            createdAt: Date()
                        )
                        viewModel.addChallenge(challenge)
                        dismiss()
                    }
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    .foregroundColor(.slamAccent)
                }
            }
        }
    }
}
