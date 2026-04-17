import SwiftUI

struct PlayersView: View {
    @ObservedObject var viewModel: SlamDunkViewModel
    @State private var showAddPlayerSheet = false

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(
                    colors: [Color.slamBackground, Color.slamAccent.opacity(0.08)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                List {
                    ForEach(viewModel.players) { player in
                        PlayerCard(player: player)
                            .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
                            .listRowSeparator(.hidden)
                            .listRowBackground(Color.clear)
                            .contentShape(Rectangle())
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

                    Section {
                        Button {
                            showAddPlayerSheet = true
                        } label: {
                            Text("Add Player")
                                .font(.headline)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .foregroundColor(.white)
                                .background(
                                    LinearGradient(
                                        colors: [Color.slamAccent, Color.slamAccent.opacity(0.85)],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .cornerRadius(12)
                                .shadow(color: Color.slamAccent.opacity(0.30), radius: 10, x: 0, y: 6)
                        }
                        .buttonStyle(.plain)
                        .listRowInsets(EdgeInsets(top: 12, leading: 16, bottom: 12, trailing: 16))
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.clear)
                    }
                }
                .scrollContentBackground(.hidden)
                .listStyle(.plain)
            }
            .navigationTitle("Players")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showAddPlayerSheet = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                            .foregroundStyle(Color.white, Color.slamAccent)
                    }
                    .accessibilityLabel("Add Player")
                }
            }
            .sheet(isPresented: $showAddPlayerSheet) {
                AddPlayerView(viewModel: viewModel)
            }
        }
    }
}
