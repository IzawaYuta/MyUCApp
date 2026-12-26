
import Foundation

// MARK: - 服用のタイミング

/// SwiftData / CloudKit に保存するため、String の raw 値を持たせています。
/// 保存済みのデータが読めなくなるので、case の名前は変えないでください。
enum MedicationTiming: String, Codable, CaseIterable, Identifiable {
    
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
    
    /// 「その他」のときだけ、専用の文字列の入力が必須になる
    var requiresCustomText: Bool {
        self == .other
    }
}
