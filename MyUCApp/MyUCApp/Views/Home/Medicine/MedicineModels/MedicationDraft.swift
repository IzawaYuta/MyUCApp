
import Foundation
import SwiftData
import UIKit

// MARK: - お薬の入力内容(下書き)

/// 追加フローと、詳細画面の編集で、入力中の内容を持つための値型です。
/// 保存するときに、`apply(to:in:)` で `Medication` に書き込みます。
struct MedicationDraft {
    
    var image: UIImage?
    var name = ""
    
    var doseAmount: Double = 1
    var doseUnitID: UUID?       // 単位が削除されても安全なように、id で持つ
    var timing: MedicationTiming = .afterMeal
    var customTiming = ""
    
    var reminders: [MedicationReminderDraft] = []
    
    var isStockManagementEnabled = false
    var stockAmount: Double = 0
    var stockUnitID: UUID?
    var isStockAlertEnabled = false
    var stockAlertAmount: Double = 0
    
    var memo = ""
}

// MARK: - 服用通知の下書き

struct MedicationReminderDraft: Identifiable, Hashable {
    
    var id = UUID()
    var title: String
    var hour: Int
    var minute: Int
    
    init(title: String, hour: Int = 8, minute: Int = 0) {
        self.title = title
        self.hour = hour
        self.minute = minute
    }
    
    init(title: String, time: Date) {
        self.init(title: title)
        self.time = time
    }
    
    init(reminder: MedicationReminder) {
        self.init(title: reminder.title, hour: reminder.hour, minute: reminder.minute)
        self.id = reminder.id
    }
    
    /// DatePicker などで使う Date(今日の日付に、時と分を合わせたもの)
    var time: Date {
        get {
            Calendar.current.date(
                from: DateComponents(hour: hour, minute: minute)
            ) ?? Date()
        }
        set {
            let components = Calendar.current.dateComponents([.hour, .minute], from: newValue)
            hour = components.hour ?? hour
            minute = components.minute ?? minute
        }
    }
}

// MARK: - 新しいお薬の下書き

extension MedicationDraft {
    
    /// 新しいお薬の下書き。服用の単位と在庫の単位は、単位の一覧の先頭にしておく(nil にしない)。
    init(defaultUnit: MedicationUnit?) {
        self.init(doseUnitID: defaultUnit?.id, stockUnitID: defaultUnit?.id)
    }
}

// MARK: - 登録済みのお薬から作る(編集用)

extension MedicationDraft {
    
    init(medication: Medication) {
        self.init(
            image: medication.imageData.flatMap { UIImage(data: $0) },
            name: medication.name,
            doseAmount: medication.doseAmount,
            doseUnitID: medication.doseUnit?.id,
            timing: medication.timing,
            customTiming: medication.customTiming ?? "",
            reminders: (medication.reminders ?? [])
                .sorted { ($0.hour, $0.minute) < ($1.hour, $1.minute) }
                .map { MedicationReminderDraft(reminder: $0) },
            isStockManagementEnabled: medication.isStockManagementEnabled,
            stockAmount: medication.stockAmount ?? 0,
            stockUnitID: medication.stockUnit?.id,
            isStockAlertEnabled: medication.isStockAlertEnabled,
            stockAlertAmount: medication.stockAlertAmount ?? 0,
            memo: medication.memo ?? ""
        )
    }
}

// MARK: - 検証

extension MedicationDraft {
    
    /// 保存してよい状態か
    var isValid: Bool {
        validationErrors.isEmpty
    }
    
    /// お薬と同じルールで、必須項目や数字の範囲を確認する。問題がなければ空。
    var validationErrors: [MedicationValidationError] {
        Medication.validationErrors(
            name: name,
            doseAmount: doseAmount,
            hasDoseUnit: doseUnitID != nil,
            timing: timing,
            customTiming: customTiming,
            reminders: reminders.map {
                (title: $0.title, hour: $0.hour, minute: $0.minute)
            },
            isStockManagementEnabled: isStockManagementEnabled,
            stockAmount: stockAmount,
            hasStockUnit: stockUnitID != nil,
            isStockAlertEnabled: isStockAlertEnabled,
            stockAlertAmount: stockAlertAmount
        )
    }
}

// MARK: - お薬に書き込む

extension MedicationDraft {
    
    /// 下書きの内容を、お薬に書き込む。
    /// 呼ぶ前に、`validationErrors` が空であることを確認してください。
    /// 新しいお薬のときは、書き込んだあとで、`context.insert(medication)` してください。
    func apply(to medication: Medication, in context: ModelContext) {
        
        // 単位は id で持っているので、一覧から探す。
        // 見つからないとき(削除された場合など)は、先頭の単位にする。
        let units = (try? context.fetch(
            FetchDescriptor<MedicationUnit>(sortBy: [SortDescriptor(\.sortOrder)])
        )) ?? []
        
        medication.imageData = image?.jpegData(compressionQuality: 0.8)
        medication.name = name
        
        medication.doseAmount = doseAmount
        medication.doseUnit = units.first { $0.id == doseUnitID } ?? units.first
        medication.timing = timing
        medication.customTiming = customTiming
        
        applyReminders(to: medication, in: context)
        
        medication.isStockManagementEnabled = isStockManagementEnabled
        medication.stockAmount = stockAmount
        medication.stockUnit = units.first { $0.id == stockUnitID } ?? units.first
        medication.isStockAlertEnabled = isStockAlertEnabled
        medication.stockAlertAmount = stockAlertAmount
        
        medication.memo = memo
        
        // 名前の空白、「その他」以外の文字列、オフの在庫項目、空のメモを、仕様どおりに整える
        medication.normalize()
    }
    
    /// 通知を、下書きの内容に合わせる。
    /// 同じ id の通知は更新し、なくなった通知は削除し、新しい通知は追加する。
    private func applyReminders(to medication: Medication, in context: ModelContext) {
        
        var existing = Dictionary(
            (medication.reminders ?? []).map { ($0.id, $0) },
            uniquingKeysWith: { first, _ in first }
        )
        
        var result: [MedicationReminder] = []
        
        for draft in reminders {
            
            let title = draft.title.trimmingCharacters(in: .whitespacesAndNewlines)
            
            if let reminder = existing.removeValue(forKey: draft.id) {
                reminder.title = title
                reminder.hour = draft.hour
                reminder.minute = draft.minute
                result.append(reminder)
            } else {
                result.append(
                    MedicationReminder(title: title, hour: draft.hour, minute: draft.minute)
                )
            }
        }
        
        for removed in existing.values {
            context.delete(removed)
        }
        
        medication.reminders = result
    }
}
