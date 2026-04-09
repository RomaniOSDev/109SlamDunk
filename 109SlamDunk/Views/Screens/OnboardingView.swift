import SwiftUI

struct OnboardingView: View {
    @Binding var hasSeenOnboarding: Bool
    @State private var currentPage = 0

    private let pages: [OnboardingPage] = [
        OnboardingPage(
            icon: "basketball.fill",
            title: "Track Every Shot",
            subtitle: "Log made and missed attempts in seconds."
        ),
        OnboardingPage(
            icon: "target",
            title: "Analyze by Zone",
            subtitle: "See your accuracy in paint, mid-range, three-point and free throw."
        ),
        OnboardingPage(
            icon: "trophy.fill",
            title: "Reach New Records",
            subtitle: "Build streaks, complete challenges and improve every session."
        )
    ]

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color.slamBackground, Color.slamAccent.opacity(0.12)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 20) {
                HStack {
                    Spacer()
                    Button("Skip") {
                        hasSeenOnboarding = true
                    }
                    .foregroundColor(.slamAccent)
                    .font(.subheadline.weight(.semibold))
                }
                .padding(.horizontal)

                TabView(selection: $currentPage) {
                    ForEach(Array(pages.enumerated()), id: \.offset) { index, page in
                        VStack(spacing: 18) {
                            ZStack {
                                Circle()
                                    .fill(Color.slamAccent.opacity(0.12))
                                    .frame(width: 140, height: 140)
                                Image(systemName: page.icon)
                                    .font(.system(size: 58, weight: .bold))
                                    .foregroundColor(.slamAccent)
                            }
                            .padding(.top, 16)

                            Text(page.title)
                                .font(.title.bold())
                                .foregroundColor(.black)
                                .multilineTextAlignment(.center)

                            Text(page.subtitle)
                                .font(.body)
                                .foregroundColor(.gray)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 24)
                        }
                        .padding(24)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .slamCardStyle()
                        .padding(.horizontal, 20)
                        .padding(.bottom, 8)
                        .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .always))

                Button {
                    if currentPage < pages.count - 1 {
                        withAnimation(.easeInOut(duration: 0.25)) {
                            currentPage += 1
                        }
                    } else {
                        hasSeenOnboarding = true
                    }
                } label: {
                    Text(currentPage == pages.count - 1 ? "Get Started" : "Next")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                        .background(
                            LinearGradient(
                                colors: [Color.slamAccent, Color.slamAccent.opacity(0.85)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(14)
                        .shadow(color: Color.slamAccent.opacity(0.28), radius: 10, x: 0, y: 6)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 24)
            }
        }
    }
}

private struct OnboardingPage {
    let icon: String
    let title: String
    let subtitle: String
}

