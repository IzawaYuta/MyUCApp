
import SwiftUI

// MARK: - お薬追加・編集画面

struct MedicationFormView: View {

    @Environment(\.dismiss) private var dismiss

    // 入力項目
    @State private var name: String
    @State private var amountText: String
    @State private var unit: String
    @State private var timing: MedicationTiming

    let medication: Medication?
    let onSave: (Medication) -> Void

    private let units = [
        "錠", "包", "個", "ml", "mg", "g", "滴", "枚"
    ]

    // MARK: - 初期化

    init(
        medication: Medication? = nil,
        onSave: @escaping (Medication) -> Void
    ) {

        self.medication = medication
        self.onSave = onSave

        _name = State(initialValue: medication?.name ?? "")
        _amountText = State(
            initialValue: medication.map {
                String($0.dose.amount)
            } ?? "1"
        )
        _unit = State(initialValue: medication?.dose.unit ?? "錠")
        _timing = State(initialValue: medication?.timing ?? .afterMeal)
    }

    // MARK: - Body

    var body: some View {

        ScrollView {

            VStack(alignment: .leading, spacing: 24) {

                // 薬の名前
                VStack(alignment: .leading, spacing: 10) {

                    sectionTitle("お薬の名前")

                    TextField("薬A", text: $name)
                        .font(.system(size: 16))
                        .foregroundStyle(Theme.primaryText)
                        .padding(16)
                        .background(
                            Theme.chipGray,
                            in: RoundedRectangle(cornerRadius: 14)
                        )
                }

                // 服用量
                VStack(alignment: .leading, spacing: 10) {

                    sectionTitle("1回の服用量")

                    HStack(spacing: 10) {

                        TextField("1", text: $amountText)
                            .keyboardType(.decimalPad)
                            .font(.system(size: 22, weight: .bold))
                            .multilineTextAlignment(.center)
                            .foregroundStyle(Theme.primaryText)
                            .frame(maxWidth: .infinity)
                            .frame(height: 58)
                            .background(
                                Theme.chipGray,
                                in: RoundedRectangle(cornerRadius: 14)
                            )

                        Text("×")
                            .foregroundStyle(Theme.secondaryText)

                        Picker("単位", selection: $unit) {
                            ForEach(units, id: \.self) { item in
                                Text(item).tag(item)
                            }
                        }
                        .pickerStyle(.menu)
                        .tint(Theme.accentDark)
                        .frame(width: 110, height: 58)
                        .background(
                            Theme.chipGray,
                            in: RoundedRectangle(cornerRadius: 14)
                        )
                    }
                }

                // 服用タイミング
                VStack(alignment: .leading, spacing: 10) {

                    sectionTitle("服用するタイミング")

                    VStack(spacing: 0) {

                        ForEach(
                            Array(MedicationTiming.allCases.enumerated()),
                            id: \.element.id
                        ) { index, item in

                            Button {
                                timing = item
                            } label: {

                                HStack {

                                    Text(item.title)
                                        .font(.system(size: 15, weight: .medium))
                                        .foregroundStyle(Theme.primaryText)

                                    Spacer()

                                    Image(
                                        systemName: timing == item
                                        ? "largecircle.fill.circle"
                                        : "circle"
                                    )
                                    .font(.system(size: 20))
                                    .foregroundStyle(
                                        timing == item
                                        ? Theme.accent
                                        : Theme.secondaryText
                                    )
                                }
                                .padding(.horizontal, 15)
                                .frame(height: 52)
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)

                            if index != MedicationTiming.allCases.count - 1 {
                                Divider()
                                    .overlay(Theme.line)
                                    .padding(.leading, 15)
                            }
                        }
                    }
                    .background(
                        Theme.chipGray,
                        in: RoundedRectangle(cornerRadius: 16)
                    )
                }
            }
            .padding(18)
        }
        .background(Theme.card.ignoresSafeArea())
        .navigationTitle(
            medication == nil ? "お薬を追加" : "お薬を編集"
        )
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {

            ToolbarItem(placement: .topBarTrailing) {

                Button("保存") {
                    saveMedication()
                }
                .fontWeight(.bold)
                .foregroundStyle(Theme.accent)
                .disabled(!canSave)
            }
        }
    }

    // MARK: - セクション見出し

    private func sectionTitle(_ title: String) -> some View {

        Text(title)
            .font(.system(size: 15, weight: .bold))
            .foregroundStyle(Theme.primaryText)
    }

    // MARK: - 保存条件

    private var canSave: Bool {

        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        && (Double(amountText) ?? 0) > 0
    }

    // MARK: - 保存

    private func saveMedication() {

        guard canSave,
              let amount = Double(amountText) else { return }

        let result = Medication(
            id: medication?.id ?? UUID(),
            name: name.trimmingCharacters(in: .whitespacesAndNewlines),
            dose: Dose(amount: amount, unit: unit),
            timing: timing,
            isActive: medication?.isActive ?? true
        )

        onSave(result)
        dismiss()
    }
}

#Preview {
    MedicationFormView(onSave: { _ in })
}
