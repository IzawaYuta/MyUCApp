
import SwiftUI
import SwiftData

// MARK: - 服用の履歴(選んだ日の分)

/// NavigationStack の中で push して使う想定です（戻るボタンは標準のもの）。
/// Theme.swift と HomeModels.swift（HomeFormatters）を使っています。
/// お薬の行をタップすると、その記録を編集・削除するシートが開きます。
struct MedicationHistoryView: View {
    
    @Environment(\.modelContext) private var modelContext
    
    /// 表示する日
    let date: Date
    
    @Query private var dailyRecords: [DailyRecord]
    
    /// 編集中の記録(nil のときは、シートを閉じている)
    @State private var editingRecord: TakingMedicationModel?
    
    init(date: Date) {
        self.date = date
        
        let start = Calendar.current.startOfDay(for: date)
        _dailyRecords = Query(filter: #Predicate<DailyRecord> { $0.date == start })
    }
    
    /// 同じ時刻に確定した記録を、1つのカードにまとめる(新しいカードを上にする)
    private var groups: [TakingGroup] {
        
        let records = dailyRecords.flatMap { $0.takingMedications ?? [] }
        
        return Dictionary(grouping: records, by: \.takenAt)
            .map { takenAt, records in
                TakingGroup(
                    takenAt: takenAt,
                    timeSlot: records[0].timeSlot,
                    records: records.sorted { $0.medicationName < $1.medicationName }
                )
            }
            .sorted { $0.takenAt > $1.takenAt }
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 10) {
                    SummaryCard(count: groups.count, date: date)
                        .padding(.bottom, 4)
                    
                    if groups.isEmpty {
                        MedicationEmptyStateView(title: "履歴（お薬）がありません")
                    }
                    
                    ForEach(groups) { group in
                        MedicationLogCard(group: group) { record in
                            editingRecord = record
                        }
                    }
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 24)
            }
            .background(Color.gray.opacity(0.3))
            .navigationTitle("服用の履歴")
            .navigationBarTitleDisplayMode(.inline)
            .sheet(item: $editingRecord) { record in
                TakingRecordEditSheet(record: record) {
                    delete(record)
                }
            }
        }
    }
    
    // MARK: - 記録の削除
    
    /// 記録を削除する。
    /// 削除した記録を、編集のシートが、表示し続けて、落ちることがないように、
    /// シートが閉じ終わるのを、少し待ってから削除する。
    private func delete(_ record: TakingMedicationModel) {
        
        let context = modelContext
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            // 削除する記録の分を、在庫に戻す
            record.medication?.restoreStock(record.doseAmount)
            
            context.delete(record)
            try? context.save()
        }
    }
}

// MARK: - 1回分の記録(同じ時刻にまとめて確定したお薬)

private struct TakingGroup: Identifiable {
    let takenAt: Date
    let timeSlot: TakingTimeSlot
    let records: [TakingMedicationModel]
    
    var id: Date { takenAt }
}

// MARK: - その日の合計

private struct SummaryCard: View {
    let count: Int
    let date: Date
    
    private var title: String {
        Calendar.current.isDateInToday(date) ? "今日の服用" : "この日の服用"
    }
    
    var body: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 0) {
                Text(title)
                    .font(.system(size: 13, weight: .bold))
                Text("\(HomeFormatters.monthDay.string(from: date)) \(HomeFormatters.weekday.string(from: date))")
                    .font(.system(size: 15))
                    .foregroundStyle(Theme.secondaryText)
            }
            Spacer()
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text("\(count)")
                    .font(Font(UIFont.monospacedDigitSystemFont(ofSize: 44, weight: .bold)))
                Text("回")
                    .font(.system(size: 18, weight: .bold))
            }
        }
        .foregroundStyle(Theme.accentDark)
        .padding(.horizontal, 18)
        .padding(.vertical, 12)
        .background(Theme.accentSoft, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .accessibilityElement(children: .combine)
    }
}

