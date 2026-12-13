
import Foundation
import UIKit

// MARK: - 服用のタイミング

enum MedicationTiming: CaseIterable, Identifiable {
    
    case afterWakingUp
    case beforeMeal
    case rightBeforeMeal
    case rightAfterMeal
    case afterMeal
    case beforeBed
    case asNeeded
    case other
    
    var id: Self { self }
    
    var title: String {
        switch self {
        case .afterWakingUp:   "起床後"
        case .beforeMeal:      "食前"
        case .rightBeforeMeal: "食直前"
        case .rightAfterMeal:  "食直後"
        case .afterMeal:       "食後"
        case .beforeBed:       "就寝前"
        case .asNeeded:        "頓服"
        case .other:           "その他"
        }
    }
}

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

// MARK: - 登録しているお薬

struct Medication: Identifiable, Hashable {
    
    var id = UUID()
    var name: String
    var dose: Dose
    var timing: MedicationTiming
    var isActive = true         // 使用中かどうか
    
    var imageData: Data?        // お薬の画像（UIImage は Hashable ではないため Data で持つ）
    var customTiming = ""       // timing が .other のときの入力内容
    var notifications: [MedicationNotification] = []
    
    var isStockManagementEnabled = false
    var stockAmount: Double = 0
    var stockUnit = "錠"
    var stockAlertAmount: Double = 0
    var isStockNotificationEnabled = false
    
    var memo = ""
}

// MARK: - お薬追加フローの入力内容から作る

extension Medication {
    
    init(draft: MedicationDraft) {
        self.init(
            name: draft.name.trimmingCharacters(in: .whitespacesAndNewlines),
            dose: Dose(amount: draft.amount, unit: draft.unit),
            timing: draft.timing,
            imageData: draft.image?.jpegData(compressionQuality: 0.8),
            customTiming: draft.customTiming,
            notifications: draft.notifications,
            isStockManagementEnabled: draft.isStockManagementEnabled,
            stockAmount: draft.stockAmount,
            stockUnit: draft.stockUnit,
            stockAlertAmount: draft.stockAlertAmount,
            isStockNotificationEnabled: draft.isStockNotificationEnabled,
            memo: draft.memo
        )
    }
}

// MARK: - 登録済みのお薬から入力内容を作る(編集画面用)

extension MedicationDraft {
    
    init(medication: Medication) {
        self.init(
            image: medication.imageData.flatMap { UIImage(data: $0) },
            name: medication.name,
            amount: medication.dose.amount,
            unit: medication.dose.unit,
            timing: medication.timing,
            customTiming: medication.customTiming,
            notifications: medication.notifications,
            isStockManagementEnabled: medication.isStockManagementEnabled,
            stockAmount: medication.stockAmount,
            stockUnit: medication.stockUnit,
            stockAlertAmount: medication.stockAlertAmount,
            isStockNotificationEnabled: medication.isStockNotificationEnabled,
            memo: medication.memo
        )
        
        // 単位の一覧にない単位が選ばれていたら、一覧に加える
        for usedUnit in [unit, stockUnit] where !units.contains(usedUnit) {
            units.append(usedUnit)
        }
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

// MARK: - ダミーデータ（後で実データに差し替える）

extension Medication {
    
    /// 使用中のお薬（「飲んだお薬を選ぶ」シートに並べる）
    static let activeSamples: [Medication] = [
        Medication(name: "薬Aああああああああああああ", dose: Dose(amount: 1, unit: "錠"), timing: .afterMeal),
        Medication(name: "薬B", dose: Dose(amount: 1, unit: "包"), timing: .afterWakingUp),
        Medication(name: "薬C", dose: Dose(amount: 1, unit: "錠"), timing: .beforeBed),
        Medication(name: "薬D", dose: Dose(amount: 1, unit: "錠"), timing: .asNeeded)
    ]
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
