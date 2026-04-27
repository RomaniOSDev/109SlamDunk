import SwiftUI
import Charts

struct StatsView: View {
    @ObservedObject var viewModel: SlamDunkViewModel

    private let columns = [GridItem(.flexible()), GridItem(.flexible())]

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
                        LazyVGrid(columns: columns, spacing: 12) {
                            StatCard(
                                title: "Total Shots",
                                value: "\(viewModel.totalShots)",
                                icon: "basketball.fill",
                                color: .slamAccent
                            )

                            StatCard(
                                title: "Overall Accuracy",
                                value: viewModel.overallPercentage.slamPercentDisplay(fractionDigits: 1),
                                icon: "target",
                                color: .slamAccent
                            )

                            StatCard(
                                title: "Best Streak",
                                value: "\(viewModel.globalBestStreak)",
                                icon: "flame.fill",
                                color: .slamAccent
                            )

                            StatCard(
                                title: "Total Points",
                                value: "\(viewModel.totalPoints)",
                                icon: "trophy.fill",
                                color: .slamAccent
                            )
                        }
                        .padding(.horizontal)

                        VStack(alignment: .leading) {
                            Text("Accuracy Progress")
                                .font(.headline)
                                .foregroundColor(.black)

                            Chart {
                                ForEach(viewModel.weeklyProgress) { data in
                                    LineMark(
                                        x: .value("Day", data.day),
                                        y: .value("Accuracy", data.percentage)
                                    )
                                    .foregroundStyle(Color.slamAccent)

                                    PointMark(
                                        x: .value("Day", data.day),
                                        y: .value("Accuracy", data.percentage)
                                    )
                                    .foregroundStyle(Color.slamAccent)
                                }
                            }
                            .frame(height: 200)
                        }
                        .padding()
                        .slamCardStyle()
                        .padding(.horizontal)

                        VStack(alignment: .leading) {
                            Text("Top Players")
                                .font(.headline)
                                .foregroundColor(.black)

                            if viewModel.topPlayers.isEmpty {
                                Text("No player stats yet")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                                    .padding(.vertical, 4)
                            } else {
                                ForEach(viewModel.topPlayers) { player in
                                    HStack {
                                        Text(player.name)
                                            .foregroundColor(.black)

                                        Spacer()

                                        Text(player.percentage.slamPercentDisplay(fractionDigits: 1))
                                            .foregroundColor(.slamAccent)
                                            .bold()

                                        Text("(\(player.shots) shots)")
                                            .font(.caption)
                                            .foregroundColor(.gray)
                                    }
                                    .padding(.vertical, 4)
                                }
                            }
                        }
                        .padding()
                        .slamCardStyle()
                        .padding(.horizontal)
                    }
                    .padding(.vertical)
                }
            }
            .navigationTitle("Stats")
        }
    }
}
