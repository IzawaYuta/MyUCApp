
import SwiftUI
import SwiftData

// MARK: - 服用の履歴(選んだ日の分)

/// NavigationStack の中で push して使う想定です（戻るボタンは標準のもの）。
/// Theme.swift と HomeModels.swift（HomeFormatters）を使っています。
struct MedicationHistoryView: View {
    
    /// 表示する日
    let date: Date
    
    @Query private var dailyRecords: [DailyRecord]
    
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
                        MedicationLogCard(group: group)
                    }
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 24)
            }
            .background(Color.gray.opacity(0.3))
            .navigationTitle("服用の履歴")
            .navigationBarTitleDisplayMode(.inline)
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
                    MedicationLogRow(record: record)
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
