
import SwiftUI

// MARK: - STEP 2 服用量・タイミング

struct MedicationDoseStepView: View {
    
    @Binding var draft: MedicationDraft
    
    var body: some View {
        
        MedicationStepContainer(
            title: "服用量・タイミング",
            subtitle: "1回に服用する量とタイミングを設定します"
        ) {
            
            VStack(alignment: .leading, spacing: 24) {
                
                // MARK: 1回の服用量
                
                VStack(alignment: .leading, spacing: 12) {
                    
                    MedicationStepSectionTitle(title: "1/2 1回の服用量", required: false)
                    
                    HStack(spacing: 12) {
                        
                        TextField(
                            "1",
                            value: $draft.amount,
                            format: .number
                        )
                        .keyboardType(.decimalPad)
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(Theme.primaryText)
                        .multilineTextAlignment(.trailing)
                        .padding(.horizontal, 16)
                        .frame(height: 56)
                        .background(
                            Theme.chipGray,
                            in: RoundedRectangle(cornerRadius: 14)
                        )
                        
                        MedicationUnitPicker(
                            selectedUnit: $draft.unit,
                            units: $draft.units
                        )
                        .frame(height: 56)
                    }
                }
                
                // MARK: 服用タイミング
                
                VStack(alignment: .leading, spacing: 12) {
                    
                    MedicationStepSectionTitle(title: "2/2 服用タイミング", required: false)
                    
                    VStack(spacing: 0) {
                        
                        ForEach(
                            Array(MedicationTiming.allCases.enumerated()),
                            id: \.element.id
                        ) { index, timing in
                            
                            Button {
                                draft.timing = timing
                            } label: {
                                
                                HStack {
                                    
                                    Text(timing.title)
                                        .font(.system(size: 15))
                                        .foregroundStyle(Theme.primaryText)
                                    
                                    Spacer()
                                    
                                    if draft.timing == timing {
                                        Image(systemName: "checkmark.circle.fill")
                                            .foregroundStyle(Theme.accent)
                                    } else {
                                        Image(systemName: "circle")
                                            .foregroundStyle(Theme.secondaryText)
                                    }
                                }
                                .padding(.vertical, 15)
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                            
                            if timing == .other && draft.timing == .other {
                                
                                TextField(
                                    "その他",
                                    text: $draft.customTiming
                                )
                                .font(.system(size: 14))
                                .foregroundStyle(Theme.primaryText)
                                .padding(14)
                                .background(
                                    Theme.card,
                                    in: RoundedRectangle(cornerRadius: 10)
                                )
                                .padding(.bottom, 12)
                            }
                            
                            if index < MedicationTiming.allCases.count - 1 {
                                Divider()
                                    .overlay(Theme.line)
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                    .background(
                        Theme.chipGray,
                        in: RoundedRectangle(cornerRadius: 14)
                    )
                }
            }
        }
    }
}

// MARK: - Preview

#Preview("STEP 2 - 服用量・タイミング") {
    MedicationDosePreview()
}

private struct MedicationDosePreview: View {
    
    @State private var draft = MedicationDraft()
    
    var body: some View {
        MedicationDoseStepView(draft: $draft)
    }
}
