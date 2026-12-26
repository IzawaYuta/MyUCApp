
import SwiftUI
import PhotosUI
import UIKit

// MARK: - STEP 1 お薬の基本情報

struct MedicationBasicInfoView: View {
    
    @Binding var draft: MedicationDraft
    
    var body: some View {
        
        MedicationStepContainer(
            title: "お薬の基本情報",
            subtitle: "お薬の画像と名前を登録します"
        ) {
            MedicationBasicInfoFields(draft: $draft)
        }
    }
}

// MARK: - 入力欄(STEP 1 と詳細画面の編集で共通)

struct MedicationBasicInfoFields: View {
    
    @Binding var draft: MedicationDraft
    
    @State private var selectedPhoto: PhotosPickerItem?
    
    var body: some View {
        
        VStack(alignment: .leading, spacing: 24) {
            imageSection
            nameSection
        }
    }
    
    // MARK: - お薬の画像
    
    private var imageSection: some View {
        
        VStack(alignment: .leading, spacing: 12) {
            
            MedicationStepSectionTitle(title: "お薬の画像", required: false)
            
            PhotosPicker(selection: $selectedPhoto, matching: .images) {
                
                imagePreview
                    .frame(height: 180)
                    .frame(maxWidth: .infinity)
                    .chipBackground(cornerRadius: 18)
            }
            .buttonStyle(.plain)
            .onChange(of: selectedPhoto) {
                Task { await loadImage() }
            }
        }
    }
    
    @ViewBuilder
    private var imagePreview: some View {
        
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
    
    // MARK: - お薬の名前
    
    private var nameSection: some View {
        
        VStack(alignment: .leading, spacing: 12) {
            
            MedicationStepSectionTitle(title: "お薬の名前", required: true)
            
            TextField("例：ペンタサ錠", text: $draft.name)
                .font(.system(size: 15))
                .foregroundStyle(Theme.primaryText)
                .padding(16)
                .chipBackground()
        }
    }
    
    // MARK: - 画像の読み込み
    
    private func loadImage() async {
        
        guard let data = try? await selectedPhoto?.loadTransferable(type: Data.self) else {
            return
        }
        
        // 縮小と変換は、画面が止まらないように、別のところで行う(1回だけ)
        let jpegData = await Task.detached(priority: .userInitiated) {
            MedicationImageProcessor.makeJPEGData(from: data)
        }.value
        
        guard let jpegData, let image = UIImage(data: jpegData) else { return }
        
        await MainActor.run {
            draft.imageData = jpegData
            draft.image = image
        }
    }
}

// MARK: - Preview

#Preview("STEP 1 - 基本情報") {
    MedicationBasicInfoPreview()
}

private struct MedicationBasicInfoPreview: View {
    
    @State private var draft = MedicationDraft()
    
    var body: some View {
        MedicationBasicInfoView(draft: $draft)
    }
}
