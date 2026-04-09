import SwiftUI
import UIKit
import StoreKit

struct SettingsView: View {
    var body: some View {
        NavigationView {
            ZStack {
                LinearGradient(
                    colors: [Color.slamBackground, Color.slamAccent.opacity(0.08)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                List {
                    Section("Support") {
                        Button {
                            rateApp()
                        } label: {
                            Label("Rate Us", systemImage: "star.fill")
                                .foregroundColor(.slamAccent)
                        }
                    }

                    Section("Legal") {
                        Button {
                            openLink(.privacyPolicy)
                        } label: {
                            Label("Privacy Policy", systemImage: "lock.shield.fill")
                                .foregroundColor(.slamAccent)
                        }

                        Button {
                            openLink(.termsOfUse)
                        } label: {
                            Label("Terms of Use", systemImage: "doc.text.fill")
                                .foregroundColor(.slamAccent)
                        }
                    }
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("Settings")
        }
    }

    private func openLink(_ link: AppLink) {
        guard let url = link.url else { return }
        UIApplication.shared.open(url)
    }

    private func rateApp() {
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
            SKStoreReviewController.requestReview(in: windowScene)
        }
    }
}

