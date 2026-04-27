import SwiftUI

struct PlayerDashboardView: View {
    @ObservedObject var viewModel: SlamDunkViewModel

    @State private var showAddShotSheet = false
    @State private var showNewPlayerSheet = false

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
                    VStack(spacing: 16) {
                        playerPicker

                        statsCards

                        zoneStats

                        recentShots
                    }
                    .padding(.vertical)
                }
            }
            .navigationTitle("Player Dashboard")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showAddShotSheet = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                            .foregroundStyle(Color.white, Color.slamAccent)
                    }
                    .disabled(viewModel.selectedPlayer == nil)
                }
            }
            .sheet(isPresented: $showAddShotSheet) {
                if let selected = viewModel.selectedPlayer {
                    AddShotView(viewModel: viewModel, player: selected)
                }
            }
            .sheet(isPresented: $showNewPlayerSheet) {
                AddPlayerView(viewModel: viewModel)
            }
        }
    }

    private var playerPicker: some View {
        Menu {
            ForEach(viewModel.players) { player in
                Button(player.name) {
                    viewModel.selectPlayer(player)
                }
            }

            Button("New Player") {
                showNewPlayerSheet = true
            }
        } label: {
            HStack {
                Text(viewModel.selectedPlayer?.name ?? "Select Player")
                    .foregroundColor(.slamAccent)
                    .font(.title3)

                Spacer()

                Image(systemName: "chevron.down")
                    .foregroundColor(.slamAccent)
            }
            .padding()
            .slamCardStyle()
        }
        .padding(.horizontal)
    }

    private var statsCards: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack {
                StatCard(
                    title: "Total Shots",
                    value: "\(viewModel.selectedPlayer?.totalShots ?? 0)",
                    icon: "basketball.fill",
                    color: .slamAccent
                )

                StatCard(
                    title: "Made",
                    value: "\(viewModel.selectedPlayer?.madeShots ?? 0)",
                    icon: "checkmark.circle.fill",
                    color: .slamAccent
                )

                StatCard(
                    title: "Accuracy",
                    value: (viewModel.selectedPlayer?.fieldGoalPercentage ?? 0.0).slamPercentDisplay(fractionDigits: 1),
                    icon: "target",
                    color: .slamAccent
                )

                StatCard(
                    title: "Best Streak",
                    value: "\(viewModel.bestStreak(for: viewModel.selectedPlayer))",
                    icon: "flame.fill",
                    color: .slamAccent
                )
            }
            .padding(.horizontal)
        }
    }

    private var zoneStats: some View {
        VStack(alignment: .leading) {
            Text("Zone Accuracy")
                .font(.headline)
                .foregroundColor(.black)
                .padding(.horizontal)

            HStack {
                ForEach(ShotZone.allCases, id: \.self) { zone in
                    let stats = viewModel.shotStats(for: viewModel.selectedPlayer, zone: zone)
                    VStack {
                        Image(systemName: zone.icon)
                            .foregroundColor(.slamAccent)
                            .font(.title2)

                        Text("\(stats.made)/\(stats.total)")
                            .font(.caption)
                            .foregroundColor(.black)

                        Text(stats.percentage.slamPercentDisplay(fractionDigits: 0))
                            .font(.caption2)
                            .foregroundColor(.slamAccent)
                            .bold()

                        Text(zone.rawValue)
                            .font(.caption2)
                            .foregroundColor(.gray)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .padding()
            .slamCardStyle()
            .padding(.horizontal)
        }
    }

    private var recentShots: some View {
        VStack(alignment: .leading) {
            Text("Recent Shots")
                .font(.headline)
                .foregroundColor(.black)
                .padding(.horizontal)

            LazyVStack(spacing: 8) {
                ForEach(viewModel.recentShots(for: viewModel.selectedPlayer)) { shot in
                    ShotRow(shot: shot)
                        .swipeActions {
                            Button(role: .destructive) {
                                viewModel.deleteShot(shot)
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                }
            }
            .padding(.horizontal)
        }
    }
}
