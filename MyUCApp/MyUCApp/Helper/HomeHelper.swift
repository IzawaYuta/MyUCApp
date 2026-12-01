
import SwiftUI

// MARK: - ボタンを押したときの処理（今は空。後でデータ操作や画面遷移をつなぐ）

struct HomeActions {
    var openCondition: () -> Void = {}
    var addBowelQuickly: () -> Void = {}
    var openBowelTypePicker: () -> Void = {}
    var openBowelHistory: () -> Void = {}
    var tapMedication: (MedicationSlot) -> Void = { _ in }
    var openMedicationHistory: () -> Void = {}
    var tapMeal: (MealType) -> Void = { _ in }
    var openMealHistory: () -> Void = {}
}

// MARK: - 日付

private struct DateHeader: View {
    let date: Date
    
    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(HomeFormatters.year.string(from: date))
                .font(.system(size: 13))
                .foregroundStyle(Theme.secondaryText)
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(HomeFormatters.monthDay.string(from: date))
                    .font(.system(size: 30, weight: .bold))
                Text(HomeFormatters.weekday.string(from: date))
                    .font(.system(size: 18, weight: .medium))
                    .foregroundStyle(Theme.secondaryText)
            }
            .foregroundStyle(Theme.primaryText)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}

// MARK: - 今日の体調ボタン

struct ConditionButton: View {
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: "waveform.path.ecg")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(Color.green)
                    .frame(width: 44, height: 44)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text("今日の体調を記録")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(Color.white.opacity(0.9))
                    Text("病期・症状を入力する")
                        .font(.system(size: 12))
                        .foregroundStyle(Color.white)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(.white.opacity(0.8))
            }
            .padding(.horizontal, 16)
            .frame(minHeight: 64)
            .cardBackground(cornerRadius: 18, fill: Color.white.opacity(0.3))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("今日の体調を記録する")
    }
}

// MARK: - カードの見出し

private struct CardHeader: View {
    let title: String
    var systemImage: String? = nil
    var historyLabel: String = "履歴を見る"
    var onHistory: (() -> Void)? = nil
    
    var body: some View {
        HStack {
            HStack(spacing: 6) {
                if let systemImage {
                    Image(systemName: systemImage)
                }
                Text(title)
            }
            .font(.system(size: 14, weight: .bold))
            .foregroundStyle(Theme.secondaryText)
            
            Spacer()
            
            if let onHistory {
                Button(action: onHistory) {
                    HStack(spacing: 2) {
                        Text("履歴")
                        Image(systemName: "chevron.right")
                            .font(.system(size: 11, weight: .bold))
                    }
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(Theme.accentDark)
                    .frame(minHeight: 44)
                    .padding(.leading, 12)
                }
                .accessibilityLabel(historyLabel)
            }
        }
        .frame(maxHeight: 30)
    }
}

// MARK: - 排便

struct BowelCard: View {
    let count: Int
    let onQuickAdd: () -> Void
    let onPickType: () -> Void
    let onHistory: () -> Void
    
    var body: some View {
        VStack(alignment: .leading) {
            HStack(alignment: .center, spacing: 10) {
                Image(systemName: "toilet")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(Color.green)
                    .frame(width: 44, height: 44, alignment: .center)
                
                Text("排便を記録")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(Color.white.opacity(0.9))
                
                Spacer()
                
                Button(action: onHistory) {
                    HStack(spacing: 2) {
                        Text("履歴")
                        Image(systemName: "chevron.right")
                            .font(.system(size: 9, weight: .bold))
                    }
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.white.opacity(0.8))
                    .padding(.leading, 12)
                    .padding(.trailing, 10)
                    .padding(.vertical, 6)
                    .background(Capsule().fill(Color.white.opacity(0.1)))
                }
                .buttonStyle(.plain)
                .accessibilityLabel("排便の履歴を見る")
            }
            
            
            HStack(spacing: 10) {
                Button(action: onQuickAdd) {
                    Label("すぐ記録", systemImage: "plus")
                        .font(.system(size: 15, weight: .bold))
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(Color.white.opacity(0.7))
                        .foregroundStyle(Theme.accentDark)
                }
                .clipShape(RoundedRectangle(cornerRadius: 13))
                
                Button(action: onPickType) {
                    HStack(spacing: 4) {
                        Text("種類を選ぶ")
                        Image(systemName: "chevron.right")
                            .font(.system(size: 12, weight: .medium))
                    }
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(Color.white.opacity(0.8))
                    .frame(width: 130)
                    .frame(maxHeight: .infinity)
                    .background(Color.white.opacity(0.2))
                    .overlay {
                        RoundedRectangle(cornerRadius: 13)
                            .stroke(Color.white, lineWidth: 1.5)
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: 13))
            }
            .frame(height: 56)
        }
        .padding(.horizontal, 15)
        .padding(.vertical, 15)
        .cardBackground(cornerRadius: 18, fill: Color.white.opacity(0.3))
    }
}

