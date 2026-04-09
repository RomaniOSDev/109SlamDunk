import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = SlamDunkViewModel()
    @State private var selectedTab = 0
    @AppStorage("hasSeenOnboarding") private var hasSeenOnboarding = false

    var body: some View {
        Group {
            if hasSeenOnboarding {
                TabView(selection: $selectedTab) {
                    HomeView(viewModel: viewModel, selectedTab: $selectedTab)
                        .tabItem {
                            Label("Home", systemImage: "house.fill")
                        }
                        .tag(0)

                    PlayersView(viewModel: viewModel)
                        .tabItem {
                            Label("Players", systemImage: "person.3.fill")
                        }
                        .tag(1)

                    SessionsView(viewModel: viewModel)
                        .tabItem {
                            Label("Sessions", systemImage: "clock.fill")
                        }
                        .tag(2)

                    ChallengesView(viewModel: viewModel)
                        .tabItem {
                            Label("Challenges", systemImage: "trophy.fill")
                        }
                        .tag(3)

                    StatsView(viewModel: viewModel)
                        .tabItem {
                            Label("Stats", systemImage: "chart.bar.fill")
                        }
                        .tag(4)

                    SettingsView()
                        .tabItem {
                            Label("Settings", systemImage: "gearshape.fill")
                        }
                        .tag(5)
                }
            } else {
                OnboardingView(hasSeenOnboarding: $hasSeenOnboarding)
            }
        }
        .tint(.slamAccent)
        .onAppear {
            viewModel.loadFromUserDefaults()
        }
    }
}

#Preview {
    ContentView()
}
