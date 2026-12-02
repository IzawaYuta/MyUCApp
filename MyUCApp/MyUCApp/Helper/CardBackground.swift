
import SwiftUI

struct CardBackground: ViewModifier {
    var cornerRadius: CGFloat = 28
    var fill: Color = Color(white: 0.11)

    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(fill)
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(Color.white.opacity(0.08), lineWidth: 1)
            )
    }
}

extension View {
    func cardBackground(cornerRadius: CGFloat = 28, fill: Color = Color(white: 0.11)) -> some View {
        modifier(CardBackground(cornerRadius: cornerRadius, fill: fill))
    }
}
