
import SwiftUI

struct HomeRecordView: View {
    
    @State private var date: Date = Date()
    let locale = Locale(identifier: "ja_JP")
    
    var actions: HomeActions = HomeActions()
    
    var data: HomeDisplayData = .sample
    @State private var showToast: Bool = false///トースト
    @State private var isConditionSheetPresented: Bool = false///今日の体調シート
    @State private var showStoolHistoryView: Bool = false///排便履歴シート
    @State private var showStoolTypeSheetView: Bool = false ///排便種類シート
    @State private var showStoolTypeToast: Bool = false ///排便種類トースト
    @State private var showMedicationPickSheet: Bool = false ///服用記録シート
    @State private var showMedicationHistoryView: Bool = false ///服用履歴シート
    @State private var showMealEntryView: Bool = false ///食事記録シート
    
    var body: some View {
        NavigationStack {
            ZStack(alignment: .topLeading) {
                CustomBackground()
                
                VStack(spacing: 15) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(date.formatted(.dateTime.year().locale(locale)))
                            .font(.system(size: 18, weight: .medium))
                            .foregroundStyle(.white.opacity(0.8))
                        
                        HStack(alignment: .lastTextBaseline, spacing: 10) {
                            Text(date.formatted(.dateTime.month().day().locale(locale)))
                                .font(.system(size: 40, weight: .bold))
                                .foregroundStyle(.white.opacity(0.8))
                            
                            Rectangle()
                                .fill(Color.white.opacity(0.25))
                                .frame(width: 1, height: 35)
                                .alignmentGuide(.lastTextBaseline) { d in d[.bottom] - 5 }
                            
                            Text(date.formatted(.dateTime.weekday(.wide).locale(locale)))
                                .font(.system(size: 20, weight: .medium))
                                .foregroundStyle(.white.opacity(0.7))
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    
                    ConditionButton(action: {
                        isConditionSheetPresented = true
                    })
                    
                    BowelCard(
                        count: data.bowelCount,
                        onQuickAdd: { showToast = true },
                        onPickType: {
                            showStoolTypeSheetView = true
                        },
                        onHistory: { showStoolHistoryView = true }
                    )
                    
                    MedicationCard(
                        taken: data.takenMedicationSlots,
                        onTap: { _ in showMedicationPickSheet = true},
                        onHistory: { showMedicationHistoryView = true}
                    )
                    MealCard(
                        recorded: data.recordedMeals,
                        onTap: { _ in showMealEntryView = true },
                        onHistory: actions.openMealHistory
                    )
                    
                    Spacer()
                }
                .padding(.horizontal, 24)
            }
            .toolbar {
                Button(action: {
                    
                }) {
                    Image(systemName: "ellipsis")
                }
            }
            .fullScreenCover(isPresented: $isConditionSheetPresented) {
                ConditionView()
            }
            .sheet(isPresented: $showStoolHistoryView) {
                StoolHistoryView3()
            }
            .sheet(isPresented: $showStoolTypeSheetView) {
                StoolTypeSheetView(showStoolTypeToast: $showStoolTypeToast)
            }
            .sheet(isPresented: $showMedicationPickSheet) {
                MedicationPickSheet()
            }
            .sheet(isPresented: $showMedicationHistoryView) {
                MedicationHistoryView()
            }
            .fullScreenCover(isPresented: $showMealEntryView) {
                MealEntryView()
            }
        }
        .toast(
            isPresented: $showToast,
            systemImage: "checkmark.circle.fill",
            message: "普通を記録しました",
            color: .green
        )
        .toast(
            isPresented: $showStoolTypeToast,
            systemImage: "checkmark.circle.fill",
            message: "排便の種類を記録しました",
            color: .green
        )
    }
}

#Preview {
    HomeRecordView()
}
