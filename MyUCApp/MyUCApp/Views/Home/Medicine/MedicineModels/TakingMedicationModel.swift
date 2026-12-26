
import Foundation
import SwiftData

// MARK: - 服用記録

// MARK: - 服用の時間帯

/// SwiftData / CloudKit に保存するため、String の raw 値を持たせています。
/// 保存済みのデータが読めなくなるので、case の名前は変えないでください。
enum TakingTimeSlot: String, Codable, CaseIterable, Identifiable {

    case morning
    case noon
    case evening
    case other

    var id: Self { self }

    var title: String {
        switch self {
        case .morning: "朝"
        case .noon:    "昼"
        case .evening: "夕"
        case .other:   "ほか"
        }
    }
}

// MARK: - 服用の記録

/// その日に飲んだお薬の記録です。お薬1つの服用ごとに、1件作ります。
/// DailyRecord(その日)の入れ子として管理します。
///
/// お薬を削除しても、記録が残るように、記録した時点の名前・服用量・単位を
/// コピーして持ちます。お薬への参照は、お薬が削除されると nil になります。
@Model
final class TakingMedicationModel {

    var id: UUID = UUID()

    /// 朝・昼・夕・ほか(保存しているのは文字列。画面では `timeSlot` を使う)
    var timeSlotRawValue: String = TakingTimeSlot.morning.rawValue

    /// 飲んだ時刻(必須。省略すると、記録を作った時刻になる)
    var takenAt: Date = Date()
    
    // MARK: 記録した時点のコピー(お薬を変更・削除しても変わらない)

    var medicationName: String = ""
    var doseAmount: Double = 1
    var doseUnitName: String = ""
    
    /// 記録したときに、実際に在庫から減らした量。
    /// 在庫が足りないまま記録したときは、服用量より少ない。
    /// 削除や編集で在庫を戻すときは、この量だけを戻す。
    var stockDeductedAmount: Double = 0

    // MARK: 関連

    /// 飲んだお薬への参照。お薬が削除されると nil になる。
    /// 逆方向(お薬側の takingRecords)は Medication で定義しています。
    var medication: Medication?

    /// どの日の記録か。結び付け忘れを防ぐため、`init` で必ず受け取ります。
    /// 逆方向(DailyRecord 側の takingMedications)は DailyRecord で定義します。
    var dailyRecord: DailyRecord?
    
    // ...
    init(
        medication: Medication,
        timeSlot: TakingTimeSlot,
        dailyRecord: DailyRecord,
        amount: Double? = nil,
        takenAt: Date = Date()
    ) {
        self.medication = medication
        self.dailyRecord = dailyRecord
        self.timeSlotRawValue = timeSlot.rawValue
        self.takenAt = takenAt

        self.medicationName = medication.name
        self.doseAmount = amount ?? medication.doseAmount
        self.doseUnitName = medication.doseUnit?.name ?? ""
    }
}

// MARK: - 画面用の補助(保存されません)

extension TakingMedicationModel {

    var timeSlot: TakingTimeSlot {
        get { TakingTimeSlot(rawValue: timeSlotRawValue) ?? .other }
        set { timeSlotRawValue = newValue.rawValue }
    }

    /// 服用量の表示用の文字。例: "1錠"、"0.5錠"
    var doseText: String {
        Medication.doseText(amount: doseAmount, unitName: doseUnitName)
    }
}
