import Foundation

extension Double {
    /// Formats a 0…100 style value as a percentage label (e.g. `62.5%`). Avoids `String(format:)` / `CVarArg` mismatches on newer OS versions.
    func slamPercentDisplay(fractionDigits: Int = 1) -> String {
        formatted(
            .number
                .precision(.fractionLength(fractionDigits))
        ) + "%"
    }
}