// MARK: - 1回分のカード

private struct MedicationLogCard: View {
    let group: TakingGroup
    let onTap: (TakingMedicationModel) -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 10) {
                Text(HomeFormatters.time.string(from: group.takenAt))
                    .font(Font(UIFont.monospacedDigitSystemFont(ofSize: 22, weight: .bold)))
                    .foregroundStyle(Theme.primaryText)
                Text(group.timeSlot.title)
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(Theme.accentDark)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 3)
                    .background(Theme.accentSoft, in: Capsule())
            }
            
            VStack(spacing: 0) {
                ForEach(Array(group.records.enumerated()), id: \.element.id) { index, record in
                    if index > 0 {
                        Divider()
                    }
                    Button {
                        onTap(record)
                    } label: {
                        MedicationLogRow(record: record)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 12)
        .padding(.bottom, 6)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Theme.card, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .accessibilityElement(children: .contain)
    }
}

private struct MedicationLogRow: View {
    let record: TakingMedicationModel
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "pills")
                .font(.system(size: 16))
                .foregroundStyle(Theme.accentDark)
                .frame(width: 36, height: 36)
                .background(Theme.accentSoft, in: Circle())
            Text(record.medicationName)
                .lineLimit(1)
                .font(.system(size: 16, weight: .bold))
                .foregroundStyle(Theme.primaryText)
            Spacer()
            Text(record.doseText)
                .font(Font(UIFont.monospacedDigitSystemFont(ofSize: 16, weight: .bold)))
                .foregroundStyle(Theme.accentDark)
        }
        .frame(minHeight: 48)
        .accessibilityElement(children: .combine)
    }
}

// MARK: - 記録の編集シート

/// 服用量・飲んだ時刻・時間帯を編集します。シートの中に、削除ボタンがあります。
///
/// シートの表示には、お薬の名前や単位の名前を、開いた時点の値(文字)で持ちます。
/// 記録を削除したあとも、画面が、記録のデータを読みに行かないようにするためです。
private struct TakingRecordEditSheet: View {
    
    @Environment(\.dismiss) private var dismiss
    
    let record: TakingMedicationModel
    let onDelete: () -> Void
    
    private let medicationName: String
    private let unitName: String
    
    @State private var amount: Double
    @State private var takenAt: Date
    @State private var timeSlot: TakingTimeSlot
    @State private var showDeleteAlert = false
    
    init(record: TakingMedicationModel, onDelete: @escaping () -> Void) {
        self.record = record
        self.onDelete = onDelete
        self.medicationName = record.medicationName
        self.unitName = record.doseUnitName
        _amount = State(initialValue: record.doseAmount)
        _takenAt = State(initialValue: record.takenAt)
        _timeSlot = State(initialValue: record.timeSlot)
    }
    
    private var canSave: Bool {
        amount > 0
    }
    
