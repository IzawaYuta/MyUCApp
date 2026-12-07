
import SwiftUI

// MARK: - お薬登録 STEP 共通レイアウト

struct MedicationStepContainer<Content: View>: View {
    
    let title: String
    let subtitle: String
    @ViewBuilder let content: Content
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                
                // MARK: タイトル
                
                VStack(alignment: .leading, spacing: 6) {
                    Text(title)
                        .font(.system(size: 20, weight: .bold))
                        .foregroundStyle(Theme.primaryText)
                    
                    Text(subtitle)
                        .font(.system(size: 13))
                        .foregroundStyle(Theme.secondaryText)
                }
                
                // MARK: 入力コンテンツ
                
                content
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.vertical, 8)
        }
    }
}

// MARK: - セクション見出し

struct MedicationStepSectionTitle: View {
    
    let title: String
    let required: Bool
    
    var body: some View {
        HStack(alignment: .center, spacing: 10) {
            Text(title)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(Theme.primaryText)
            
            if required {
                Text("必須")
                    .font(.system(size: 12))
                    .foregroundStyle(Color.red)
            }
        }
    }
}

// MARK: - チップ風の背景

extension View {
    
    /// `Theme.chipGray` の背景 + 角丸を付ける(入力欄・カード・行などで共通)
    func chipBackground(cornerRadius: CGFloat = 14) -> some View {
        background(
            Theme.chipGray,
            in: RoundedRectangle(cornerRadius: cornerRadius)
        )
    }
}

// MARK: - 数値入力欄

struct MedicationNumberField: View {
    
    let placeholder: String
    @Binding var value: Double
    
    var body: some View {
        TextField(placeholder, value: $value, format: .number)
            .keyboardType(.decimalPad)
            .font(.system(size: 18, weight: .semibold))
            .foregroundStyle(Theme.primaryText)
            .multilineTextAlignment(.trailing)
            .padding(.horizontal, 16)
            .frame(height: 56)
            .chipBackground()
    }
}

// MARK: - Preview

#Preview("数値入力欄") {
    MedicationNumberField(
        placeholder: "1",
        value: .constant(1)
    )
    .padding()
}

// MARK: - 数値 + 単位入力

struct MedicationAmountField: View {
    
    let placeholder: String
    @Binding var amount: Double
    @Binding var unit: String
    @Binding var units: [String]
    
    var body: some View {
        HStack(spacing: 12) {
            MedicationNumberField(
                placeholder: placeholder,
                value: $amount
            )
            
            MedicationUnitPicker(
                selectedUnit: $unit,
                units: $units
            )
            .frame(height: 56)
        }
    }
}

// MARK: - Preview

#Preview("数値 + 単位入力") {
    MedicationAmountFieldPreview()
}

private struct MedicationAmountFieldPreview: View {
    
    @State private var amount: Double = 1
    @State private var unit = "錠"
    @State private var units = ["錠", "包", "個", "ml", "mg", "g", "滴"]
    
    var body: some View {
        MedicationAmountField(
            placeholder: "1",
            amount: $amount,
            unit: $unit,
            units: $units
        )
        .padding()
    }
}

// MARK: - STEP 操作ボタン(戻る / 次へ)

struct MedicationFlowButton: View {
    
    enum Kind {
        case secondary
        case primary
    }
    
    let title: String
    let kind: Kind
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(foregroundStyle)
                .frame(maxWidth: .infinity)
                .padding(16)
                .background(
                    backgroundStyle,
                    in: RoundedRectangle(cornerRadius: 14)
                )
        }
        .buttonStyle(.plain)
    }
    
    private var foregroundStyle: AnyShapeStyle {
        switch kind {
        case .secondary:
            return AnyShapeStyle(Theme.primaryText)
        case .primary:
            return AnyShapeStyle(Color.white)
        }
    }
    
    private var backgroundStyle: AnyShapeStyle {
        switch kind {
        case .secondary:
            return AnyShapeStyle(Theme.chipGray)
        case .primary:
            return AnyShapeStyle(Theme.accent)
        }
    }
}

// MARK: - Preview

#Preview("STEP 操作ボタン") {
    HStack(spacing: 12) {
        MedicationFlowButton(title: "戻る", kind: .secondary) {}
        MedicationFlowButton(title: "次へ", kind: .primary) {}
    }
    .padding()
}
