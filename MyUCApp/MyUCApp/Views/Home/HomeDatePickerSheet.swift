
import SwiftUI

// MARK: - 日付を選ぶシート

/// ホームの日付を、カレンダーから選びます。
/// 選んだ日付は、すぐ `date` に反映されます。「完了」でシートを閉じます。
struct HomeDatePickerSheet: View {

    @Environment(\.dismiss) private var dismiss

    @Binding var date: Date

    var body: some View {

        NavigationStack {

            VStack {

                DatePicker(
                    "日付",
                    selection: $date,
                    displayedComponents: .date
                )
                .datePickerStyle(.graphical)
                .tint(Theme.accent)
                .environment(\.locale, Locale(identifier: "ja_JP"))
                .padding(.horizontal, 12)

                Spacer(minLength: 0)
            }
            .background(Theme.card.ignoresSafeArea())
            .navigationTitle("日付を選ぶ")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {

                ToolbarItem(placement: .topBarLeading) {
                    Button("今日") {
                        date = Date()
                    }
                    .foregroundStyle(Theme.accent)
                }

                ToolbarItem(placement: .topBarTrailing) {
                    Button("完了") {
                        dismiss()
                    }
                    .fontWeight(.bold)
                    .foregroundStyle(Theme.accent)
                }
            }
        }
        .presentationDetents([.medium])
        .presentationDragIndicator(.visible)
    }
}

// MARK: - Preview

#Preview("日付を選ぶ") {
    HomeDatePickerSheetPreview()
}

private struct HomeDatePickerSheetPreview: View {

    @State private var date = Date()

    var body: some View {
        HomeDatePickerSheet(date: $date)
    }
}
