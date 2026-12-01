
import SwiftUI

struct CustomBackground: View {
    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height

            ZStack {
                Color.black

                // 右上の円
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                Color(red: 0.25, green: 0.52, blue: 0.20),
                                Color(red: 0.12, green: 0.32, blue: 0.12),
                                Color(red: 0.04, green: 0.12, blue: 0.05)
                            ],
                            center: UnitPoint(x: 0.75, y: 0.15),
                            startRadius: 0,
                            endRadius: w * 0.9
                        )
                    )
                    .frame(width: w * 1.6, height: w * 1.6)
                    .blur(radius: 60)
                    .position(x: w * 0.88, y: h * 0.06)

                // 左下の円
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                Color(red: 0.25, green: 0.52, blue: 0.20),
                                Color(red: 0.15, green: 0.2, blue: 0.1),
                                Color(red: 0.04, green: 0.06, blue: 0.03)
                            ],
                            center: UnitPoint(x: 0.25, y: 0.85),
                            startRadius: 0,
                            endRadius: w * 0.9
                        )
                    )
                    .frame(width: w * 1.6, height: w * 1.6)
                    .blur(radius: 60)
                    .position(x: w * 0.12, y: h * 0.94)
            }
            .frame(width: w, height: h)
            .clipped()
        }
        .ignoresSafeArea()
    }
}

#Preview {
    CustomBackground()
}
