
import SwiftUI
import SwiftData

// MARK: - STEP 2 服用量・タイミング

struct MedicationDoseStepView: View {
    
    @Binding var draft: MedicationDraft
    
    var body: some View {
        
        MedicationStepContainer(
            title: "服用量・タイミング",
            subtitle: "1回に服用する量とタイミングを設定します"
        ) {
            MedicationDoseFields(draft: $draft)
        }
    }
}

// MARK: - 入力欄(STEP 2 と詳細画面の編集で共通)

struct MedicationDoseFields: View {
    
    @Binding var draft: MedicationDraft
    
    var body: some View {
        
        VStack(alignment: .leading, spacing: 24) {
            amountSection
            timingSection
        }
    }
    
    // MARK: - 1回の服用量
    
    private var amountSection: some View {
        
        VStack(alignment: .leading, spacing: 12) {
            
            MedicationStepSectionTitle(title: "1回の服用量", required: false)
            
            MedicationAmountField(
                placeholder: "1",
                amount: $draft.doseAmount,
                unitID: $draft.doseUnitID,
                unitHorizontalPadding: 20
            )
        }
    }
    
    // MARK: - 服用タイミング
    
    private var timingSection: some View {
        
        VStack(alignment: .leading, spacing: 12) {
            
            MedicationStepSectionTitle(title: "服用タイミング", required: false)
            
            VStack(spacing: 0) {
                
                ForEach(MedicationTiming.allCases) { timing in
                    
                    timingRow(timing)
                    
                    if timing != MedicationTiming.allCases.last {
                        Divider()
                            .overlay(Theme.line)
                    }
                }
            }
            .padding(.horizontal, 16)
            .chipBackground()
        }
    }
    
    private func timingRow(_ timing: MedicationTiming) -> some View {
        
        let isSelected = draft.timing == timing
        
        return Group {
            
            Button {
                draft.timing = timing
            } label: {
                
                HStack {
                    
                    Text(timing.title)
                        .font(.system(size: 15))
                        .foregroundStyle(Theme.primaryText)
                    
                    Spacer()
                    
                    Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                        .foregroundStyle(isSelected ? Theme.accent : Theme.secondaryText)
                }
                .padding(.vertical, 15)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            
            if timing == .other && isSelected {
                
                TextField("その他", text: $draft.customTiming)
                    .font(.system(size: 14))
                    .foregroundStyle(Theme.primaryText)
                    .padding(14)
                    .background(
                        Theme.card,
                        in: RoundedRectangle(cornerRadius: 10)
                    )
                    .padding(.bottom, 12)
            }
        }
    }
}

// MARK: - Preview

#Preview("STEP 2 - 服用量・タイミング") {
    MedicationDosePreview()
        .modelContainer(makeUnitPreviewContainer())
}

private struct MedicationDosePreview: View {
    
    @State private var draft = MedicationDraft()
    
    var body: some View {
        MedicationDoseStepView(draft: $draft)
    }
}
