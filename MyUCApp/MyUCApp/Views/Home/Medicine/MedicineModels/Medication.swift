
import Foundation
import SwiftData

// MARK: - お薬

/// CloudKit に対応するため、すべての項目に初期値を付けるか、nil 可にしています。
/// 「必須」の項目は、保存の形では必須にできないので、`validationErrors` で確認します。
@Model
final class Medication {
    
    // MARK: 管理用
    
    var id: UUID = UUID()
    var isActive: Bool = true               // 使用中かどうか
    var createdAt: Date = Date()
    var updatedAt: Date = Date()
    
    // MARK: 基本情報
    
    @Attribute(.externalStorage)
    var imageData: Data?                    // 画像(任意)
    var name: String = ""                   // 必須
    
    // MARK: 服用
    
    var doseAmount: Double = 1              // 必須:1回の服用量
    var doseUnit: MedicationUnit?           // 服用の単位(CloudKit のため nil 可の型。実際は nil にしない)
    
    var timingRawValue: String = MedicationTiming.afterMeal.rawValue   // 必須
    var customTiming: String?               // 「その他」のときだけ必須
    
    // MARK: 服用通知(最大6件)
    
    @Relationship(deleteRule: .cascade, inverse: \MedicationReminder.medication)
    var reminders: [MedicationReminder]? = []
    
    // MARK: 服用の記録(お薬を削除しても、記録は残す)
    
    @Relationship(deleteRule: .nullify, inverse: \TakingMedicationModel.medication)
    var takingRecords: [TakingMedicationModel]? = []
    
    // MARK: 在庫管理
    
    var isStockManagementEnabled: Bool = false
    var stockAmount: Double?                // 管理オンのとき必須
    var stockUnit: MedicationUnit?          // 管理オンのとき必須(服用の単位とは別)
    
    var isStockAlertEnabled: Bool = false   // 管理オンのときだけ使う
    var stockAlertAmount: Double?           // アラートオンのとき必須
    
    // MARK: メモ
    
    var memo: String?                       // 空文字は nil にする
    
    // MARK: 初期化
    
    init(
        name: String,
        doseAmount: Double = 1,
        doseUnit: MedicationUnit? = nil,
        timing: MedicationTiming = .afterMeal,
        customTiming: String? = nil
    ) {
        self.name = name
        self.doseAmount = doseAmount
        self.doseUnit = doseUnit
        self.timingRawValue = timing.rawValue
        self.customTiming = customTiming
    }
}

// MARK: - 服用タイミング・在庫アラートの単位

extension Medication {
    
    /// 保存しているのは文字列です。画面では、この enum を使います。
    var timing: MedicationTiming {
        get { MedicationTiming(rawValue: timingRawValue) ?? .afterMeal }
        set { timingRawValue = newValue.rawValue }
    }
    
    /// 在庫アラートの単位は、在庫の単位と同じです(別には保存しません)。
    var stockAlertUnit: MedicationUnit? {
        stockUnit
    }
    
    /// 服用量の表示用の文字。例: 1 → "1錠"、0.5 → "0.5錠"
    var doseText: String {
        Self.doseText(amount: doseAmount, unitName: doseUnit?.name ?? "")
    }
    
    /// 数と単位の名前から、服用量の表示用の文字を作る(服用の記録でも使う)
    static func doseText(amount: Double, unitName: String) -> String {
        let isWhole = amount.rounded() == amount
        let number = isWhole ? String(Int(amount)) : String(amount)
        return number + unitName
    }
}

// MARK: - 保存前の整え方

extension Medication {
    
    /// 1つのお薬に登録できる通知の上限
    static let maxReminderCount = 6
    
    /// 保存する前に呼ぶ。入力を、仕様どおりの形に整える。
    func normalize() {
        
        name = name.trimmingCharacters(in: .whitespacesAndNewlines)
        
        // 「その他」以外では、その他の文字列は持たない。空は nil にする。
        if timing.requiresCustomText {
            customTiming = Self.nilIfBlank(customTiming)
        } else {
            customTiming = nil
        }
        
        // 在庫管理がオフなら、在庫に関する項目は持たない。
        if !isStockManagementEnabled {
            stockAmount = nil
            stockUnit = nil
            isStockAlertEnabled = false
        }
        
        // 在庫アラートがオフなら、通知する残量は持たない。
        if !isStockAlertEnabled {
            stockAlertAmount = nil
        }
        
        memo = Self.nilIfBlank(memo)
        updatedAt = Date()
    }
    
    /// 空文字・空白だけの文字は nil、それ以外はそのまま返す
    private static func nilIfBlank(_ text: String?) -> String? {
        
        guard let text,
              !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        else { return nil }
        
        return text
    }
}

// MARK: - 検証

extension Medication {
    
