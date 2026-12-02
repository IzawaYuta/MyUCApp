
import SwiftUI

struct HomeRecordView: View {
    
    @State private var date: Date = Date()
    let locale = Locale(identifier: "ja_JP")
    
    var actions: HomeActions = HomeActions()
    
    var data: HomeDisplayData = .sample
    @State private var isStoolTypeSheetPresented: Bool = false
    @State private var showStoolHistoryView: Bool = false
    @State private var isConditionSheetPresented: Bool = false
    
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
                        onQuickAdd: actions.addBowelQuickly,
                        onPickType: {
                            isStoolTypeSheetPresented = true
                        },
                        onHistory: { showStoolHistoryView = true }
                    )
                    
                    MedicationCard(
                        taken: data.takenMedicationSlots,
                        onTap: actions.tapMedication,
                        onHistory: actions.openMedicationHistory
                    )
                    MealCard(
                        recorded: data.recordedMeals,
                        onTap: actions.tapMeal,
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
        }
    }
}

#Preview {
    HomeRecordView()
}
