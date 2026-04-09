import SwiftUI

struct SlamCardModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [Color.white, Color.slamAccent.opacity(0.04)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(Color.slamAccent.opacity(0.10), lineWidth: 1)
            )
            .shadow(color: Color.black.opacity(0.08), radius: 10, x: 0, y: 6)
            .shadow(color: Color.slamAccent.opacity(0.08), radius: 4, x: 0, y: 2)
    }
}

extension View {
    func slamCardStyle() -> some View {
        modifier(SlamCardModifier())
    }
}

