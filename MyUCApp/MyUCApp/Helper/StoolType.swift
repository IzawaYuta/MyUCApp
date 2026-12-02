
import SwiftUI

enum StoolType: CaseIterable, Identifiable, Hashable {
    case normal
    case constipation
    case hard
    case soft
    case diarrhea
    case blood
    
    var id: Self { self }
    
    var stoolTypeImage: Image {
        switch self {
        case .normal:       return Image("Normal")
        case .constipation: return Image("Constipation")
        case .hard:         return Image("Hard")
        case .soft:         return Image("Soft")
        case .diarrhea:     return Image("Diarrhea")
        case .blood:        return Image("Blood")
        }
    }
    
    var stoolTypeName: String {
        switch self {
        case .normal: return "普通"
        case .constipation: return "便秘"
        case .hard: return "硬便"
        case .soft: return "軟便"
        case .diarrhea: return "下痢"
        case .blood: return "血便"
        }
    }
}
