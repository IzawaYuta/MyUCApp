
import Foundation
import SwiftData

// MARK: - 単位(ユーザーが編集できる一覧)

/// 服用の単位と、在庫の単位の両方が、この一覧から選ぶ単位を参照します。
@Model
final class MedicationUnit {

    var id: UUID = UUID()
    var name: String = ""
    var sortOrder: Int = 0

    // MARK: 逆方向の関連
    // CloudKit では、関連は nil 可にして、逆方向も定義する必要があります。
    // 単位を削除したときは、参照しているお薬の単位を nil に戻します(.nullify)。

    @Relationship(deleteRule: .nullify, inverse: \Medication.doseUnit)
    var doseMedications: [Medication]? = []

    @Relationship(deleteRule: .nullify, inverse: \Medication.stockUnit)
    var stockMedications: [Medication]? = []

    init(name: String, sortOrder: Int = 0) {
        self.name = name.trimmingCharacters(in: .whitespacesAndNewlines)
        self.sortOrder = sortOrder
    }
}

// MARK: - 初期の単位

extension MedicationUnit {

    /// 初めて起動したときに登録する単位の名前(並び順はこの順)
    static let defaultNames = ["錠", "包", "個", "ml", "mg", "g", "滴"]
}

// MARK: - 単位の削除

enum MedicationUnitError: Error {
    
    /// 単位が1つしかないときは、削除できない
    case cannotDeleteLastUnit
}

extension ModelContext {
    
    /// 単位を削除する。
    /// 使っていたお薬の単位(服用・在庫)は、残った単位の先頭に置き換える。
    /// 単位が nil になることはない。
    func deleteMedicationUnit(_ unit: MedicationUnit) throws {
        
        let descriptor = FetchDescriptor<MedicationUnit>(
            sortBy: [SortDescriptor(\.sortOrder)]
        )
        let remainingUnits = try fetch(descriptor).filter { $0.id != unit.id }
        
        guard let replacement = remainingUnits.first else {
            throw MedicationUnitError.cannotDeleteLastUnit
        }
        
        for medication in Array(unit.doseMedications ?? []) {
            medication.doseUnit = replacement
        }
        
        for medication in Array(unit.stockMedications ?? []) {
            medication.stockUnit = replacement
        }
        
        delete(unit)
    }
}
