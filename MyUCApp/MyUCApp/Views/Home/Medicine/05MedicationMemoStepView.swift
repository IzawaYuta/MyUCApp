
import SwiftUI

// MARK: - STEP 5 メモ

struct MedicationMemoStepView: View {

    @Binding var draft: MedicationDraft

    var body: some View {

        MedicationStepContainer(
            title: "1/1 メモ",
            subtitle: "お薬についての補足情報を登録できます"
        ) {

            VStack(alignment: .leading, spacing: 12) {

                MedicationStepSectionTitle(title: "メモ", required: false)

                ZStack(alignment: .topLeading) {

                    RoundedRectangle(cornerRadius: 14)
                        .fill(Theme.chipGray)

                    if draft.memo.isEmpty {

                        Text("服用時の注意点や、医師からの指示など")
                            .font(.system(size: 14))
                            .foregroundStyle(Theme.secondaryText)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 14)
                    }

                    TextEditor(text: $draft.memo)
                        .font(.system(size: 14))
                        .foregroundStyle(Theme.primaryText)
                        .scrollContentBackground(.hidden)
                        .padding(8)
                        .frame(minHeight: 180)
                }
            }
        }
    }
}

// MARK: - Preview

#Preview("STEP 5 - メモ") {
    MedicationMemoStepView(
        draft: .constant(MedicationDraft())
    )
}
