
import SwiftUI
import SwiftData

// MARK: - 在庫を追加するシート

/// 在庫管理をしているお薬から、在庫を追加するお薬を選び、追加する数を入力します。
/// 「追加」を押すと、入力した数が、いまの在庫に足されます。
struct StockRefillSheet: View {

    @Environment(\.dismiss) private var dismiss

    /// 在庫管理をしているお薬(登録順)
    @Query(filter: #Predicate<Medication> { $0.isStockManagementEnabled }, sort: \Medication.createdAt)
    private var medications: [Medication]

    /// 在庫を追加したあとに呼ぶ(追加は、この画面の中で済ませています)
    var onSave: () -> Void = {}

    @State private var selection: Set<UUID> = []
    @State private var amounts: [UUID: Double] = [:]    // 追加する数

    // MARK: 状態

    private var selectedMedications: [Medication] {
        medications.filter { selection.contains($0.id) }
    }

    /// 選んだお薬の中に、追加する数が 0 以下のものがあるか
    private var hasInvalidAmount: Bool {
        selectedMedications.contains { (amounts[$0.id] ?? 0) <= 0 }
    }

    private var canConfirm: Bool {
        !selection.isEmpty && !hasInvalidAmount
    }

    // MARK: Body

    var body: some View {

        VStack(alignment: .leading, spacing: 12) {

            header

            ScrollView {

                if medications.isEmpty {
                    MedicationEmptyStateView(title: "在庫管理をしているお薬がありません")
                }

                VStack(spacing: 8) {
                    ForEach(medications) { medication in
                        StockRefillRow(
                            medication: medication,
                            isSelected: selection.contains(medication.id),
                            amount: amountBinding(for: medication)
                        ) {
                            toggle(medication.id)
                        }
                    }
                }
            }
            .scrollDismissesKeyboard(.interactively)

            confirmButton
        }
        .padding(.horizontal, 18)
        .padding(.top, 20)
        .padding(.bottom, 16)
        .frame(maxHeight: .infinity, alignment: .top)
        .background(Theme.card.ignoresSafeArea())
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
    }

    // MARK: 見出し

    private var header: some View {

        HStack(alignment: .center) {

            VStack(alignment: .leading, spacing: 0) {

                Text("在庫を追加")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(Theme.primaryText)

                Text("お薬を選んで、追加する数を入力します")
                    .font(.system(size: 12))
                    .foregroundStyle(Theme.secondaryText)
            }

            Spacer()

            Button {
                dismiss()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(Theme.secondaryText)
                    .frame(width: 44, height: 44)
                    .background(Theme.chipGray, in: Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("閉じる")
        }
    }

    // MARK: 確定ボタン

    private var confirmButton: some View {

        let count = selection.count

        return Button {
            save()
        } label: {
            Text(count > 0 ? "追加（\(count)）" : "追加")
                .font(.system(size: 16, weight: .bold))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 56)
                .background(canConfirm ? Theme.accent : Color(hex: 0xC9D6D1), in: Capsule())
        }
        .buttonStyle(.plain)
        .disabled(!canConfirm)
    }

    // MARK: 追加する数

    private func amountBinding(for medication: Medication) -> Binding<Double> {
        Binding(
            get: { amounts[medication.id] ?? 0 },
            set: { amounts[medication.id] = $0 }
        )
    }

    // MARK: 選択の切り替え

    private func toggle(_ id: UUID) {
        if selection.contains(id) {
            selection.remove(id)
        } else {
            selection.insert(id)
        }
    }

    // MARK: 保存

    /// 選んだお薬の在庫に、入力した数を足す
    private func save() {

        guard canConfirm else { return }

        for medication in selectedMedications {
            medication.addStock(amounts[medication.id] ?? 0)
        }

        onSave()
        dismiss()
    }
}

// MARK: - お薬の行(チェックボックス付き)

private struct StockRefillRow: View {

    let medication: Medication
    let isSelected: Bool
    @Binding var amount: Double
    let action: () -> Void

    var body: some View {

        HStack(spacing: 12) {
            toggleButton
            amountField
        }
        .padding(.horizontal, 14)
        .frame(maxWidth: .infinity, minHeight: 64, alignment: .leading)
        .background(
            isSelected ? Color(hex: 0xF4FAF8) : Theme.chipGray,
            in: RoundedRectangle(cornerRadius: 16, style: .continuous)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(isSelected ? Theme.accent : Color.clear, lineWidth: 2)
        )
    }

    private var unitName: String {
        medication.stockUnit?.name ?? ""
    }

    // MARK: チェックボックス・名前・いまの在庫(タップで選択を切り替え)

    private var toggleButton: some View {

        Button(action: action) {

            HStack(spacing: 12) {

                checkbox

                VStack(alignment: .leading, spacing: 2) {

                    HStack(spacing: 6) {

                        Text(medication.name)
                            .lineLimit(1)
                            .font(.system(size: 17, weight: .bold))
                            .foregroundStyle(Theme.primaryText)

                        if medication.isStockLow {
                            Text("不足")
                                .font(.system(size: 11, weight: .bold))
                                .foregroundStyle(Color.red)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 2)
                                .background(Color.red.opacity(0.12), in: Capsule())
                                .fixedSize()
                        }
                    }

                    Text("いまの在庫 \(Medication.doseText(amount: medication.stockAmount ?? 0, unitName: unitName))")
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.secondaryText)
                }

                Spacer(minLength: 0)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    // MARK: 追加する数

    private var amountField: some View {

        HStack(spacing: 6) {

            Text("＋")
                .font(.system(size: 15, weight: .bold))
                .foregroundStyle(Theme.accentDark)

            TextField("0", value: $amount, format: .number)
                .keyboardType(.decimalPad)
                .multilineTextAlignment(.trailing)
                .font(.system(size: 15, weight: .bold))
                .foregroundStyle(Theme.accentDark)
                .frame(width: 56, height: 36)
                .background(Theme.card, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                .overlay {
                    if isSelected && amount <= 0 {
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .strokeBorder(Color.red, lineWidth: 1.5)
                    }
                }

            Text(unitName)
                .font(.system(size: 15, weight: .bold))
                .foregroundStyle(Theme.accentDark)
                .fixedSize()
        }
    }

    private var checkbox: some View {

        ZStack {
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(isSelected ? Theme.accent : Color.white)
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .strokeBorder(isSelected ? Color.clear : Theme.line, lineWidth: 2)
            if isSelected {
                Image(systemName: "checkmark")
                    .font(.system(size: 14, weight: .heavy))
                    .foregroundStyle(.white)
            }
        }
        .frame(width: 28, height: 28)
    }
}

// MARK: - Preview

#Preview("在庫を追加") {
    StockRefillSheet()
        .modelContainer(makeStockRefillPreviewContainer())
}

/// 在庫管理をしているお薬を、2つ入れた、メモリ上の入れ物(薬Bは、在庫が不足している状態)
private func makeStockRefillPreviewContainer() -> ModelContainer {

    let container = makeListPreviewContainer(withSamples: true)

    let medications = (try? container.mainContext.fetch(
        FetchDescriptor<Medication>(sortBy: [SortDescriptor(\.createdAt)])
    )) ?? []

    for (index, medication) in medications.prefix(2).enumerated() {
        medication.isStockManagementEnabled = true
        medication.stockAmount = index == 0 ? 20 : 3
        medication.isStockAlertEnabled = true
        medication.stockAlertAmount = 5
    }

    return container
}
