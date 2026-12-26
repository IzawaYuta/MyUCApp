
import SwiftUI
import SwiftData

// MARK: - ボタンを押したときの処理（今は空。後で記録の保存や閉じる処理をつなぐ）

// MARK: - 飲んだお薬を選ぶシート

/// ホーム画面の服用記録（朝・昼・夕・ほか）から、`.sheet` で開く想定です。
/// 使用中のお薬だけを並べ、複数選んで「確定」します。
/// Theme.swift を使っています。
struct MedicationPickSheet: View {
    
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    
    /// 使用中のお薬だけ(登録順)
    @Query(filter: #Predicate<Medication> { $0.isActive }, sort: \Medication.createdAt)
    private var medications: [Medication]
    
    /// どの時間帯(朝・昼・夕・ほか)の記録か
    let timeSlot: TakingTimeSlot
    
    /// どの日の記録か
    let dailyRecord: DailyRecord
    
    /// 記録を保存したあとに呼ぶ
    var onSave: () -> Void
    
    @State private var selection: Set<UUID>
    @State private var amounts: [UUID: Double] = [:]    // 変えた服用量だけ入る(変えていなければ、登録された値)
    @State private var showShortageAlert = false
    
    init(
        timeSlot: TakingTimeSlot,
        dailyRecord: DailyRecord,
        selection: Set<UUID> = [],
        onSave: @escaping () -> Void = {}
    ) {
        self.timeSlot = timeSlot
        self.dailyRecord = dailyRecord
        self.onSave = onSave
        _selection = State(initialValue: selection)
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            header
            
            ScrollView {
                if medications.isEmpty {
                    MedicationEmptyStateView(title: "使用中のお薬がありません")
                }
                
                VStack(spacing: 8) {
                    ForEach(medications) { medication in
                        MedicationPickRow(
                            medication: medication,
                            isSelected: selection.contains(medication.id),
                            amount: amountBinding(for: medication)
                        ) {
                            toggle(medication.id)
                        }
                    }
                }
                .accessibilityElement(children: .contain)
                .accessibilityLabel("使用中のお薬")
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
        .alert("在庫が足りません", isPresented: $showShortageAlert) {
            Button("キャンセル", role: .cancel) {}
            Button("このまま記録する") {
                save()
            }
        } message: {
            Text(shortageLines.joined(separator: "\n") + "\nこのまま記録しますか？")
        }
    }
    
    // MARK: 見出し
    
    private var header: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 0) {
                Text("飲んだお薬を選ぶ")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(Theme.primaryText)
                Text("使用中のお薬から、複数選べます")
                    .font(.system(size: 12))
                    .foregroundStyle(Theme.secondaryText)
            }
            Spacer()
            Button(action: {
                dismiss()
            }) {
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
        let canConfirm = count > 0 && !hasInvalidAmount
        return Button {
            if shortageLines.isEmpty {
                save()
            } else {
                showShortageAlert = true
            }
        } label: {
            Text(count > 0 ? "確定（\(count)）" : "確定")
                .font(.system(size: 16, weight: .bold))
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 56)
                .background(canConfirm ? Theme.accent : Color(hex: 0xC9D6D1), in: Capsule())
        }
        .buttonStyle(.plain)
        .disabled(!canConfirm)
    }
    
    // MARK: 服用量
    
    /// 選んだお薬を、服用の記録として保存する。
    /// お薬ごとに1件を作り、飲んだ時刻は、確定したいまにする。
    private func save() {
        
        let now = takenAtForSelectedDay()
        var lowStockMedications: [Medication] = []
        
        for medication in medications where selection.contains(medication.id) {
            
            let amount = amounts[medication.id] ?? medication.doseAmount
            
            let record = TakingMedicationModel(
                medication: medication,
                timeSlot: timeSlot,
                amount: amount,
                takenAt: now
            )
            
            modelContext.insert(record)
            record.dailyRecord = dailyRecord
            
            // 服用した分を、在庫から減らす(足りないときは、在庫の分だけ)。
            // 実際に減らした量を、記録に残す。残量以下になったお薬は、あとで通知する
            let consumption = medication.consumeStock(amount)
            record.stockDeductedAmount = consumption.deducted
            if consumption.becameLow {
                lowStockMedications.append(medication)
            }
        }
        
        if !lowStockMedications.isEmpty {
            Task {
                for medication in lowStockMedications {
                    await StockAlertNotifier.notifyLowStock(for: medication)
                }
            }
        }
        
        onSave()
        dismiss()
    }
    
