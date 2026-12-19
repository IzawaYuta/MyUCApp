
import Foundation
import SwiftData

// MARK: - 日付から、その日の記録を探す

extension DailyRecord {
    
    /// その日の記録を探す。なければ作って返す(日付は 0:00 にそろえる)。
    static func fetchOrCreate(
        for date: Date,
        in context: ModelContext,
        calendar: Calendar = .current
    ) -> DailyRecord {
        
        let start = calendar.startOfDay(for: date)
        
        var descriptor = FetchDescriptor<DailyRecord>(
            predicate: #Predicate { $0.date == start }
        )
        descriptor.fetchLimit = 1
        
        if let existing = try? context.fetch(descriptor).first {
            return existing
        }
        
        let record = DailyRecord(date: start, calendar: calendar)
        context.insert(record)
        return record
    }
}
