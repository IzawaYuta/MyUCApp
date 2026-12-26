
import SwiftUI
import SwiftData

// MARK: - STEP 4 在庫管理

struct MedicationStockStepView: View {
    
    @Binding var draft: MedicationDraft
    
    var body: some View {
        
        MedicationStepContainer(
            title: "在庫管理",
            subtitle: "現在の在庫数と、残量を知らせる通知を設定します"
        ) {
            MedicationStockFields(draft: $draft)
        }
    }
}

// MARK: - 入力欄(STEP 4 と詳細画面の編集で共通)

struct MedicationStockFields: View {
    
    @Binding var draft: MedicationDraft
    
    @Query(sort: \MedicationUnit.sortOrder) private var units: [MedicationUnit]
    
    /// 在庫の単位の名前。服用の単位と同じ(見つからないときは、先頭の単位)
    private var stockUnitName: String {
        (units.first { $0.id == draft.doseUnitID } ?? units.first)?.name ?? ""
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            
            Toggle(
                "在庫管理を使用する",
                isOn: $draft.isStockManagementEnabled
            )
            .tint(Theme.accent)
            
            if draft.isStockManagementEnabled {
                
                stockAmountSection
                
                Divider()
                    .overlay(Theme.line)
                
                stockNotificationSection
            }
        }
    }
    
    // MARK: - 現在の在庫
    
    private var stockAmountSection: some View {
        
        VStack(alignment: .leading, spacing: 12) {
            
            MedicationStepSectionTitle(title: "現在の在庫", required: false)
            
            HStack(spacing: 12) {
                
                MedicationNumberField(
                    placeholder: "0",
                    value: $draft.stockAmount
                )
                
                Text(stockUnitName)
                    .font(.system(size: 15))
                    .foregroundStyle(Theme.secondaryText)
            }
        }
    }
    
    // MARK: - 在庫通知
    
    private var stockNotificationSection: some View {
        
        VStack(alignment: .leading, spacing: 16) {
            
            VStack(alignment: .leading, spacing: 5) {
                
                Toggle(
                    "在庫通知を使用する",
                    isOn: $draft.isStockAlertEnabled
                )
                .tint(Theme.accent)
                
                Text("設定した残量以下になると通知でお知らせします。")
                    .font(.caption2)
                    .foregroundStyle(Color.gray)
            }
            
            if draft.isStockAlertEnabled {
                alertAmountField
            }
        }
    }
    
    private var alertAmountField: some View {
        
        VStack(alignment: .leading, spacing: 12) {
            
            MedicationStepSectionTitle(title: "通知する残量", required: false)
            
            HStack(spacing: 12) {
                
                MedicationNumberField(
                    placeholder: "10",
                    value: $draft.stockAlertAmount
                )
                
                Text(stockUnitName)
                    .font(.system(size: 15))
                    .foregroundStyle(Theme.secondaryText)
            }
        }
    }
}

// MARK: - Preview

#Preview("STEP 4 - 在庫管理") {
    MedicationStockPreview()
        .modelContainer(makeUnitPreviewContainer())
}

private struct MedicationStockPreview: View {
    
    @State private var draft = MedicationDraft(
        isStockManagementEnabled: true,
        stockAmount: 30,
        isStockAlertEnabled: true,
        stockAlertAmount: 10
    )
    
    var body: some View {
        MedicationStockStepView(draft: $draft)
    }
}
