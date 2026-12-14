
import SwiftUI

// MARK: - お薬一覧画面

struct MedicationListView: View {
    
    @State private var showPickSheet = false
    @State private var showAddFlow = false
    @State private var showMedicineSaveToast: Bool = false
    @State private var showMedicineChangeToast: Bool = false
    
    @State private var medications: [Medication]
    
    init(medications: [Medication] = Medication.activeSamples) {
        _medications = State(initialValue: medications)
    }
    
    var body: some View {
        
        NavigationStack {
            
            ScrollView {
                
                // お薬の一覧
                VStack(spacing: 10) {
                    
                    ForEach(medications) { medication in
                        
                        NavigationLink {
                            MedicationDetailView(
                                medication: medication,
                                onSave: saveMedication
                            )
                        } label: {
                            MedicationListRow(medication: medication)
                        }
                        .buttonStyle(.plain)
                    }
                }
                
                if medications.isEmpty {
                    ContentUnavailableView(
                        "お薬が登録されていません",
                        systemImage: "pills",
                        description: Text("右上の＋からお薬を追加できます")
                    )
                    .padding(.top, 40)
                }
                
            }
            .padding(.horizontal, 18)
            .padding(.top, 20)
            .padding(.bottom, 24)
            .background(Theme.card.ignoresSafeArea())
            .navigationTitle("お薬一覧")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showAddFlow = true
                    } label: {
                        Image(systemName: "plus")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundStyle(Theme.accent)
                    }
                    .accessibilityLabel("お薬を追加")
                }
                
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        showPickSheet = true
                    } label: {
                        Image(systemName: "checkmark.circle")
                            .foregroundStyle(Theme.accent)
                    }
                    .accessibilityLabel("服用するお薬を選択")
                }
            }
            .sheet(isPresented: $showPickSheet) {
                MedicationPickSheet(medications: medications)
            }
            .sheet(isPresented: $showAddFlow) {
                MedicationAddFlowView(onSave: saveMedication)
            }
        }
        .toast(isPresented: $showMedicineSaveToast, systemImage: "checkmark.circle.fill", message: "お薬を登録しました", color: .green)
        .toast(isPresented: $showMedicineChangeToast, systemImage: "checkmark.circle.fill", message: "変更を保存しました", color: .green, duration: 1.5)
    }
    
    // MARK: - お薬の更新
    
    private func saveMedication(_ medication: Medication) {
        
        if let index = medications.firstIndex(where: { $0.id == medication.id }) {
            medications[index] = medication
            showMedicineChangeToast = true
        } else {
            medications.append(medication)
            showMedicineSaveToast = true
        }
    }
    
    // MARK: - 使用状態の切り替え
    
    private func toggleActive(_ id: UUID) {
        
        guard let index = medications.firstIndex(
            where: { $0.id == id }
        ) else { return }
        
        medications[index].isActive.toggle()
    }
}

// MARK: - お薬一覧の行

private struct MedicationListRow: View {
    
    let medication: Medication
    
    var body: some View {
        
        HStack(spacing: 12) {
            
            Image(systemName: "pills")
                .font(.system(size: 21))
                .foregroundStyle(Theme.accentDark)
                .frame(width: 46, height: 46)
                .background(
                    Theme.accentSoft,
                    in: RoundedRectangle(cornerRadius: 13)
                )
            
            VStack(alignment: .leading, spacing: 5) {
                
                Text(medication.name)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(Theme.primaryText)
                    .lineLimit(1)
                
                HStack(spacing: 7) {
                    
                    Text(medication.dose.text)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(Theme.accentDark)
                    
                    Text(medication.timing.title)
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.secondaryText)
                        .padding(.leading, 10)
                }
            }
            
            Spacer(minLength: 0)
            
            Image(systemName: "chevron.right")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(Theme.secondaryText)
        }
        .padding(14)
        .background(
            Theme.chipGray,
            in: RoundedRectangle(cornerRadius: 16)
        )
        .opacity(medication.isActive ? 1 : 0.5)
    }
}

#Preview("ダミーデータあり") {
    MedicationListView(
        medications: Medication.activeSamples
    )
}

#Preview("ダミーデータなし") {
    MedicationListView(
        medications: []
    )
}
