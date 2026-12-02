
import SwiftUI

// MARK: - 排便の履歴（今日の分）

/// NavigationStack の中で push して使う想定です（戻るボタンは標準のもの）。
/// Theme.swift と HomeModels.swift（HomeFormatters）を使っています。
struct StoolHistoryView: View {
    var records: [StoolRecord] = StoolRecord.samples
    var today: Date = HomeDisplayData.sample.today
    
    /// 新しい記録を上にして、古い順の番号（1回目、2回目…）を付ける
    private var numbered: [(number: Int, record: StoolRecord)] {
        let ascending = records.sorted { $0.recordedAt < $1.recordedAt }
        return ascending.enumerated().map { (index, record) in
            (number: index + 1, record: record)
        }
        .reversed()
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 10) {
                    SummaryCard(records: records, date: today)
                        .padding(.bottom, 4)
                    
                    ForEach(numbered, id: \.record.id) { item in
                        StoolRecordCard(number: item.number, record: item.record)
                    }
                }
                .padding(.horizontal, 18)
                .padding(.bottom, 24)
            }
            .background(GreenGradientBackground())
            .navigationTitle("排便の履歴")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

// MARK: - 今日の合計

private struct SummaryCard: View {
    let records: [StoolRecord]
    let date: Date
    
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 8), count: 3)
    
    /// 種類ごとの回数（1回の記録に複数の種類があれば、それぞれ数える）
    private func count(of type: StoolType) -> Int {
        records.reduce(0) { $0 + $1.types.filter { $0 == type }.count }
    }
    
    var body: some View {
        VStack(spacing: 12) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 0) {
                    Text("今日の排便")
                        .font(.system(size: 20, weight: .bold))
                    Text("\(HomeFormatters.monthDay.string(from: date)) \(HomeFormatters.weekday.string(from: date))")
                        .font(.system(size: 15))
                        .foregroundStyle(Theme.secondaryText)
                }
                Spacer()
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text("\(records.count)")
                        .font(Font(UIFont.monospacedDigitSystemFont(ofSize: 44, weight: .bold)))
                    Text("回")
                        .font(.system(size: 18, weight: .bold))
                }
            }
            .foregroundStyle(Theme.accentDark)
            .padding(.horizontal, 4)
            
            LazyVGrid(columns: columns, spacing: 8) {
                ForEach(StoolType.allCases) { type in
                    SummaryTypeTile(type: type, count: count(of: type))
                }
            }
        }
        .padding(.horizontal, 14)
        .padding(.top, 14)
        .padding(.bottom, 12)
//        .background(Color.white.opacity(0.8), in: RoundedRectangle(cornerRadius: 18, style: .continuous))
        .cardBackground(cornerRadius: 18, fill: Color.white.opacity(0.65))
    }
}

/// 合計カードの中の、種類ごとの小さなタイル
private struct SummaryTypeTile: View {
    let type: StoolType
    let count: Int
    
    var body: some View {
        HStack(spacing: 1) {
            type.stoolTypeImage
                .resizable()
                .scaledToFit()
                .frame(width: 44, height: 44)
//            Spacer(minLength: 1)
            VStack(alignment: .trailing, spacing: 2) {
                Text(type.stoolTypeName)
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(Theme.secondaryText)
                HStack(alignment: .firstTextBaseline, spacing: 1) {
                    // 透明な "100" で3桁分の幅を確保し、実際の数字を右寄せで重ねる
                    ZStack(alignment: .trailing) {
                        Text("100").hidden()
                        Text("\(count)")
                    }
                    .font(Font(UIFont.monospacedDigitSystemFont(ofSize: 16, weight: .bold)))
                    Text("回")
                        .font(.system(size: 10, weight: .bold))
                }
                .foregroundStyle(Theme.primaryText)
                .padding(.horizontal, 1)
            }
        }
        .padding(.top, 10)
        .padding(.bottom, 8)
        .frame(maxWidth: .infinity)
        .cardBackground(cornerRadius: 13, fill: Color.white.opacity(0.8))
        .opacity(count == 0 ? 0.45 : 1)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(type.stoolTypeName) \(count)回")
    }
}

// MARK: - 1回分のカード

private struct StoolRecordCard: View {
    let number: Int
    let record: StoolRecord
    
    /// 1つの記録に入る種類の最大数
    private static let maxTypes = 6
    
    /// 6つ分の同じ幅の枠。種類が少なくても、1つ分の大きさと位置は変わらない
    private let tileColumns = Array(
        repeating: GridItem(.flexible(), spacing: 6, alignment: .top),
        count: StoolRecordCard.maxTypes
    )
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                HStack(alignment: .firstTextBaseline, spacing: 1) {
                    Text("\(number)")
                        .font(Font(UIFont.monospacedDigitSystemFont(ofSize: 17, weight: .bold)))
                    Text("回目")
                        .font(.system(size: 13, weight: .bold))
                }
                .foregroundStyle(.white)
                .padding(.leading, 12)
                .padding(.trailing, 14)
                .padding(.vertical, 3)
                .background(Theme.accent, in: Capsule())
                
                Text(HomeFormatters.time.string(from: record.recordedAt))
                    .font(Font(UIFont.monospacedDigitSystemFont(ofSize: 15, weight: .bold)))
                    .foregroundStyle(Theme.primaryText)
            }
            
            LazyVGrid(columns: tileColumns, spacing: 0) {
                // 同じ種類が複数あっても動くよう、並び順の番号を id にする
                ForEach(Array(record.types.prefix(Self.maxTypes).enumerated()), id: \.offset) { _, type in
                    StoolTile(type: type)
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardBackground(cornerRadius: 18, fill: Color.white.opacity(0.8))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(
            "\(number)回目 \(HomeFormatters.time.string(from: record.recordedAt)) "
            + record.types.map(\.stoolTypeName).joined(separator: "、")
        )
    }
}

// MARK: - 種類のタイル（丸い絵＋名前）

private struct StoolTile: View {
    let type: StoolType
    
    var body: some View {
        VStack(spacing: 4) {
            type.stoolTypeImage
                .resizable()
                .scaledToFit()
                .frame(width: 45, height: 45)
            Text(type.stoolTypeName)
                .font(.system(size: 12))
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - プレビュー

struct StoolHistoryView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            StoolHistoryView()
        }
    }
}
