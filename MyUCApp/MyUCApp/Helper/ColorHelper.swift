
import SwiftUI

enum ColorHelper: CaseIterable, Identifiable {
    case accentGreen
    
    var id: Self { self }
    
    var color: Color {
        switch self {
        case .accentGreen:
            return Color(hex: 0x008000)
        }
    }
}

struct ColorHelperView: View {
    var body: some View {
        List {
            ForEach(ColorHelper.allCases) { item in
                HStack {
                    Text(String(describing: item))
                    
                    Spacer()
                    
                    RoundedRectangle(cornerRadius: 8)
                        .fill(item.color)
                        .frame(width: 80, height: 40)
                }
            }
        }
    }
}

#Preview {
    ColorHelperView()
}
