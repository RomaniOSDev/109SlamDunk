import SwiftUI

struct ChallengesView: View {
    @ObservedObject var viewModel: SlamDunkViewModel
    @State private var showAddChallengeSheet = false

    var body: some View {
        NavigationView {
            ZStack {
                LinearGradient(
                    colors: [Color.slamBackground, Color.slamAccent.opacity(0.08)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                ScrollView {
                    LazyVStack(spacing: 12) {
                        ForEach(viewModel.challenges.sorted(by: { $0.createdAt > $1.createdAt })) { challenge in
                            ChallengeCard(challenge: challenge)
                                .swipeActions {
                                    Button(role: .destructive) {
                                        viewModel.deleteChallenge(challenge)
                                    } label: {
                                        Label("Delete", systemImage: "trash")
                                    }

                                    Button {
                                        viewModel.completeChallenge(challenge)
                                    } label: {
                                        Label("Complete", systemImage: "checkmark")
                                    }
                                    .tint(.slamAccent)
                                }
                        }

                        Button("New Challenge") {
                            showAddChallengeSheet = true
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(
                            LinearGradient(
                                colors: [Color.slamAccent, Color.slamAccent.opacity(0.85)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .foregroundColor(.white)
                        .cornerRadius(12)
                        .shadow(color: Color.slamAccent.opacity(0.30), radius: 10, x: 0, y: 6)
                    }
                    .padding()
                }
            }
            .navigationTitle("Challenges")
            .sheet(isPresented: $showAddChallengeSheet) {
                AddChallengeView(viewModel: viewModel)
            }
        }
    }
}
