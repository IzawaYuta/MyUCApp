
import SwiftUI
import UIKit

// MARK: - お薬入力データ

// お薬登録画面で入力した情報を、確定するまで一時的に保管する
struct MedicationDraft {
    
    var image: UIImage? = nil
    var name: String = ""
    
    var amount: Double = 1
    var unit: String = "錠"
    var units: [String] = ["錠", "包", "個", "ml", "mg", "g", "滴"] {
        didSet { syncSelectedUnits(from: oldValue) }
    }
    var timing: MedicationTiming = .afterMeal
    var customTiming: String = ""
    
    var notifications: [MedicationNotification] = []
    
    var isStockManagementEnabled: Bool = false
    var stockAmount: Double = 0
    var stockUnit: String = "錠"
    var stockAlertAmount: Double = 0
    var isStockNotificationEnabled: Bool = false
    
    var memo: String = ""
    
    /// 単位の一覧が変わったとき、選ばれている単位を合わせる
    private mutating func syncSelectedUnits(from oldUnits: [String]) {
        
        // 名前の変更: 同じ位置の単位が書き換わったら、選ばれている単位も新しい名前にする
        if oldUnits.count == units.count {
            for (oldUnit, newUnit) in zip(oldUnits, units) where oldUnit != newUnit {
                if unit == oldUnit { unit = newUnit }
                if stockUnit == oldUnit { stockUnit = newUnit }
            }
        }
        
        // 削除: 選ばれていた単位が一覧になければ、先頭の単位に切り替える
        guard let firstUnit = units.first else { return }
        
        if !units.contains(unit) { unit = firstUnit }
        if !units.contains(stockUnit) { stockUnit = firstUnit }
    }
}

// MARK: - 服用通知

struct MedicationNotification: Identifiable, Hashable {
    var id = UUID()
    var title: String
    var time: Date
}

// MARK: - お薬追加フロー

struct MedicationAddFlowView: View {
    
    @Environment(\.dismiss) private var dismiss
    
    @State private var draft = MedicationDraft()
    @State private var currentStep = 0
    
    @State private var showDetail = false
    @State private var completedDraft: MedicationDraft?
    
    private let stepTitles = [
        "お薬の基本情報",
        "服用量・タイミング",
        "服用通知",
        "在庫管理",
        "メモ"
    ]
    
    var onComplete: (MedicationDraft) -> Void = { _ in }
    
    // MARK: 状態
    
    private var stepCount: Int { stepTitles.count }
    
    private var isFirstStep: Bool { currentStep == 0 }
    
    private var isLastStep: Bool { currentStep == stepCount - 1 }
    
    private var isNextDisabled: Bool {
        
        switch currentStep {
            
        case 0:
            return isBlank(draft.name)
            
        case 1:
            return draft.timing == .other && isBlank(draft.customTiming)
            
        default:
            return false
        }
    }
    
    private func isBlank(_ text: String) -> Bool {
        text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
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
            .navigationDestination(isPresented: $showDetail) {
                
                if let completedDraft {
                    MedicationDetailView(draft: completedDraft)
                }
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
    
    // MARK: - 次のSTEPへ
    
    private func nextStep() {
        
        guard isLastStep else {
            currentStep += 1
            return
        }
        
        completedDraft = draft
        onComplete(draft)
        showDetail = true
    }
}

// MARK: - Preview

#Preview("お薬追加フロー") {
    MedicationAddFlowView()
}
