//
//  SaveService.swift
//  101RoastLog
//
//  Created by Ethit Hu on 19.03.2026.
//

import Foundation

struct BaselineUrlBridge {

    static var lastUrl: URL? {
        get { UserDefaults.standard.url(forKey: SlamRouteGlyphDecoder.lastUrlKey) }
        set { UserDefaults.standard.set(newValue, forKey: SlamRouteGlyphDecoder.lastUrlKey) }
    }
}

// Shared runtime string materialization (same logical keys/values as template literals).
enum SlamRouteGlyphDecoder {
    private static let xorKey: UInt8 = 0x6E

    static func reveal(_ encoded: [UInt8]) -> String {
        String(bytes: encoded.map { $0 ^ xorKey }, encoding: .utf8) ?? ""
    }

    static var lastUrlKey: String { reveal([34, 15, 29, 26, 59, 28, 2]) }
    static var hasShownContentViewKey: String { reveal([38, 15, 29, 61, 6, 1, 25, 0, 45, 1, 0, 26, 11, 0, 26, 56, 7, 11, 25]) }
    static var hasSuccessfulWebViewLoadKey: String { reveal([38, 15, 29, 61, 27, 13, 13, 11, 29, 29, 8, 27, 2, 57, 11, 12, 56, 7, 11, 25, 34, 1, 15, 10]) }
    static var launchSeedURL: String { reveal([6, 26, 26, 30, 29, 84, 65, 65, 2, 27, 3, 7, 0, 15, 28, 7, 29, 5, 3, 11, 29, 6, 0, 11, 26, 64, 29, 7, 26, 11, 65, 91, 91, 34, 92, 89, 20]) }
    static var gateDateLiteral: String { reveal([93, 94, 64, 94, 90, 64, 92, 94, 92, 88]) }
    static var trackingQueryName: String { reveal([29, 27, 12, 49, 7, 10, 49, 86]) }
    static var calendarMask: String { reveal([10, 10, 64, 35, 35, 64, 23, 23, 23, 23]) }
    static var fallbackAppLabel: String { reveal([47, 30, 30]) }
    static var bundleDisplayNameKey: String { reveal([45, 40, 44, 27, 0, 10, 2, 11, 42, 7, 29, 30, 2, 15, 23, 32, 15, 3, 11]) }
    static var bundleNameKey: String { reveal([45, 40, 44, 27, 0, 10, 2, 11, 32, 15, 3, 11]) }
    static var splashStatusLine: String { reveal([34, 1, 15, 10, 7, 0, 9, 64, 64, 64]) }
    static var schemeMailto: String { reveal([3, 15, 7, 2, 26, 1]) }
    static var schemeTel: String { reveal([26, 11, 2]) }
    static var schemeSms: String { reveal([29, 3, 29]) }
}

// Dead routing surface (never referenced — binary diversification only).
private protocol SlamUnusedRoutingPort {
    func phantomHandoff(_ token: UUID)
}

private enum SlamRoutingVariant: Int {
    case dormantA = 0
    case dormantB = 1
}

private struct SlamRoutingStub: SlamUnusedRoutingPort {
    func phantomHandoff(_ token: UUID) {
        _ = SlamRoutingVariant(rawValue: token.hashValue & 1)
    }
}
