
import Foundation
import UIKit

// MARK: - 服用量（数字＋単位）

struct Dose: Hashable {
    
    var amount: Double
    var unit: String            // 錠、包、ml など
    
    /// 1 → "1錠"、0.5 → "0.5錠"
    var text: String {
        let isWhole = amount.rounded() == amount
        let number = isWhole ? String(Int(amount)) : String(amount)
        return number + unit
    }
}

// MARK: - 服用の記録（1回分）

struct MedicationLogItem: Identifiable {
    
    var id = UUID()
    var name: String
    var dose: Dose
}

struct MedicationLog: Identifiable {
    
    var id = UUID()
    var takenAt: Date
    var timing: MedicationTiming
    var items: [MedicationLogItem]   // 同じ時間に飲んだお薬
}

extension MedicationLog {
    
    /// 今日（2026年10月12日）の5回分。古い順。
    static let samples: [MedicationLog] = {
        
        let calendar = Calendar(identifier: .gregorian)
        
        func at(_ hour: Int, _ minute: Int) -> Date {
            calendar.date(from: DateComponents(year: 2026, month: 10, day: 12, hour: hour, minute: minute))!
        }
        
        func dose(_ amount: Double, _ unit: String) -> Dose {
            Dose(amount: amount, unit: unit)
        }
        
        return [
            MedicationLog(
                takenAt: at(6, 50),
                timing: .afterWakingUp,
                items: [MedicationLogItem(name: "薬Eええええええええええええええええええ", dose: dose(1, "錠"))]
            ),
            MedicationLog(
                takenAt: at(8, 10),
                timing: .afterMeal,
                items: [
                    MedicationLogItem(name: "薬A", dose: dose(2, "錠")),
                    MedicationLogItem(name: "薬B", dose: dose(1, "包"))
                ]
            ),
            MedicationLog(
                takenAt: at(15, 20),
                timing: .asNeeded,
                items: [MedicationLogItem(name: "薬D", dose: dose(1, "錠"))]
            ),
            MedicationLog(
                takenAt: at(19, 0),
                timing: .afterMeal,
                items: [MedicationLogItem(name: "薬A", dose: dose(1, "錠"))]
            ),
            MedicationLog(
                takenAt: at(22, 30),
                timing: .beforeBed,
                items: [MedicationLogItem(name: "薬C", dose: dose(1, "錠"))]
            )
        ]
    }()
}
