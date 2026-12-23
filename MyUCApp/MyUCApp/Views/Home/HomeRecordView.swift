
import SwiftUI
import SwiftData

struct HomeRecordView: View {
    
    @Environment(\.modelContext) private var modelContext
    
    /// 選んでいる日付(日付を選ぶ画面は、あとで作る)
    @State private var date: Date = Date()

    let locale = Locale(identifier: "ja_JP")
    
    var actions: HomeActions = HomeActions()
    
    var data: HomeDisplayData = .sample
    @State private var showToast: Bool = false///トースト
    @State private var showDateSheet: Bool = false ///日付シート
    @State private var isConditionSheetPresented: Bool = false///今日の体調シート
    @State private var showStoolHistoryView: Bool = false///排便履歴シート
    @State private var showStoolTypeSheetView: Bool = false ///排便種類シート
    @State private var showStoolTypeToast: Bool = false ///排便種類トースト
    @State private var medicationPickTarget: MedicationPickTarget? ///服用記録シート(選んだ日と時間帯)
    @State private var showMedicationHistoryView: Bool = false ///服用履歴シート
    @State private var showMealEntryView: Bool = false ///食事記録シート
    
    var body: some View {
        NavigationStack {
            ZStack(alignment: .topLeading) {
                CustomBackground()
                
                VStack(spacing: 15) {
                    HStack(alignment: .center, spacing: 8) {
                        
                        Button {
                            showDateSheet = true
                        } label: {
                            HStack(alignment: .center, spacing: 10) {
                                
                                Image(systemName: "chevron.up.chevron.down")
                                    .font(.system(size: 14, weight: .bold))
                                    .foregroundStyle(.white.opacity(0.8))
                                
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(date.formatted(.dateTime.year().locale(locale)))
                                        .font(Font(UIFont.monospacedDigitSystemFont(ofSize: 18, weight: .medium)))
                                        .foregroundStyle(.white.opacity(0.8))
                                    
                                    HStack(alignment: .lastTextBaseline, spacing: 10) {
                                        Text(date.formatted(.dateTime.month().day().locale(locale)))
                                            .font(Font(UIFont.monospacedDigitSystemFont(ofSize: 40, weight: .bold)))
                                            .foregroundStyle(.white.opacity(0.8))
                                        
                                        Rectangle()
                                            .fill(Color.white.opacity(0.25))
                                            .frame(width: 1, height: 35)
                                            .alignmentGuide(.lastTextBaseline) { d in d[.bottom] - 5 }
                                        
                                        Text(date.formatted(.dateTime.weekday(.wide).locale(locale)))
                                            .font(Font(UIFont.monospacedDigitSystemFont(ofSize: 20, weight: .medium)))
                                            .foregroundStyle(.white.opacity(0.7))
                                    }
                                }
                            }
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("日付を選ぶ")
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
                    
                    MedicationRecordCard(
                        date: date,
                        onTap: { slot in
                            medicationPickTarget = MedicationPickTarget(
                                timeSlot: slot,
                                dailyRecord: DailyRecord.fetchOrCreate(for: date, in: modelContext)
                            )
                        },
                        onHistory: { showMedicationHistoryView = true }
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
            .sheet(isPresented: $showDateSheet) {
                HomeDatePickerSheet(date: $date)
            }
            .sheet(isPresented: $showStoolHistoryView) {
                StoolHistoryView3()
            }
            .sheet(isPresented: $showStoolTypeSheetView) {
                StoolTypeSheetView(showStoolTypeToast: $showStoolTypeToast)
            }
            .sheet(item: $medicationPickTarget) { target in
                MedicationPickSheet(timeSlot: target.timeSlot, dailyRecord: target.dailyRecord)
            }
            .sheet(isPresented: $showMedicationHistoryView) {
                MedicationHistoryView(date: date)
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
    
    /// 選んでいる日付を、日数ぶん動かす(マイナスで、前の日)
    private func moveDate(by days: Int) {
        date = Calendar.current.date(byAdding: .day, value: days, to: date) ?? date
    }
}

// MARK: - 前の日・次の日の矢印ボタン

private struct DateArrowButton: View {
    
    let systemImage: String
    let label: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.system(size: 14, weight: .bold))
                .foregroundStyle(.white.opacity(0.9))
                .frame(width: 36, height: 36)
                .background(Circle().fill(Color.white.opacity(0.15)))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }
}

// MARK: - 服用記録シートに渡す内容(選んだ日の記録と、押した時間帯)

private struct MedicationPickTarget: Identifiable {
    let id = UUID()
    let timeSlot: TakingTimeSlot
    let dailyRecord: DailyRecord
}

#Preview {
    HomeRecordView()
}
