
import SwiftUI

// MARK: - お薬追加 STEP 共通レイアウト

struct MedicationStepContainer<Content: View>: View {
    
    let title: String
    let subtitle: String
    @ViewBuilder let content: Content
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                
                // MARK: タイトル
                
                VStack(alignment: .leading, spacing: 6) {
                    Text(title)
                        .font(.system(size: 20, weight: .bold))
                        .foregroundStyle(Theme.primaryText)
                    
                    Text(subtitle)
                        .font(.system(size: 13))
                        .foregroundStyle(Theme.secondaryText)
                }
                
                // MARK: 入力コンテンツ
                
                content
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.vertical, 8)
        }
    }
}

// MARK: - セクション見出し

struct MedicationStepSectionTitle: View {
    
    let title: String
    let required: Bool
    
    var body: some View {
        HStack(alignment: .center, spacing: 10) {
            Text(title)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(Theme.primaryText)
            
            if required {
                Text("必須")
                    .font(.system(size: 12))
                    .foregroundStyle(Color.red)
            }
        }
    }
}
