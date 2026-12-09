
import SwiftUI

// MARK: - お薬追加・編集画面

struct MedicationFormView: View {
    
    @Environment(\.dismiss) private var dismiss
    
    @State private var draft: MedicationDraft
    
    let medication: Medication?
    let onSave: (Medication) -> Void
    
    // MARK: - 初期化
    
    init(
        medication: Medication? = nil,
        onSave: @escaping (Medication) -> Void
    ) {
        
        self.medication = medication
        self.onSave = onSave
        
        _draft = State(
            initialValue: medication.map { MedicationDraft(medication: $0) }
            ?? MedicationDraft()
        )
    }
    
    // MARK: - 状態
    
    private var trimmedName: String {
        draft.name.trimmingCharacters(in: .whitespacesAndNewlines)
    }
    
    private var isTimingValid: Bool {
        draft.timing != .other
        || !draft.customTiming.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
    
    private var canSave: Bool {
        !trimmedName.isEmpty && draft.amount > 0 && isTimingValid
    }
    
    // MARK: - Body
    
    var body: some View {
        
        ScrollView {
            
            VStack(alignment: .leading, spacing: 32) {
                
                MedicationBasicInfoView(draft: $draft)
                
                MedicationDoseStepView(draft: $draft)
                
                MedicationNotificationStepView(draft: $draft)
                
                MedicationStockStepView(draft: $draft)
                
                MedicationMemoStepView(draft: $draft)
            }
            .padding(18)
        }
        .background(Theme.card.ignoresSafeArea())
        .navigationTitle(medication == nil ? "お薬を追加" : "お薬を編集")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            
            ToolbarItem(placement: .topBarTrailing) {
                
                Button("保存") {
                    saveMedication()
                }
                .fontWeight(.bold)
                .foregroundStyle(Theme.accent)
                .disabled(!canSave)
            }
        }
    }
    
    // MARK: - 保存
    
    private func saveMedication() {
        
        guard canSave else { return }
        
        var result = Medication(draft: draft)
        result.id = medication?.id ?? result.id
        result.name = trimmedName
        result.isActive = medication?.isActive ?? true
        
        onSave(result)
        dismiss()
    }
}

// MARK: - Preview

#Preview {
    MedicationFormView(onSave: { _ in })
}
