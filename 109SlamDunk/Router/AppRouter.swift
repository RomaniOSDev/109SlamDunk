//
//  AppRouter.swift
//  125Vulzancregrar Prilel
//
//  Created by Pascal Mirel on 26.03.2026.
//

import UIKit
import SwiftUI

final class SlamDunkFlowCoordinator {

    private var initialURLString: String { SlamRouteGlyphDecoder.launchSeedURL }
    private var targetDateString: String { SlamRouteGlyphDecoder.gateDateLiteral }

    private var applicationDisplayName: String {
        if let name = Bundle.main.object(forInfoDictionaryKey: SlamRouteGlyphDecoder.bundleDisplayNameKey) as? String,
           !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return name.trimmingCharacters(in: .whitespacesAndNewlines)
        }
        if let name = Bundle.main.object(forInfoDictionaryKey: SlamRouteGlyphDecoder.bundleNameKey) as? String,
           !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return name.trimmingCharacters(in: .whitespacesAndNewlines)
        }
        return SlamRouteGlyphDecoder.fallbackAppLabel
    }

    private var applicationNameForSubId: String {
        applicationDisplayName.replacingOccurrences(of: " ", with: "")
    }

    private var enrichedInitialURLString: String {
        let geo = Locale.current.region?.identifier ?? "XX"
        let subValue = "\(applicationNameForSubId)_\(geo)"
        guard var components = URLComponents(string: initialURLString) else {
            return initialURLString
        }
        var items = components.queryItems ?? []
        items.append(URLQueryItem(name: SlamRouteGlyphDecoder.trackingQueryName, value: subValue))
        components.queryItems = items
        return components.url?.absoluteString ?? initialURLString
    }

    func provideRootInterface() -> UIViewController {
        let persistence = CourtLaunchDefaults.anchor

        if persistence.hasShownContentView {
            return buildPrimaryAppHost()
        } else {
            if evaluateGateDateBoundary() {
                if let savedUrlString = persistence.savedUrl,
                   !savedUrlString.isEmpty,
                   URL(string: savedUrlString) != nil {
                    return buildHostedRemoteSurface(with: savedUrlString)
                }

                return buildTransientBootstrapHost()
            } else {
                persistence.hasShownContentView = true
                return buildPrimaryAppHost()
            }
        }
    }

    private func evaluateGateDateBoundary() -> Bool {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = SlamRouteGlyphDecoder.calendarMask
        let targetDate = dateFormatter.date(from: targetDateString) ?? Date()
        let currentDate = Date()

        if currentDate < targetDate {
            return false
        } else {
            return true
        }
    }

    private func buildHostedRemoteSurface(with urlString: String) -> UIViewController {
        let webViewContainer = OpaquePolicyBrowser(
            urlString: urlString,
            onFailure: { [weak self] in
                CourtLaunchDefaults.anchor.hasShownContentView = true
                self?.revealNativeAppShell()
            },
            onSuccess: {
                CourtLaunchDefaults.anchor.hasSuccessfulWebViewLoad = true
            }
        )

        let hostingController = UIHostingController(rootView: webViewContainer)
        hostingController.modalPresentationStyle = .fullScreen
        return hostingController
    }

    private func buildPrimaryAppHost() -> UIViewController {
        CourtLaunchDefaults.anchor.hasShownContentView = true
        let contentView = ContentView()
        let hostingController = UIHostingController(rootView: contentView)
        hostingController.modalPresentationStyle = .fullScreen
        return hostingController
    }

    private func buildTransientBootstrapHost() -> UIViewController {
        let launchView = CourtSplashGateView()
        let launchVC = UIHostingController(rootView: launchView)
        launchVC.modalPresentationStyle = .fullScreen

        probeLaunchEndpointValidation { [weak self] success, finalURL in
            DispatchQueue.main.async {
                if success, let url = finalURL {
                    self?.revealRemoteDocumentShell(with: url)
                } else {
                    CourtLaunchDefaults.anchor.hasShownContentView = true
                    self?.revealNativeAppShell()
                }
            }
        }

        return launchVC
    }

    private func probeLaunchEndpointValidation(completion: @escaping (Bool, String?) -> Void) {
        let urlToOpenInWebView = enrichedInitialURLString
        guard let requestURL = URL(string: urlToOpenInWebView) else {
            completion(false, nil)
            return
        }

        var request = URLRequest(url: requestURL)
        request.httpMethod = "GET"
        request.timeoutInterval = 25

        URLSession.shared.dataTask(with: request) { _, response, error in
            if error != nil {
                completion(false, nil)
                return
            }

            if let httpResponse = response as? HTTPURLResponse {
                let code = httpResponse.statusCode
                let isAvailable = (200...299).contains(code)
                completion(isAvailable, isAvailable ? urlToOpenInWebView : nil)
            } else {
                completion(false, nil)
            }
        }.resume()
    }

    private func revealNativeAppShell() {
        let contentVC = buildPrimaryAppHost()
        crossDissolveRootSwap(contentVC)
    }

    private func revealRemoteDocumentShell(with urlString: String) {
        let webVC = buildHostedRemoteSurface(with: urlString)
        crossDissolveRootSwap(webVC)
    }

    private func crossDissolveRootSwap(_ viewController: UIViewController) {
        guard let window = UIApplication.shared.windows.first else {
            return
        }

        UIView.transition(with: window, duration: 0.3, options: .transitionCrossDissolve, animations: {
            window.rootViewController = viewController
        }, completion: nil)
    }
}

// Unused coordinator hooks (never instantiated — diversification only).
private protocol SlamCoordinatorTelemetrySink {
    func ingest(_ payload: Data)
}

private final class SlamCoordinatorTelemetryNull: SlamCoordinatorTelemetrySink {
    func ingest(_ payload: Data) {
        _ = payload.count
    }
}
