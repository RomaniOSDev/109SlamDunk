import SwiftUI

struct SessionsView: View {
    @ObservedObject var viewModel: SlamDunkViewModel
    @State private var showAddSessionSheet = false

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
                        ForEach(viewModel.sessions.sorted(by: { $0.date > $1.date })) { session in
                            SessionCard(session: session)
                                .swipeActions {
                                    Button(role: .destructive) {
                                        viewModel.deleteSession(session)
                                    } label: {
                                        Label("Delete", systemImage: "trash")
                                    }
                                }
                        }

                        Button("Start Training") {
                            showAddSessionSheet = true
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
            .navigationTitle("Sessions")
            .sheet(isPresented: $showAddSessionSheet) {
                AddSessionView(viewModel: viewModel)
            }
        }
    }
}
