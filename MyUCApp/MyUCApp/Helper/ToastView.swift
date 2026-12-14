
import SwiftUI

// MARK: - トーストの見た目

struct ToastView: View {
    let systemImage: String
    let message: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: systemImage)
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(color)
            
            Text(message)
                .font(.system(size: 15, weight: .bold))
                .foregroundStyle(.white)
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 12)
        .background(Capsule().fill(Color.black.opacity(1)))
        .overlay(
            Capsule()
                .strokeBorder(color.opacity(0.6), lineWidth: 1)
        )
        .accessibilityElement(children: .combine)
    }
}

// MARK: - 表示と自動で消える動き

private struct ToastModifier: ViewModifier {
    @Binding var isPresented: Bool
    let systemImage: String
    let message: String
    let color: Color
    let duration: Double
    
    func body(content: Content) -> some View {
        content
            .overlay(alignment: .top) {
                if isPresented {
                    ToastView(
                        systemImage: systemImage,
                        message: message,
                        color: color
                    )
                    .padding(.top, 8)
                    .transition(.move(edge: .top).combined(with: .opacity))
                    .task {
                        try? await Task.sleep(for: .seconds(duration))
                        isPresented = false
                    }
                }
            }
            .animation(.spring(response: 0.35, dampingFraction: 0.85), value: isPresented)
    }
}

// MARK: - 使い方: .toast(isPresented:systemImage:message:color:)

extension View {
    func toast(
        isPresented: Binding<Bool>,
        systemImage: String,
        message: String,
        color: Color,
        duration: Double = 2.0
    ) -> some View {
        modifier(
            ToastModifier(
                isPresented: isPresented,
                systemImage: systemImage,
                message: message,
                color: color,
                duration: duration
            )
        )
    }
}

// MARK: - プレビュー

#Preview {
    ToastPreview()
}

private struct ToastPreview: View {
    @State private var showSuccess = false
    
    var body: some View {
        VStack(spacing: 20) {
            Button("成功のトースト") { showSuccess = true }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        /// 使い方
        .toast(
            isPresented: $showSuccess,
            systemImage: "checkmark.circle.fill",
            message: "記録しました",
            color: .green,
            duration: 3.0
        )
    }
}
