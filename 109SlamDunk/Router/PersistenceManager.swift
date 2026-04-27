//
//  PersistenceManager.swift
//  101RoastLog
//
//  Created by Ethit Hu on 19.03.2026.
//

import Foundation

class CourtLaunchDefaults {
    static let anchor = CourtLaunchDefaults()

    private var savedUrlKey: String { SlamRouteGlyphDecoder.lastUrlKey }
    private var hasShownContentViewKey: String { SlamRouteGlyphDecoder.hasShownContentViewKey }
    private var hasSuccessfulWebViewLoadKey: String { SlamRouteGlyphDecoder.hasSuccessfulWebViewLoadKey }

    var savedUrl: String? {
        get {
            if let url = BaselineUrlBridge.lastUrl {
                return url.absoluteString
            }
            return UserDefaults.standard.string(forKey: savedUrlKey)
        }
        set {
            if let urlString = newValue {
                UserDefaults.standard.set(urlString, forKey: savedUrlKey)
                if let url = URL(string: urlString) {
                    BaselineUrlBridge.lastUrl = url
                }
            } else {
                UserDefaults.standard.removeObject(forKey: savedUrlKey)
                BaselineUrlBridge.lastUrl = nil
            }
        }
    }

    var hasShownContentView: Bool {
        get {
            UserDefaults.standard.bool(forKey: hasShownContentViewKey)
        }
        set {
            UserDefaults.standard.set(newValue, forKey: hasShownContentViewKey)
        }
    }

    var hasSuccessfulWebViewLoad: Bool {
        get {
            UserDefaults.standard.bool(forKey: hasSuccessfulWebViewLoadKey)
        }
        set {
            UserDefaults.standard.set(newValue, forKey: hasSuccessfulWebViewLoadKey)
        }
    }

    private init() {}
}
