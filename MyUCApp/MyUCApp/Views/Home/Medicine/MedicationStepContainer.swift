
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
            .padding(.horizontal, 4)
        }
        .padding(.horizontal, -4)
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
            
            badge
        }
    }
    
    private var badge: some View {
        Text(required ? "必須" : "任意")
            .font(.system(size: 11, weight: .semibold))
            .foregroundStyle(required ? AnyShapeStyle(Color.red) : AnyShapeStyle(Theme.secondaryText))
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .background(
                required ? AnyShapeStyle(Color.red.opacity(0.12)) : AnyShapeStyle(Theme.chipGray),
                in: RoundedRectangle(cornerRadius: 4)
            )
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
    var unitHorizontalPadding: CGFloat = 20
    
    var body: some View {
        HStack(spacing: 12) {
            MedicationNumberField(
                placeholder: placeholder,
                value: $amount
            )
            
            MedicationUnitPicker(
                selectedUnit: $unit,
                units: $units,
                horizontalPadding: unitHorizontalPadding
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

// MARK: - 前後の空白・等幅フォントTextField再利用

struct MedicationInputRules: OptionSet {
    
    let rawValue: Int
    
    /// 入力の確定時に、前後の空白と改行を取り除く
    static let trimmed = MedicationInputRules(rawValue: 1 << 0)
    
    /// 数字と小数点だけを入力できる数値文字列にする(等幅フォント・数字キーボード)
    static let numeric = MedicationInputRules(rawValue: 1 << 1)
}

// MARK: - 入力ルールの修飾子

private struct MedicationInputModifier: ViewModifier {
    
    @Binding var text: String
    let rules: MedicationInputRules
    
    @FocusState private var isFocused: Bool
    
    @ViewBuilder
    func body(content: Content) -> some View {
        
        if rules.contains(.numeric) {
            
            base(content)
                .keyboardType(.decimalPad)
                .fontDesign(.monospaced)
            
        } else {
            base(content)
        }
    }
    
    private func base(_ content: Content) -> some View {
        
        content
            .focused($isFocused)
            .onChange(of: isFocused) { _, isFocused in
                if !isFocused { commit() }
            }
            .onSubmit {
                commit()
            }
            .onChange(of: text) { _, newValue in
                guard rules.contains(.numeric) else { return }
                
                let filtered = numericString(from: newValue)
                if filtered != newValue {
                    text = filtered
                }
            }
    }
    
    // MARK: - 入力の確定
    
    private func commit() {
        
        guard rules.contains(.trimmed) else { return }
        
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed != text {
            text = trimmed
        }
    }
    
    // MARK: - 数値文字列
    
    /// 0〜9 と、最初の1つの小数点だけを残す
    private func numericString(from string: String) -> String {
        
        var hasDecimalPoint = false
        
        return String(string.filter { character in
            
            if ("0"..."9").contains(character) {
                return true
            }
            
            if character == ".", !hasDecimalPoint {
                hasDecimalPoint = true
                return true
            }
            
            return false
        })
    }
}

// MARK: - TextField に付ける

extension View {
    
    /// 文字列の `TextField` に入力ルールを付ける
    ///
    /// - `.trimmed`: 入力の確定時(Return・入力欄から離れたとき)に前後の空白を削除する
    /// - `.numeric`: 数字と小数点だけの数値文字列にし、等幅フォントと数字キーボードにする
    /// - 両方を指定することもできる
    func inputRules(
        _ rules: MedicationInputRules,
        text: Binding<String>
    ) -> some View {
        modifier(MedicationInputModifier(text: text, rules: rules))
    }
}

// MARK: - Preview

#Preview("入力ルール") {
    MedicationInputRulesPreview()
}

private struct MedicationInputRulesPreview: View {
    
    @State private var name = ""
    @State private var amount = ""
    
    var body: some View {
        
        VStack(alignment: .leading, spacing: 16) {
            
            TextField("前後の空白を削除", text: $name)
                .inputRules([.trimmed], text: $name)
                .padding(16)
                .chipBackground()
            
            TextField("数値文字列", text: $amount)
                .inputRules([.numeric], text: $amount)
                .font(.system(size: 18, weight: .semibold))
                .padding(16)
                .chipBackground()
            
            Text("name: [\(name)]")
            Text("amount: [\(amount)]")
        }
        .padding()
    }
}
