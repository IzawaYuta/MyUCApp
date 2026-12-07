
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
                
                // MARK: 現在の在庫
                
                VStack(alignment: .leading, spacing: 12) {
                    
                    MedicationStepSectionTitle(
                        title: "1/2 現在の在庫",
                        required: false
                    )
                    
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
                        .padding(.horizontal, 16)
                        .frame(height: 56)
                        .background(
                            Theme.chipGray,
                            in: RoundedRectangle(cornerRadius: 14)
                        )
                        
                        MedicationUnitPicker(
                            selectedUnit: $draft.stockUnit,
                            units: $draft.units
                        )
                        .frame(height: 56)
                    }
                }
                
                Divider()
                    .overlay(Theme.line)
                
                // MARK: 在庫通知
                
                VStack(alignment: .leading, spacing: 16) {
                    
                    VStack(alignment: .leading, spacing: 5) {
                        Toggle(
                            "2/2 在庫通知を使用する",
                            isOn: $draft.isStockNotificationEnabled
                        )
                        .tint(Theme.accent)
                        
                        Text("設定した残量以下になると通知でお知らせします。")
                            .font(.caption2)
                            .foregroundStyle(Color.gray)
                    }
                    
                    if draft.isStockNotificationEnabled {
                        
                        VStack(alignment: .leading, spacing: 12) {
                            
                            MedicationStepSectionTitle(
                                title: "通知する残量",
                                required: false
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
                                .padding(.horizontal, 16)
                                .frame(height: 56)
                                .background(
                                    Theme.chipGray,
                                    in: RoundedRectangle(cornerRadius: 14)
                                )
                                
                                Text(draft.stockUnit)
                                    .font(.system(size: 15))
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
    
    @State private var draft = MedicationDraft(
        stockAmount: 30,
        stockUnit: "錠",
        stockAlertAmount: 10,
        isStockNotificationEnabled: true
    )
    
    var body: some View {
        MedicationStockStepView(draft: $draft)
    }
}
