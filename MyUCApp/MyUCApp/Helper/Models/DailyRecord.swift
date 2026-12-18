
import Foundation
import SwiftData

// MARK: - メインモデル
/// このモデルに、入れ子としてそれぞれのデータモデルを管理する

@Model
final class DailyRecord {
    var id: UUID = UUID()
    /// その日の 0:00(時刻は切り捨てて保存)
    var date: Date = Calendar.current.startOfDay(for: Date())
    
    /// その日に飲んだお薬の記録(日が消えたら、一緒に消える)
    @Relationship(deleteRule: .cascade, inverse: \TakingMedicationModel.dailyRecord)
    var takingMedications: [TakingMedicationModel]? = []
    
    init(date: Date = Date(), calendar: Calendar = .current) {
        self.date = calendar.startOfDay(for: date)
    }
}
