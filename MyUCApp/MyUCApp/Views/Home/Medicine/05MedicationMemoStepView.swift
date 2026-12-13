
import SwiftUI

// MARK: - STEP 5 メモ

struct MedicationMemoStepView: View {
    
    @Binding var draft: MedicationDraft
    
    var body: some View {
        
        MedicationStepContainer(
            title: "メモ",
            subtitle: "お薬についての補足情報を登録できます"
        ) {
            MedicationMemoFields(draft: $draft)
        }
    }
}

// MARK: - 入力欄(STEP 5 と詳細画面の編集で共通)

struct MedicationMemoFields: View {
    
    @Binding var draft: MedicationDraft
    
    var body: some View {
        
        VStack(alignment: .leading, spacing: 12) {
            
            MedicationStepSectionTitle(title: "メモ", required: false)
            
            memoEditor
        }
    }
    
    // MARK: - メモ入力欄
    
    private var memoEditor: some View {
        
        ZStack(alignment: .topLeading) {
            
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
        .chipBackground()
    }
}

// MARK: - Preview

#Preview("STEP 5 - メモ") {
    MedicationMemoStepView(
        draft: .constant(MedicationDraft())
    )
}