    /// 飲んだ時刻。選んだ日の日付に、いまの時刻を合わせる。
    /// 今日を選んでいるときは、いまの日時と同じになる。
    private func takenAtForSelectedDay() -> Date {
        
        let calendar = Calendar.current
        let time = calendar.dateComponents([.hour, .minute, .second], from: Date())
        
        return calendar.date(
            bySettingHour: time.hour ?? 0,
            minute: time.minute ?? 0,
            second: time.second ?? 0,
            of: dailyRecord.date
        ) ?? Date()
    }
    
    /// 選んだお薬のうち、在庫が足りないお薬の説明(1行ずつ)
    private var shortageLines: [String] {
        medications
            .filter { selection.contains($0.id) }
            .compactMap { medication in
                let amount = amounts[medication.id] ?? medication.doseAmount
                return medication.isStockShort(for: amount)
                ? medication.stockShortageDescription(for: amount)
                : nil
            }
    }
    
    /// 選んだお薬の中に、服用量が 0 以下のものがあるか
    private var hasInvalidAmount: Bool {
        medications
            .filter { selection.contains($0.id) }
            .contains { (amounts[$0.id] ?? $0.doseAmount) <= 0 }
    }
    
    private func amountBinding(for medication: Medication) -> Binding<Double> {
        Binding(
            get: { amounts[medication.id] ?? medication.doseAmount },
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
}

// MARK: - お薬の行（チェックボックス付き）

private struct MedicationPickRow: View {
    let medication: Medication
    let isSelected: Bool
    @Binding var amount: Double
    let action: () -> Void
    
    var body: some View {
        HStack(spacing: 12) {
            toggleButton
            doseField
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
    
    // MARK: チェックボックス・名前(タップで選択を切り替え)
    
    private var toggleButton: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                checkbox
                
                // 薬の写真の代わりに、アイコンを置いています
                Image(systemName: "pills")
                    .font(.system(size: 20))
                    .foregroundStyle(Theme.accentDark)
                    .frame(width: 44, height: 44)
                    .background(Theme.accentSoft, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(medication.name)
                        .lineLimit(1)
                        .font(.system(size: 17, weight: .bold))
                        .foregroundStyle(Theme.primaryText)
                    Text(medication.timing.title)
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.secondaryText)
                    
                    if let shortageText {
                        Text(shortageText)
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(Color.red)
                    }
                }
                
                Spacer(minLength: 0)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(medication.name) \(Medication.doseText(amount: amount, unitName: unitName))")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
    
    // MARK: 服用量(値は変えられる・単位は固定)
    
    private var doseField: some View {
        HStack(spacing: 6) {
            TextField("1", value: $amount, format: .number)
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
    
    private var unitName: String {
        medication.doseUnit?.name ?? ""
    }
    
    /// 在庫が足りないときの警告の文字(足りているとき、選んでいないとき、在庫管理がオフのときは nil)
    private var shortageText: String? {
        
        guard isSelected, medication.isStockShort(for: amount) else { return nil }
        
        let stock = medication.stockAmount ?? 0
        
        if stock <= 0 {
            return "在庫がありません"
        }
        
        return "在庫が足りません(残り\(Medication.doseText(amount: stock, unitName: unitName)))"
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

// MARK: - プレビュー（ホーム画面の上にシートを出した状態）
#Preview("飲んだお薬を選ぶ") {
    let container = makeListPreviewContainer(withSamples: true)
    let record = makePreviewDailyRecord(in: container.mainContext)
    
    HomeRecordView()
        .sheet(isPresented: .constant(true)) {
            MedicationPickSheet(timeSlot: .morning, dailyRecord: record)
        }
        .modelContainer(container)
}

private func makePreviewDailyRecord(in context: ModelContext) -> DailyRecord {
    let record = DailyRecord()
    context.insert(record)
    return record
}

