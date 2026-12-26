
import SwiftUI
import SwiftData

// MARK: - お薬一覧画面

struct MedicationListView: View {
    
    @State private var showAddFlow = false
    @State private var showMedicineSaveToast: Bool = false
    @State private var showMedicineChangeToast: Bool = false
    @State private var showStockRefillSheet = false
    @State private var showStockRefillToast = false
    
    @Query(sort: \Medication.createdAt) private var medications: [Medication]
    
    var body: some View {
        
        NavigationStack {
            
            ScrollView {
                
                // お薬の一覧
                VStack(spacing: 10) {
                    
                    ForEach(medications) { medication in
                        
                        NavigationLink {
                            MedicationDetailView(
                                medication: medication,
                                onSave: { showMedicineChangeToast = true }
                            )
                        } label: {
                            MedicationListRow(medication: medication)
                        }
                        .buttonStyle(.plain)
                    }
                }
                
                if medications.isEmpty {
                    MedicationEmptyStateView(
                        title: "お薬が登録されていません",
                        description: "右上の＋からお薬を追加できます"
                    )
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
                        showStockRefillSheet = true
                    } label: {
                        Image(systemName: "shippingbox")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundStyle(Theme.accent)
                    }
                    .accessibilityLabel("在庫を追加")
                }
            }
            .sheet(isPresented: $showAddFlow) {
                MedicationAddFlowView(onSave: { showMedicineSaveToast = true })
                    .interactiveDismissDisabled(true) //スワイプして閉じる無効化
            }
            .sheet(isPresented: $showStockRefillSheet) {
                StockRefillSheet(onSave: { showStockRefillToast = true })
            }
        }
        .toast(isPresented: $showMedicineSaveToast, systemImage: "checkmark.circle.fill", message: "お薬を登録しました", color: .green)
        .toast(isPresented: $showMedicineChangeToast, systemImage: "checkmark.circle.fill", message: "変更を保存しました", color: .green, duration: 1.5)
        .toast(isPresented: $showStockRefillToast, systemImage: "checkmark.circle.fill", message: "在庫を追加しました", color: .green, duration: 1.5)
    }
    
    // MARK: - 使用状態の切り替え
    
    private func toggleActive(_ medication: Medication) {
        medication.isActive.toggle()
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
                
                HStack(spacing: 8) {
                    
                    Text(medication.name)
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(Theme.primaryText)
                        .lineLimit(1)
                    
                    if medication.isStockLow {
                        Text("不足")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundStyle(Color.red)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 2)
                            .background(Color.red.opacity(0.12), in: Capsule())
                            .fixedSize()
                    }
                }
                
                HStack(spacing: 7) {
                    
                    Text(medication.doseText)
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
    MedicationListView()
        .modelContainer(makeListPreviewContainer(withSamples: true))
}

#Preview("ダミーデータなし") {
    MedicationListView()
        .modelContainer(makeListPreviewContainer(withSamples: false))
}

func makeListPreviewContainer(withSamples: Bool) -> ModelContainer {
    
    let container = makeUnitPreviewContainer()
    guard withSamples else { return container }
    
    let context = container.mainContext
    let units = (try? context.fetch(
        FetchDescriptor<MedicationUnit>(sortBy: [SortDescriptor(\.sortOrder)])
    )) ?? []
    
    // (名前, 単位の位置, タイミング)
    let samples: [(String, Int, MedicationTiming)] = [
        ("薬Aああああああああああああ", 0, .afterMeal),
        ("薬B", 1, .afterWakingUp),
        ("薬C", 0, .beforeBed),
        ("薬D", 0, .asNeeded)
    ]
    
    for (name, unitIndex, timing) in samples {
        let medication = Medication(
            name: name,
            doseUnit: units[unitIndex],
            timing: timing
        )
        
        // 薬Bだけ、在庫が不足している状態にする
        if name == "薬B" {
            medication.isStockManagementEnabled = true
            medication.stockAmount = 3
            medication.isStockAlertEnabled = true
            medication.stockAlertAmount = 5
        }
        
        context.insert(medication)
    }
    
    return container
}

