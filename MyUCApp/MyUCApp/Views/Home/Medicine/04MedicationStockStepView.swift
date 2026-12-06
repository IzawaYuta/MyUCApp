
import SwiftUI

// MARK: - STEP 4 在庫管理

struct MedicationStockStepView: View {
    
    @Binding var draft: MedicationDraft
    
    var body: some View {
        
        MedicationStepContainer(
            title: "在庫管理",
            subtitle: "現在の在庫数と、残量を知らせる通知を設定します"
        ) {
            
            VStack(alignment: .leading, spacing: 24) {
                
                // MARK: 在庫管理設定
                
                Toggle(
                    "在庫管理を使用する",
                    isOn: $draft.isStockManagementEnabled
                )
                .tint(Theme.accent)
                
                if draft.isStockManagementEnabled {
                    
                    // MARK: 現在の在庫
                    
                    VStack(alignment: .leading, spacing: 12) {
                        
                        MedicationStepSectionTitle(title: "現在の在庫", required: false)
                        
                        HStack(spacing: 12) {
                            
                            TextField(
                                "0",
                                value: $draft.stockAmount,
                                format: .number
                            )
                            .keyboardType(.decimalPad)
                            .font(.system(size: 18, weight: .semibold))
                            .multilineTextAlignment(.trailing)
                            .foregroundStyle(Theme.primaryText)
                            .padding(16)
                            .background(
                                Theme.chipGray,
                                in: RoundedRectangle(cornerRadius: 14)
                            )
                            
                            MedicationUnitPicker(
                                selectedUnit: $draft.stockUnit,
                                units: $draft.units
                            )
                        }
                    }
                    
                    Divider()
                        .overlay(Theme.line)
                    
                    // MARK: 在庫通知
                    
                    VStack(alignment: .leading, spacing: 16) {
                        
                        Toggle(
                            "在庫通知を使用する",
                            isOn: $draft.isStockNotificationEnabled
                        )
                        .tint(Theme.accent)
                        
                        if draft.isStockNotificationEnabled {
                            
                            VStack(alignment: .leading, spacing: 12) {
                                
                                MedicationStepSectionTitle(
                                    title: "通知する残量", required: false
                                )
                                
                                HStack(spacing: 12) {
                                    
                                    TextField(
                                        "10",
                                        value: $draft.stockAlertAmount,
                                        format: .number
                                    )
                                    .keyboardType(.decimalPad)
                                    .font(.system(size: 18, weight: .semibold))
                                    .multilineTextAlignment(.trailing)
                                    .foregroundStyle(Theme.primaryText)
                                    .padding(16)
                                    .background(
                                        Theme.chipGray,
                                        in: RoundedRectangle(cornerRadius: 14)
                                    )
                                    
                                    Text(draft.stockUnit)
                                        .font(.system(size: 15))
                                        .foregroundStyle(Theme.secondaryText)
                                }
                                
                                Text("在庫が設定した数量以下になったときに通知する想定です。")
                                    .font(.system(size: 12))
                                    .foregroundStyle(Theme.secondaryText)
                            }
                        }
                    }
                }
            }
        }
    }
}

// MARK: - Preview

#Preview("STEP 4 - 在庫管理") {
    MedicationStockPreview()
}

private struct MedicationStockPreview: View {
    
    @State private var draft = MedicationDraft()
    
    var body: some View {
        MedicationStockStepView(draft: $draft)
    }
}
