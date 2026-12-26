
import Foundation
import SwiftData

// MARK: - 服用通知

/// お薬ごとに、複数件(最大6件)持てる通知です。
/// 時間は日付を持たせず、時(0〜23)と分(0〜59)の数字で保存します。
@Model
final class MedicationReminder {

    var id: UUID = UUID()
    var title: String = ""          // 必須
    var hour: Int = 8               // 必須(0〜23)
    var minute: Int = 0             // 必須(0〜59)

    /// どのお薬の通知か。
    /// 逆方向(お薬側の reminders)は Medication で定義します。
    var medication: Medication?

    init(title: String, hour: Int = 8, minute: Int = 0) {
        self.title = title.trimmingCharacters(in: .whitespacesAndNewlines)
        self.hour = min(max(hour, 0), 23)
        self.minute = min(max(minute, 0), 59)
    }
}

// MARK: - 検証・表示用

extension MedicationReminder {

    /// 必須項目が入っていて、時間が正しい範囲か
    var isValid: Bool {
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        && (0...23).contains(hour)
        && (0...59).contains(minute)
    }

    /// DatePicker などで使うための Date(保存はされません。今日の日付に、時と分を合わせたものです)
    var timeDate: Date {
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

    /// 例: 8:00 → "8:00"、20:05 → "20:05"
    var timeText: String {
        String(format: "%d:%02d", hour, minute)
    }
}
