
import SwiftUI

// MARK: - 排便の記録（1回分）

struct StoolRecord: Identifiable {
    let id: UUID
    var recordedAt: Date
    var types: [StoolType]      // 複数の種類を選べる
    
    init(id: UUID = UUID(), recordedAt: Date, types: [StoolType]) {
        self.id = id
        self.recordedAt = recordedAt
        self.types = types
    }
}

// MARK: - ダミーデータ（後で実データに差し替える）

extension StoolRecord {
    /// 今日（2026年10月12日）の6回分。古い順。
    static let samples: [StoolRecord] = {
        let calendar = Calendar(identifier: .gregorian)
        func at(_ hour: Int, _ minute: Int) -> Date {
            calendar.date(from: DateComponents(year: 2026, month: 10, day: 12, hour: hour, minute: minute))!
        }
        return [
            StoolRecord(recordedAt: at(6, 45),  types: [.soft, .blood]),
            StoolRecord(recordedAt: at(8, 20),  types: [.normal, .constipation, .diarrhea, .blood, .hard]),
            StoolRecord(recordedAt: at(8, 20),  types: [.normal, .constipation, .diarrhea, .blood, .hard]),
            StoolRecord(recordedAt: at(8, 21),  types: [.normal, .constipation, .diarrhea, .blood, .hard]),
            StoolRecord(recordedAt: at(8, 22),  types: [.normal, .constipation, .diarrhea, .blood, .hard]),
            StoolRecord(recordedAt: at(8, 23),  types: [.normal, .constipation, .diarrhea, .blood, .hard]),
            StoolRecord(recordedAt: at(11, 40), types: [.diarrhea, .blood]),
            StoolRecord(recordedAt: at(11, 40), types: [.diarrhea, .blood]),
            StoolRecord(recordedAt: at(11, 40), types: [.diarrhea, .blood]),
            StoolRecord(recordedAt: at(11, 40), types: [.diarrhea, .blood]),
            StoolRecord(recordedAt: at(15, 10), types: [.soft]),
            StoolRecord(recordedAt: at(19, 30), types: [.diarrhea]),
            StoolRecord(recordedAt: at(22, 5),  types: StoolType.allCases)   // 6種類すべて
        ]
    }()
}
