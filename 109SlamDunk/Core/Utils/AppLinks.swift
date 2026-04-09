import Foundation

enum AppLink: String {
    case privacyPolicy = "https://www.termsfeed.com/live/cbe534df-d095-4387-9cc1-9b2bdfb0840c"
    case termsOfUse = "https://www.termsfeed.com/live/45dc5281-4b77-40ad-83c1-16862c1a10d8"

    var url: URL? {
        URL(string: rawValue)
    }
}

