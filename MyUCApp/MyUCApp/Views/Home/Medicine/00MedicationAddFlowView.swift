
import SwiftUI
import UIKit

// MARK: - お薬入力データ

struct MedicationDraft {
    
    var image: UIImage? = nil
    var name: String = ""
    
    var amount: Double = 1
    var unit: String = "錠"
    var units: [String] = ["錠", "包", "個", "ml", "mg", "g", "滴"]
    var timing: MedicationTiming = .afterMeal
    var customTiming: String = ""
    
    var notifications: [MedicationNotification] = []
    
    var isStockManagementEnabled: Bool = false
    var stockAmount: Double = 0
    var stockUnit: String = "錠"
    var stockAlertAmount: Double = 0
    var isStockNotificationEnabled: Bool = false
    
    var memo: String = ""
}

//MARK: - 服用通知
struct MedicationNotification: Identifiable {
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
    
    var body: some View {
        
        NavigationStack {
            
            VStack(spacing: 24) {
                
                // MARK: STEP表示
                
                VStack(alignment: .leading, spacing: 10) {
                    
                    HStack {
                        
                        Text("STEP \(currentStep + 1) / 5")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(Theme.accentDark)
                        
                        Spacer()
                    }
                    
                    HStack(spacing: 5) {
                        
                        ForEach(0..<5, id: \.self) { index in
                            
                            Capsule()
                                .fill(
                                    index <= currentStep
                                    ? Theme.accent
                                    : Theme.chipGray
                                )
                                .frame(height: 5)
                        }
                    }
                }
                
                // MARK: STEP画面
                
                Group {
                    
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
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                
                // MARK: 操作ボタン
                
                HStack(spacing: 12) {
                    
                    if currentStep > 0 {
                        
                        Button {
                            currentStep -= 1
                        } label: {
                            
                            Text("戻る")
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundStyle(Theme.primaryText)
                                .frame(maxWidth: .infinity)
                                .padding(16)
                                .background(
                                    Theme.chipGray,
                                    in: RoundedRectangle(cornerRadius: 14)
                                )
                        }
                        .buttonStyle(.plain)
                    }
                    
                    Button {
                        nextStep()
                    } label: {
                        
                        Text(currentStep == 4 ? "登録する" : "次へ")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(16)
                            .background(
                                Theme.accent,
                                in: RoundedRectangle(cornerRadius: 14)
                            )
                    }
                    .buttonStyle(.plain)
                    .disabled(
                        currentStep == 0 &&
                        draft.name.trimmingCharacters(
                            in: .whitespacesAndNewlines
                        ).isEmpty
                    )
                    .opacity(
                        currentStep == 0 &&
                        draft.name.trimmingCharacters(
                            in: .whitespacesAndNewlines
                        ).isEmpty ? 0.5 : 1
                    )
                }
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
    
    // MARK: - 次のSTEPへ
    
    private func nextStep() {
        
        if currentStep < 4 {
            
            currentStep += 1
            
        } else {
            
            completedDraft = draft
            onComplete(draft)
            showDetail = true
        }
    }
}

// MARK: - Preview

#Preview("お薬追加フロー") {
    MedicationAddFlowView()
}
