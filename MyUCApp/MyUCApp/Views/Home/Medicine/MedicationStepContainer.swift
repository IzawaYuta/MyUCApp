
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
    
    // MARK: 必須・任意のバッジ
    
    private var badge: some View {
        Text(required ? "必須" : "任意")
            .font(.system(size: 11, weight: .semibold))
            .foregroundStyle(badgeForeground)
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .background(
                badgeBackground,
                in: RoundedRectangle(cornerRadius: 4)
            )
    }
    
    private var badgeForeground: AnyShapeStyle {
        required
        ? AnyShapeStyle(Color.red)
        : AnyShapeStyle(Theme.secondaryText)
    }
    
    private var badgeBackground: AnyShapeStyle {
        required
        ? AnyShapeStyle(Color.red.opacity(0.12))
        : AnyShapeStyle(Theme.chipGray)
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
                .foregroundStyle(foreground)
                .frame(maxWidth: .infinity)
                .padding(16)
                .background(
                    background,
                    in: RoundedRectangle(cornerRadius: 14)
                )
        }
        .buttonStyle(.plain)
    }
    
    private var foreground: AnyShapeStyle {
        switch kind {
        case .secondary: AnyShapeStyle(Theme.primaryText)
        case .primary:   AnyShapeStyle(Color.white)
        }
    }
    
    private var background: AnyShapeStyle {
        switch kind {
        case .secondary: AnyShapeStyle(Theme.chipGray)
        case .primary:   AnyShapeStyle(Theme.accent)
        }
    }
}

// MARK: - 入力ルール(前後の空白の削除・等幅フォントの数値文字列)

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
    
    private var isTrimmed: Bool { rules.contains(.trimmed) }
    private var isNumeric: Bool { rules.contains(.numeric) }
    
    @ViewBuilder
    func body(content: Content) -> some View {
        
        if isNumeric {
            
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
                guard isNumeric else { return }
                
                let filtered = numericString(from: newValue)
                if filtered != newValue {
                    text = filtered
                }
            }
    }
    
    // MARK: 入力の確定
    
    private func commit() {
        
        guard isTrimmed else { return }
        
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed != text {
            text = trimmed
        }
    }
    
    // MARK: 数値文字列
    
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

// MARK: - Preview(共通部品まとめ)

#Preview("共通部品") {
    MedicationComponentsPreview()
}

private struct MedicationComponentsPreview: View {
    
    @State private var amount: Double = 1
    @State private var unit = "錠"
    @State private var units = ["錠", "包", "個", "ml", "mg", "g", "滴"]
    @State private var name = ""
    @State private var numberText = ""
    
    var body: some View {
        
        MedicationStepContainer(
            title: "共通部品",
            subtitle: "共通レイアウトとコンポーネントの確認用です"
        ) {
            
            VStack(alignment: .leading, spacing: 24) {
                
                section("セクション見出し") {
                    MedicationStepSectionTitle(title: "必須の項目", required: true)
                    MedicationStepSectionTitle(title: "任意の項目", required: false)
                }
                
                section("数値入力欄") {
                    MedicationNumberField(placeholder: "1", value: $amount)
                }
                
                section("数値 + 単位入力") {
                    MedicationAmountField(
                        placeholder: "1",
                        amount: $amount,
                        unit: $unit,
                        units: $units
                    )
                }
                
                section("入力ルール") {
                    
                    TextField("前後の空白を削除", text: $name)
                        .inputRules([.trimmed], text: $name)
                        .padding(16)
                        .chipBackground()
                    
                    TextField("数値文字列", text: $numberText)
                        .inputRules([.numeric], text: $numberText)
                        .font(.system(size: 18, weight: .semibold))
                        .padding(16)
                        .chipBackground()
                }
                
                section("STEP 操作ボタン") {
                    HStack(spacing: 12) {
                        MedicationFlowButton(title: "戻る", kind: .secondary) {}
                        MedicationFlowButton(title: "次へ", kind: .primary) {}
                    }
                }
            }
        }
        .padding(18)
        .background(Theme.card)
    }
    
    private func section<Content: View>(
        _ title: String,
        @ViewBuilder content: () -> Content
    ) -> some View {
        
        VStack(alignment: .leading, spacing: 12) {
            
            Text(title)
                .font(.caption)
                .foregroundStyle(Theme.secondaryText)
            
            content()
        }
    }
}