// MARK: - 4つの正方形ボタン（服用・食事で共通）

struct SquareRecordButton: View {
    let title: String
    let symbol: String
    let isDone: Bool
    let lightColor: Color
    let strongColor: Color
    let borderColor: Color
    let titleColor: Color
    let accessibilityText: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: symbol)
                    .font(.system(size: 20, weight: .medium))
                    .frame(width: 23, height: 23)
                
                Text(title)
                    .font(.system(size: 12, weight: .medium))
            }
            .offset(y: 2.5)
            .foregroundStyle(isDone ? Color.white : strongColor)
            .frame(width: 74, height: 74)
            .background(
                isDone ? strongColor.opacity(0.3) : lightColor.opacity(0.3),
                in: RoundedRectangle(cornerRadius: 16, style: .continuous)
            )
            .overlay {
                if isDone {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .strokeBorder(strongColor, lineWidth: 2)
                } else {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .strokeBorder(
                            borderColor,
                            style: StrokeStyle(lineWidth: 0.8, dash: [4, 3])
                        )
                }
            }
            .overlay(alignment: .topTrailing) {
                if isDone {
                    Image(systemName: "checkmark")
                        .font(.system(size: 11, weight: .heavy))
                        .foregroundStyle(Color.black)
                        .frame(width: 20, height: 20)
                        .background(Circle().fill(Color.white))
                        .offset(x: 7, y: -7)
                }
            }
        }
        .buttonStyle(.plain)
        .frame(maxWidth: .infinity)
        .accessibilityLabel(accessibilityText)
    }
}

struct MedicationCard: View {
    let taken: Set<MedicationSlot>
    let onTap: (MedicationSlot) -> Void
    let onHistory: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .center, spacing: 10) {
                Image(systemName: "pill")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(Color.green)
                    .frame(width: 44, height: 44, alignment: .center)
                
                Text("服用を記録")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(Color.white.opacity(0.9))
                
                Spacer()
                
                Button(action: onHistory) {
                    HStack(spacing: 2) {
                        Text("履歴")
                        Image(systemName: "chevron.right")
                            .font(.system(size: 9, weight: .bold))
                    }
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.white.opacity(0.8))
                    .padding(.leading, 12)
                    .padding(.trailing, 10)
                    .padding(.vertical, 6)
                    .background(Capsule().fill(Color.white.opacity(0.1)))
                }
                .buttonStyle(.plain)
                .accessibilityLabel("服用の履歴を見る")
            }
            
            HStack(spacing: 0) {
                ForEach(MedicationSlot.allCases) { slot in
                    let isDone = taken.contains(slot)
                    SquareRecordButton(
                        title: slot.title,
                        symbol: slot.symbol,
                        isDone: isDone,
                        lightColor: Color.white.opacity(0.35),
                        strongColor: slot.strongColor,
                        borderColor: Color.white,
                        titleColor: slot.strongColor,
                        accessibilityText: isDone ? "\(slot.title)の薬 服用済み" : "\(slot.title)の薬を服用した",
                        action: { onTap(slot) }
                    )
                }
            }
        }
        .cardStyle()
        .cardBackground(cornerRadius: 18, fill: Color.white.opacity(0.3))
    }
}

