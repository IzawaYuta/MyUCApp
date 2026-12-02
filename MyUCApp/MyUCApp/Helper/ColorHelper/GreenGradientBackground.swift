
import SwiftUI

struct GreenGradientBackground: View {
    var body: some View {
        RadialGradient(
            colors: [
                Color(hex: 0x436A3B),   // 上
                Color(hex: 0xF1F1F1)    // 下
            ],
            center: .bottom,
            startRadius: 0,
            endRadius: 600
        )
        .ignoresSafeArea()
    }
}

#Preview {
    GreenGradientBackground()
}
