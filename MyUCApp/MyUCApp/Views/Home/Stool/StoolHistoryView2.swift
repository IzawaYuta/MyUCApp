//
//  StoolHistoryView2.swift
//  MyUCApp
//
//  Created by Engineer MacBook Air on 2026/12/02.
//


import SwiftUI

// MARK: - 排便の履歴（今日の分）2

/// NavigationStack の中で push して使う想定です（戻るボタンは標準のもの）。
/// Theme.swift、HomeModels.swift（HomeFormatters）、StoolType、
/// GreenGradientBackground、cardBackground を使っています。
struct StoolHistoryView2: View {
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
                    SummaryCard2(records: records, date: today)
                        .padding(.bottom, 4)
                    
                    ForEach(numbered, id: \.record.id) { item in
                        StoolRecordCard2(number: item.number, record: item.record)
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

private struct SummaryCard2: View {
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
                    SummaryTypeTile2(type: type, count: count(of: type))
                }
            }
        }
        .padding(.horizontal, 14)
        .padding(.top, 14)
        .padding(.bottom, 12)
        .cardBackground(cornerRadius: 18, fill: Color.white.opacity(0.65))
    }
}

/// 合計カードの中の、種類ごとの小さなタイル
private struct SummaryTypeTile2: View {
    let type: StoolType
    let count: Int
    
    var body: some View {
        HStack(spacing: 1) {
            type.stoolTypeImage
                .resizable()
                .scaledToFit()
                .frame(width: 44, height: 44)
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

// MARK: - 1回分のカード（左：回目と時刻／右：種類を3つずつ折り返し）

private struct StoolRecordCard2: View {
    let number: Int
    let record: StoolRecord
    
    /// 1段に並ぶ種類の数。4つ目からは下の段に折り返す
    private static let perRow = 3
    
    /// 3つ分の同じ幅の枠。種類が少なくても、1つ分の大きさと位置は変わらない
    private let tileColumns = Array(
        repeating: GridItem(.flexible(), spacing: 4, alignment: .top),
        count: StoolRecordCard2.perRow
    )
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            // 左：「○回目」の下に時刻
            VStack(alignment: .leading, spacing: 8) {
                HStack(alignment: .firstTextBaseline, spacing: 1) {
                    Text("\(number)")
                        .font(Font(UIFont.monospacedDigitSystemFont(ofSize: 17, weight: .bold)))
                    Text("回目")
                        .font(.system(size: 13, weight: .bold))
                }
                .foregroundStyle(.white)
                .padding(.leading, 12)
                .padding(.trailing, 12)
                .padding(.vertical, 3)
                .background(Theme.accent, in: Capsule())
                
                Text(HomeFormatters.time.string(from: record.recordedAt))
                    .font(Font(UIFont.monospacedDigitSystemFont(ofSize: 15, weight: .bold)))
                    .foregroundStyle(Theme.primaryText)
                    .padding(.leading, 4)
            }
            .frame(width: 84, alignment: .leading)
            
            // 右：種類（3つまで横、4つ目から下へ）
            LazyVGrid(columns: tileColumns, alignment: .leading, spacing: 8) {
                // 同じ種類が複数あっても動くよう、並び順の番号を id にする
                ForEach(Array(record.types.enumerated()), id: \.offset) { _, type in
                    StoolTile2(type: type)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, 14)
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

private struct StoolTile2: View {
    let type: StoolType
    
    var body: some View {
        VStack(spacing: 4) {
            type.stoolTypeImage
                .resizable()
                .scaledToFit()
                .frame(width: 50, height: 50)
            Text(type.stoolTypeName)
                .font(.system(size: 12))
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - プレビュー

struct StoolHistoryView2_Previews: PreviewProvider {
    static var previews: some View {
        NavigationStack {
            StoolHistoryView2()
        }
    }
}