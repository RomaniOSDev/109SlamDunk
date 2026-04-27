import SwiftUI

struct HomeView: View {
    @ObservedObject var viewModel: SlamDunkViewModel
    @Binding var selectedTab: Int

    @State private var showAddShotSheet = false
    @State private var showNewPlayerSheet = false

    private var selectedPlayer: Player? { viewModel.selectedPlayer }

    var body: some View {
        NavigationView {
            ZStack {
                LinearGradient(
                    colors: [Color.slamBackground, Color.slamAccent.opacity(0.10)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 16) {
                        playerSelector
                        heroCard
                        quickActions
                        challengePreview
                        recentShots
                    }
                    .padding()
                }
            }
            .navigationTitle("Home")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showAddShotSheet = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                            .foregroundStyle(Color.white, Color.slamAccent)
                    }
                    .disabled(selectedPlayer == nil)
                }
            }
            .sheet(isPresented: $showAddShotSheet) {
                if let selectedPlayer {
                    AddShotView(viewModel: viewModel, player: selectedPlayer)
                }
            }
            .sheet(isPresented: $showNewPlayerSheet) {
                AddPlayerView(viewModel: viewModel)
            }
        }
    }

    private var playerSelector: some View {
        Menu {
            ForEach(viewModel.players) { player in
                Button(player.name) { viewModel.selectPlayer(player) }
            }
            Button("New Player") { showNewPlayerSheet = true }
        } label: {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Current Player")
                        .font(.caption)
                        .foregroundColor(.gray)
                    Text(selectedPlayer?.name ?? "Select Player")
                        .font(.headline)
                        .foregroundColor(.slamAccent)
                }
                Spacer()
                Image(systemName: "chevron.down")
                    .foregroundColor(.slamAccent)
            }
            .padding()
            .slamCardStyle()
        }
    }

    private var heroCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(selectedPlayer == nil ? "No player selected" : "Today Summary")
                .font(.headline)
                .foregroundColor(.black)

            HStack(spacing: 12) {
                StatCard(
                    title: "Shots",
                    value: "\(selectedPlayer?.totalShots ?? 0)",
                    icon: "basketball.fill",
                    color: .slamAccent
                )

                StatCard(
                    title: "Accuracy",
                    value: (selectedPlayer?.fieldGoalPercentage ?? 0.0).slamPercentDisplay(fractionDigits: 1),
                    icon: "target",
                    color: .slamAccent
                )
            }

            HStack {
                Label("Best Streak: \(viewModel.bestStreak(for: selectedPlayer))", systemImage: "flame.fill")
                    .font(.subheadline)
                    .foregroundColor(.slamAccent)
                Spacer()
                Label("\(selectedPlayer?.madeShots ?? 0) made", systemImage: "checkmark.circle.fill")
                    .font(.subheadline)
                    .foregroundColor(.gray)
            }
        }
        .padding()
        .slamCardStyle()
    }

    private var quickActions: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Quick Actions")
                .font(.headline)
                .foregroundColor(.black)

            HStack(spacing: 10) {
                actionButton("Add Shot", icon: "plus.circle.fill", filled: true) {
                    showAddShotSheet = true
                }
                .disabled(selectedPlayer == nil)

                actionButton("Players", icon: "person.3.fill", filled: false) {
                    selectedTab = 1
                }

                actionButton("Stats", icon: "chart.bar.fill", filled: false) {
                    selectedTab = 4
                }
            }
        }
    }

    private var challengePreview: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Active Challenges")
                    .font(.headline)
                    .foregroundColor(.black)
                Spacer()
                Button("See All") { selectedTab = 3 }
                    .font(.caption)
                    .foregroundColor(.slamAccent)
            }

            if viewModel.challenges.filter({ !$0.isCompleted }).isEmpty {
                Text("No active challenges")
                    .font(.subheadline)
                    .foregroundColor(.gray)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
                    .slamCardStyle()
            } else {
                ForEach(viewModel.challenges.filter({ !$0.isCompleted }).prefix(2)) { challenge in
                    VStack(alignment: .leading, spacing: 6) {
                        Text(challenge.name)
                            .font(.subheadline)
                            .foregroundColor(.black)
                        ProgressView(value: Double(challenge.progress), total: Double(max(challenge.target, 1)))
                            .tint(.slamAccent)
                        Text("\(challenge.progress)/\(challenge.target)")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                    .padding()
                    .slamCardStyle()
                }
            }
        }
    }

    private var recentShots: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text("Recent Shots")
                    .font(.headline)
                    .foregroundColor(.black)
                Spacer()
                if selectedPlayer != nil {
                    Button("View More") { selectedTab = 4 }
                        .font(.caption)
                        .foregroundColor(.slamAccent)
                }
            }

            if viewModel.recentShots(for: selectedPlayer).isEmpty {
                Text("No shots yet. Add your first shot.")
                    .font(.subheadline)
                    .foregroundColor(.gray)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
                    .slamCardStyle()
            } else {
                ForEach(viewModel.recentShots(for: selectedPlayer).prefix(5)) { shot in
                    ShotRow(shot: shot)
                }
            }
        }
    }

    private func actionButton(_ title: String, icon: String, filled: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.title3)
                Text(title)
                    .font(.caption)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 10)
            .foregroundColor(filled ? .white : .slamAccent)
            .background(
                Group {
                    if filled {
                        LinearGradient(
                            colors: [Color.slamAccent, Color.slamAccent.opacity(0.85)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    } else {
                        LinearGradient(
                            colors: [Color.white, Color.slamAccent.opacity(0.06)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    }
                }
            )
            .cornerRadius(12)
            .shadow(color: filled ? Color.slamAccent.opacity(0.25) : Color.black.opacity(0.08), radius: 8, x: 0, y: 4)
        }
    }
}
