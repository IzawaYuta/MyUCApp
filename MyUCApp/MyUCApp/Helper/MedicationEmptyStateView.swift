
import SwiftUI

// MARK: - データがないときの表示

/// 一覧や履歴に、表示するものがないときに出す、共通の表示です。
/// お薬リスト、服用記録シート、服用履歴などで使います。
struct MedicationEmptyStateView: View {

    let title: String
    var systemImage: String = "pills"
    var description: String? = nil

    var body: some View {
        ContentUnavailableView(
            title,
            systemImage: systemImage,
            description: description.map { Text($0) }
        )
        .padding(.top, 40)
    }
}

// MARK: - Preview

#Preview("データがないときの表示") {
    VStack {
        MedicationEmptyStateView(
            title: "お薬が登録されていません",
            description: "右上の＋からお薬を追加できます"
        )

        MedicationEmptyStateView(title: "履歴（お薬）がありません")
    }
}
