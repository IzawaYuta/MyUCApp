
import SwiftUI
import PhotosUI
import UIKit

// MARK: - STEP 1 お薬の基本情報

struct MedicationBasicInfoView: View {
    
    @Binding var draft: MedicationDraft
    
    @State private var selectedPhoto: PhotosPickerItem?
    
    var body: some View {
        
        MedicationStepContainer(
            title: "お薬の基本情報",
            subtitle: "お薬の画像と名前を登録します"
        ) {
            
            VStack(alignment: .leading, spacing: 24) {
                
                // MARK: お薬の画像
                
                VStack(alignment: .leading, spacing: 12) {
                    
                    MedicationStepSectionTitle(title: "1/2 お薬の画像", required: false)
                    
                    PhotosPicker(
                        selection: $selectedPhoto,
                        matching: .images
                    ) {
                        
                        ZStack {
                            
                            RoundedRectangle(cornerRadius: 18)
                                .fill(Theme.chipGray)
                            
                            if let image = draft.image {
                                
                                Image(uiImage: image)
                                    .resizable()
                                    .scaledToFit()
                                    .padding(12)
                                
                            } else {
                                
                                VStack(spacing: 10) {
                                    
                                    Image(systemName: "camera")
                                        .font(.system(size: 30))
                                        .foregroundStyle(Theme.accentDark)
                                    
                                    Text("画像を選択")
                                        .font(.system(size: 13, weight: .medium))
                                        .foregroundStyle(Theme.secondaryText)
                                }
                            }
                        }
                        .frame(height: 180)
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.plain)
                    .onChange(of: selectedPhoto) {
                        Task {
                            guard let data = try? await selectedPhoto?.loadTransferable(type: Data.self),
                                  let image = UIImage(data: data) else {
                                return
                            }
                            
                            await MainActor.run {
                                draft.image = image
                            }
                        }
                    }
                }
                
                // MARK: お薬の名前
                
                VStack(alignment: .leading, spacing: 12) {
                    
                    MedicationStepSectionTitle(title: "2/2 お薬の名前", required: true)
                    
                    TextField("例：ペンタサ錠", text: $draft.name)
                        .font(.system(size: 15))
                        .foregroundStyle(Theme.primaryText)
                        .padding(16)
                        .background(
                            Theme.chipGray,
                            in: RoundedRectangle(cornerRadius: 14)
                        )
                }
            }
        }
    }
}

// MARK: - Preview

#Preview("STEP 1 - 基本情報") {
    MedicationBasicInfoView(
        draft: .constant(MedicationDraft())
    )
}
