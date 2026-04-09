import SwiftUI

struct PlayersView: View {
    @ObservedObject var viewModel: SlamDunkViewModel
    @State private var showAddPlayerSheet = false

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
                        ForEach(viewModel.players) { player in
                            PlayerCard(player: player)
                                .onTapGesture {
                                    viewModel.selectPlayer(player)
                                }
                                .swipeActions {
                                    Button(role: .destructive) {
                                        viewModel.deletePlayer(player)
                                    } label: {
                                        Label("Delete", systemImage: "trash")
                                    }

                                    Button {
                                        viewModel.toggleFavoritePlayer(player)
                                    } label: {
                                        Label("Favorite", systemImage: "star")
                                    }
                                    .tint(.slamAccent)
                                }
                        }

                        Button("Add Player") {
                            showAddPlayerSheet = true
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
            .navigationTitle("Players")
            .sheet(isPresented: $showAddPlayerSheet) {
                AddPlayerView(viewModel: viewModel)
            }
        }
    }
}
