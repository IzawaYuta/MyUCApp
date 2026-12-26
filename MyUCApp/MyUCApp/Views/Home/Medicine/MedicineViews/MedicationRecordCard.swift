
import SwiftUI
import SwiftData

// MARK: - 服用を記録するカード(選んだ日の記録を表示)

/// 選んだ日の服用の記録を読んで、服用済みの時間帯(朝・昼・夕・ほか)に、
/// チェックを付けた `MedicationCard` を表示します。
/// 日付が変わると、読む記録も、自動で入れ替わります。
struct MedicationRecordCard: View {

    let date: Date
    let onTap: (TakingTimeSlot) -> Void
    let onHistory: () -> Void

    @Query private var dailyRecords: [DailyRecord]

    init(
        date: Date,
        onTap: @escaping (TakingTimeSlot) -> Void,
        onHistory: @escaping () -> Void
    ) {
        self.date = date
        self.onTap = onTap
        self.onHistory = onHistory

        let start = Calendar.current.startOfDay(for: date)
        _dailyRecords = Query(filter: #Predicate<DailyRecord> { $0.date == start })
    }

    /// 記録がある時間帯
    private var takenSlots: Set<TakingTimeSlot> {
        Set(
            dailyRecords
                .flatMap { $0.takingMedications ?? [] }
                .map(\.timeSlot)
        )
    }

    var body: some View {
        MedicationCard(
            taken: takenSlots,
            onTap: onTap,
            onHistory: onHistory
        )
    }
}
