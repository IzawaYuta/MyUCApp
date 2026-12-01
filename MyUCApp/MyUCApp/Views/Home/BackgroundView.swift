//
//  BackgroundView.swift
//  MyUCApp
//
//  Created by Engineer MacBook Air on 2026/11/27.
//


import SwiftUI

struct BackgroundView: View {
    var body: some View {
        ZStack {
            // ベースカラー
            Color(
                red: 18 / 255,
                green: 20 / 255,
                blue: 15 / 255
            )

            // 左上のグリーングラデーション
            RadialGradient(
                stops: [
                    .init(color: Color(red: 52/255, green: 75/255, blue: 18/255), location: 0.0),
                    .init(color: Color(red: 52/255, green: 75/255, blue: 18/255).opacity(0.9), location: 0.35),
                    .init(color: Color(red: 52/255, green: 75/255, blue: 18/255).opacity(0.55), location: 0.65),
                    .init(color: Color(red: 52/255, green: 75/255, blue: 18/255).opacity(0), location: 1.0)
                ],
                center: UnitPoint(x: 0.13, y: 0.06),
                startRadius: 0,
                endRadius: 500
            )
        }
        .ignoresSafeArea()
    }
}