    /// 保存してよい状態か
    var isValid: Bool {
        validationErrors.isEmpty
    }
    
    /// 必須項目や、数字の範囲に問題がないかを確認する。問題がなければ空。
    var validationErrors: [MedicationValidationError] {
        Self.validationErrors(
            name: name,
            doseAmount: doseAmount,
            hasDoseUnit: doseUnit != nil,
            timing: timing,
            customTiming: customTiming,
            reminders: (reminders ?? []).map {
                (title: $0.title, hour: $0.hour, minute: $0.minute)
            },
            isStockManagementEnabled: isStockManagementEnabled,
            stockAmount: stockAmount,
            hasStockUnit: stockUnit != nil,
            isStockAlertEnabled: isStockAlertEnabled,
            stockAlertAmount: stockAlertAmount
        )
    }
    
    /// お薬と、入力中の下書き(MedicationDraft)で、同じルールを使うための検証
    static func validationErrors(
        name: String,
        doseAmount: Double,
        hasDoseUnit: Bool,
        timing: MedicationTiming,
        customTiming: String?,
        reminders: [(title: String, hour: Int, minute: Int)],
        isStockManagementEnabled: Bool,
        stockAmount: Double?,
        hasStockUnit: Bool,
        isStockAlertEnabled: Bool,
        stockAlertAmount: Double?
    ) -> [MedicationValidationError] {
        
        var errors: [MedicationValidationError] = []
        
        // 名前*
        if name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            errors.append(.nameIsEmpty)
        }
        
        // 1回の服用量*
        if doseAmount <= 0 {
            errors.append(.doseAmountIsNotPositive)
        }
        
        // 服用の単位(nil にしない)
        if !hasDoseUnit {
            errors.append(.doseUnitIsMissing)
        }
        
        // 服用タイミング*(「その他」のときは、その他の文字列も必須)
        if timing.requiresCustomText,
           (customTiming ?? "").trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            errors.append(.customTimingIsEmpty)
        }
        
        // 服用通知(最大6件。タイトル*と時間*)
        if reminders.count > Self.maxReminderCount {
            errors.append(.tooManyReminders)
        }
        
        if reminders.contains(where: { $0.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }) {
            errors.append(.reminderTitleIsEmpty)
        }
        
        if reminders.contains(where: { !(0...23).contains($0.hour) || !(0...59).contains($0.minute) }) {
            errors.append(.reminderTimeIsInvalid)
        }
        
        // 在庫管理(オンのとき:現在の在庫数*、在庫の単位*)
        if isStockManagementEnabled {
            
            if let stockAmount {
                if stockAmount < 0 { errors.append(.stockAmountIsNegative) }
            } else {
                errors.append(.stockAmountIsMissing)
            }
            
            if !hasStockUnit {
                errors.append(.stockUnitIsMissing)
            }
            
            // 在庫アラート(オンのとき:通知する残量*)
            if isStockAlertEnabled {
                
                if let stockAlertAmount {
                    if stockAlertAmount < 0 { errors.append(.stockAlertAmountIsNegative) }
                } else {
                    errors.append(.stockAlertAmountIsMissing)
                }
            }
        }
        
        return errors
    }
}

// MARK: - 検証のエラー

enum MedicationValidationError: Error, Hashable {
    
    case nameIsEmpty
    case doseAmountIsNotPositive
    case doseUnitIsMissing
    case customTimingIsEmpty
    case tooManyReminders
    case reminderTitleIsEmpty
    case reminderTimeIsInvalid
    case stockAmountIsMissing
    case stockAmountIsNegative
    case stockUnitIsMissing
    case stockAlertAmountIsMissing
    case stockAlertAmountIsNegative
    
    /// 画面に出す文言
    var message: String {
        switch self {
        case .nameIsEmpty:                 "お薬の名前を入力してください"
        case .doseAmountIsNotPositive:     "1回の服用量は、0より大きい数にしてください"
        case .doseUnitIsMissing:           "服用の単位を選んでください"
        case .customTimingIsEmpty:         "服用タイミングの「その他」を入力してください"
        case .tooManyReminders:            "通知は\(Medication.maxReminderCount)件まで登録できます"
        case .reminderTitleIsEmpty:        "通知のタイトルを入力してください"
        case .reminderTimeIsInvalid:       "通知の時間が正しくありません"
        case .stockAmountIsMissing:        "現在の在庫数を入力してください"
        case .stockAmountIsNegative:       "現在の在庫数は、0以上の数にしてください"
        case .stockUnitIsMissing:          "在庫の単位を選んでください"
        case .stockAlertAmountIsMissing:   "通知する残量を入力してください"
        case .stockAlertAmountIsNegative:  "通知する残量は、0以上の数にしてください"
        }
    }
}