// MARK: - 食事記録

struct MealCard: View {
    let recorded: Set<MealType>
    let onTap: (MealType) -> Void
    let onHistory: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .center, spacing: 10) {
                Image(systemName: "fork.knife")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(Color.green)
                    .frame(width: 44, height: 44, alignment: .center)
                
                Text("食事を記録")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(Color.white.opacity(0.9))
                
                Spacer()
                
                Button(action: onHistory) {
                    HStack(spacing: 2) {
                        Text("履歴")
                        Image(systemName: "chevron.right")
                            .font(.system(size: 9, weight: .bold))
                    }
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.white.opacity(0.8))
                    .padding(.leading, 12)
                    .padding(.trailing, 10)
                    .padding(.vertical, 6)
                    .background(Capsule().fill(Color.white.opacity(0.1)))
                }
                .buttonStyle(.plain)
                .accessibilityLabel("食事の履歴を見る")
            }
            
            HStack(spacing: 0) {
                ForEach(MealType.allCases) { meal in
                    let isDone = recorded.contains(meal)
                    SquareRecordButton(
                        title: meal.title,
                        symbol: meal.symbol,
                        isDone: isDone,
                        lightColor: meal.lightColor,
                        strongColor: meal.strongColor.opacity(0.35),
                        borderColor: meal.borderColor,
                        titleColor: meal.strongColor,
                        accessibilityText: isDone ? "\(meal.title) 記録済み" : "\(meal.title)を追加",
                        action: { onTap(meal) }
                    )
                }
            }
        }
        .cardStyle()
        .cardBackground(cornerRadius: 18, fill: Color.white.opacity(0.3))
    }
}

// MARK: - 次の通院

private struct NextVisitCard: View {
    let visit: NextVisit
    let today: Date
    
    private var daysLeft: Int {
        let calendar = Calendar(identifier: .gregorian)
        let start = calendar.startOfDay(for: today)
        let end = calendar.startOfDay(for: visit.date)
        return calendar.dateComponents([.day], from: start, to: end).day ?? 0
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("次の通院")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(Theme.secondaryText)
                Spacer()
                Text("あと\(daysLeft)日")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(Theme.accentDark)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 5)
                    .background(Theme.accentSoft, in: Capsule())
            }
            .frame(minHeight: 34)
            
            HStack(spacing: 8) {
                Image(systemName: "building.2")
                    .font(.system(size: 18))
                    .foregroundStyle(Theme.secondaryText)
                Text("\(visit.hospitalName) \(visit.department)")
                    .font(.system(size: 17, weight: .bold))
                    .foregroundStyle(Theme.primaryText)
            }
            .accessibilityElement(children: .combine)
            
            HStack(spacing: 8) {
                InfoTile(symbol: "calendar", caption: "日付") {
                    Text(HomeFormatters.monthDay.string(from: visit.date))
                        .font(.system(size: 17, weight: .bold))
                    + Text(" " + HomeFormatters.weekday.string(from: visit.date))
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(Theme.secondaryText)
                }
                InfoTile(symbol: "clock", caption: "診察時間") {
                    Text(HomeFormatters.time.string(from: visit.date))
                        .font(.system(size: 17, weight: .bold))
                }
            }
            
            HStack(spacing: 6) {
                ForEach(visit.items, id: \.self) { item in
                    Text(item)
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.secondaryText)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(Theme.chipGray, in: Capsule())
                }
            }
        }
        .cardStyle()
    }
}

private struct InfoTile<Value: View>: View {
    let symbol: String
    let caption: String
    @ViewBuilder var value: () -> Value
    
    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: symbol)
                .font(.system(size: 18))
                .foregroundStyle(Theme.accentDark)
            VStack(alignment: .leading, spacing: 0) {
                Text(caption)
                    .font(.system(size: 11))
                    .foregroundStyle(Theme.secondaryText)
                value()
                    .foregroundStyle(Theme.primaryText)
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .frame(maxWidth: .infinity)
        .background(Theme.accentSoft, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .accessibilityElement(children: .combine)
    }
}
