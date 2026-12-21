
import SwiftUI
import SwiftData

// MARK: - お薬追加フロー

struct MedicationAddFlowView: View {
    
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    
    @Query(sort: \MedicationUnit.sortOrder) private var units: [MedicationUnit]
    
    @State private var draft = MedicationDraft()
    @State private var currentStep = 0
    @State private var saveErrorMessage: String?
    
    private let stepTitles = [
        "お薬の基本情報",
        "服用量・タイミング",
        "服用通知",
        "在庫管理",
        "メモ"
    ]
    
    /// 登録したあとに呼ぶ(保存は、この画面の中で済ませています)
    var onSave: () -> Void = {}
    
    // MARK: 状態
    
    private var stepCount: Int { stepTitles.count }
    
    private var isFirstStep: Bool { currentStep == 0 }
    
    private var isLastStep: Bool { currentStep == stepCount - 1 }
    
    private var isNextDisabled: Bool {
        
        switch currentStep {
            
        case 0:
            return isBlank(draft.name)
            
        case 1:
            return draft.doseAmount <= 0
            || (draft.timing == .other && isBlank(draft.customTiming))
            
        default:
            return false
        }
    }
    
    private func isBlank(_ text: String) -> Bool {
        text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
    
    private var isShowingSaveError: Binding<Bool> {
        Binding(
            get: { saveErrorMessage != nil },
            set: { if !$0 { saveErrorMessage = nil } }
        )
    }
    
    // MARK: Body
    
    var body: some View {
        
        NavigationStack {
            
            VStack(spacing: 24) {
                progressHeader
                stepContent
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                actionButtons
            }
            .padding(18)
            .background(Theme.card.ignoresSafeArea())
            .navigationTitle("お薬を追加")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                
                ToolbarItem(placement: .topBarLeading) {
                    
                    Button("閉じる") {
                        dismiss()
                    }
                    .foregroundStyle(Theme.accent)
                }
            }
            .alert("登録できません", isPresented: isShowingSaveError) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(saveErrorMessage ?? "")
            }
        }
    }
    
    // MARK: - STEP表示
    
    private var progressHeader: some View {
        
        VStack(alignment: .leading, spacing: 10) {
            
            Text("STEP \(currentStep + 1) / \(stepCount)")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Theme.accentDark)
            
            HStack(spacing: 5) {
                
                ForEach(0..<stepCount, id: \.self) { index in
                    
                    Capsule()
                        .fill(index <= currentStep ? Theme.accent : Theme.chipGray)
                        .frame(height: 5)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    // MARK: - STEP画面
    
    @ViewBuilder
    private var stepContent: some View {
        
        switch currentStep {
            
        case 0:
            MedicationBasicInfoView(draft: $draft)
            
        case 1:
            MedicationDoseStepView(draft: $draft)
            
        case 2:
            MedicationNotificationStepView(draft: $draft)
            
        case 3:
            MedicationStockStepView(draft: $draft)
            
        case 4:
            MedicationMemoStepView(draft: $draft)
            
        default:
            EmptyView()
        }
    }
    
    // MARK: - 操作ボタン
    
    private var actionButtons: some View {
        
        HStack(spacing: 12) {
            
            if !isFirstStep {
                
                MedicationFlowButton(title: "戻る", kind: .secondary) {
                    currentStep -= 1
                }
            }
            
            MedicationFlowButton(
                title: isLastStep ? "登録する" : "次へ",
                kind: .primary,
                action: nextStep
            )
            .disabled(isNextDisabled)
            .opacity(isNextDisabled ? 0.5 : 1)
        }
    }
    
    // MARK: - 次のSTEPへ・登録
    
    private func nextStep() {
        
        guard isLastStep else {
            currentStep += 1
            return
        }
        
        save()
    }
    
    private func save() {
        
        var draft = draft
        
        // 単位を選んでいない場合は、ピッカーに表示されている先頭の単位にする
        if draft.doseUnitID == nil { draft.doseUnitID = units.first?.id }
        if draft.stockUnitID == nil { draft.stockUnitID = units.first?.id }
        
        // 書き込む前に確認する(問題があるお薬を、保存先に入れないため)
        if let error = draft.validationErrors.first {
            saveErrorMessage = error.message
            return
        }
        
        let medication = Medication(name: draft.name)
        draft.apply(to: medication, in: modelContext)
        modelContext.insert(medication)
        
        let context = modelContext
        Task { await MedicationNotificationScheduler.reschedule(in: context) }
        
        onSave()
        dismiss()
    }
}

// MARK: - Preview

#Preview("お薬追加フロー") {
    MedicationAddFlowView()
        .modelContainer(makeUnitPreviewContainer())
}