    var body: some View {
        
        NavigationStack {
            
            ScrollView {
                
                VStack(alignment: .leading, spacing: 24) {
                    
                    Text(medicationName)
                        .font(.system(size: 20, weight: .bold))
                        .foregroundStyle(Theme.primaryText)
                    
                    amountSection
                    timeSection
                    slotSection
                    deleteButton
                }
                .padding(20)
            }
            .background(Theme.card.ignoresSafeArea())
            .navigationTitle("記録を編集")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                
                ToolbarItem(placement: .cancellationAction) {
                    Button("キャンセル") {
                        dismiss()
                    }
                    .foregroundStyle(Theme.secondaryText)
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("保存") {
                        save()
                    }
                    .fontWeight(.bold)
                    .foregroundStyle(Theme.accent)
                    .disabled(!canSave)
                }
            }
            .alert("記録を削除", isPresented: $showDeleteAlert) {
                Button("キャンセル", role: .cancel) {}
                Button("削除", role: .destructive) {
                    onDelete()
                    dismiss()
                }
            } message: {
                Text("\(medicationName)の記録を削除しますか？")
            }
        }
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
    }
    
    // MARK: 服用量
    
    private var amountSection: some View {
        
        VStack(alignment: .leading, spacing: 10) {
            
            sectionTitle("服用量")
            
            HStack(spacing: 12) {
                
                MedicationNumberField(placeholder: "1", value: $amount)
                
                Text(unitName)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(Theme.secondaryText)
                    .fixedSize()
            }
        }
    }
    
    // MARK: 飲んだ時刻
    
    private var timeSection: some View {
        
        VStack(alignment: .leading, spacing: 10) {
            
            sectionTitle("飲んだ時刻")
            
            DatePicker(
                "飲んだ時刻",
                selection: $takenAt,
                displayedComponents: .hourAndMinute
            )
            .labelsHidden()
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
    
    // MARK: 時間帯
    
    private var slotSection: some View {
        
        VStack(alignment: .leading, spacing: 10) {
            
            sectionTitle("時間帯")
            
            Picker("時間帯", selection: $timeSlot) {
                ForEach(TakingTimeSlot.allCases) { slot in
                    Text(slot.title).tag(slot)
                }
            }
            .pickerStyle(.segmented)
        }
    }
    
    // MARK: 削除ボタン
    
    private var deleteButton: some View {
        
        Button(role: .destructive) {
            showDeleteAlert = true
        } label: {
            
            Label("この記録を削除", systemImage: "trash")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(.red)
                .frame(maxWidth: .infinity)
                .padding(16)
                .chipBackground()
        }
        .buttonStyle(.plain)
        .padding(.top, 8)
    }
    
    private func sectionTitle(_ title: String) -> some View {
        Text(title)
            .font(.system(size: 14, weight: .semibold))
            .foregroundStyle(Theme.primaryText)
    }
    
    // MARK: 保存
    
    private func save() {
        
        guard canSave else { return }
        
        let oldAmount = record.doseAmount
        
        record.doseAmount = amount
        record.takenAt = takenAt
        record.timeSlot = timeSlot
        
        // 服用量が変わった分だけ、在庫を合わせる
        if let medication = record.medication {
            
            if amount > oldAmount {
                
                if medication.consumeStock(amount - oldAmount) {
                    Task { await StockAlertNotifier.notifyLowStock(for: medication) }
                }
                
            } else if amount < oldAmount {
                medication.restoreStock(oldAmount - amount)
            }
        }
        
        dismiss()
    }
}

// MARK: - プレビュー

#Preview("服用の履歴") {
    let container = makeHistoryPreviewContainer()
    
    NavigationStack {
        MedicationHistoryView(date: Date())
    }
    .modelContainer(container)
}

/// お薬と、今日の服用の記録を入れた、メモリ上の入れ物
private func makeHistoryPreviewContainer() -> ModelContainer {
    
    let container = makeListPreviewContainer(withSamples: true)
    let context = container.mainContext
    
    let medications = (try? context.fetch(
        FetchDescriptor<Medication>(sortBy: [SortDescriptor(\.createdAt)])
    )) ?? []
    
    let dailyRecord = DailyRecord.fetchOrCreate(for: Date(), in: context)
    let calendar = Calendar.current
    let today = calendar.startOfDay(for: Date())
    
    func time(_ hour: Int, _ minute: Int) -> Date {
        calendar.date(bySettingHour: hour, minute: minute, second: 0, of: today) ?? today
    }
    
    // 朝に2つ、夕に1つ
    let samples: [(Int, TakingTimeSlot, Date)] = [
        (0, .morning, time(8, 10)),
        (1, .morning, time(8, 10)),
        (2, .evening, time(19, 0))
    ]
    
    for (index, slot, takenAt) in samples where index < medications.count {
        let record = TakingMedicationModel(
            medication: medications[index],
            timeSlot: slot,
            takenAt: takenAt
        )
        context.insert(record)
        record.dailyRecord = dailyRecord
    }
    
    return container
}
