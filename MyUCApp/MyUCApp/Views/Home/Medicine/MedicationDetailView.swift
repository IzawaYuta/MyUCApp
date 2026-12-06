
import SwiftUI

// MARK: - お薬詳細画面

struct MedicationDetailView: View {

    let draft: MedicationDraft

    var body: some View {

        ScrollView {

            VStack(alignment: .leading, spacing: 18) {

                // MARK: 基本情報

                basicInfo

                // MARK: 服用方法

                detailSection(title: "服用方法", icon: "pills") {

                    detailRow(
                        title: "1回の服用量",
                        value: "\(Dose(amount: draft.amount, unit: draft.unit).text)"
                    )

                    Divider().overlay(Theme.line)

                    detailRow(
                        title: "服用タイミング",
                        value: draft.timing.title
                    )
                }

                // MARK: 服用通知
                
                detailSection(title: "服用通知", icon: "bell") {
                    
                    if draft.notifications.isEmpty {
                        
                        detailRow(
                            title: "通知設定",
                            value: "未設定",
                            isEnabled: false
                        )
                        
                    } else {
                        
                        ForEach(draft.notifications) { notification in
                            
                            detailRow(
                                title: notification.title,
                                value: notification.time.formatted(
                                    date: .omitted,
                                    time: .shortened
                                ),
                                isEnabled: true
                            )
                        }
                    }
                }
                
                // MARK: 在庫管理

                detailSection(title: "在庫管理", icon: "archivebox") {

                    detailRow(
                        title: "在庫管理",
                        value: draft.isStockManagementEnabled ? "ON" : "OFF",
                        isEnabled: draft.isStockManagementEnabled
                    )

                    if draft.isStockManagementEnabled {

                        Divider().overlay(Theme.line)

                        detailRow(
                            title: "現在の在庫",
                            value: "\(draft.stockAmount.formatted())\(draft.stockUnit)"
                        )

                        Divider().overlay(Theme.line)

                        detailRow(
                            title: "在庫通知",
                            value: draft.isStockNotificationEnabled ? "ON" : "OFF",
                            isEnabled: draft.isStockNotificationEnabled
                        )

                        if draft.isStockNotificationEnabled {

                            Divider().overlay(Theme.line)

                            detailRow(
                                title: "通知する残量",
                                value: "\(draft.stockAlertAmount.formatted())\(draft.stockUnit)"
                            )
                        }
                    }
                }

                // MARK: メモ

                if !draft.memo.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {

                    detailSection(title: "メモ", icon: "note.text") {

                        Text(draft.memo)
                            .font(.system(size: 14))
                            .foregroundStyle(Theme.primaryText)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
            .padding(18)
        }
        .background(Theme.card.ignoresSafeArea())
        .navigationTitle("お薬詳細")
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: - 基本情報

    private var basicInfo: some View {

        VStack(spacing: 14) {

            Group {

                if let image = draft.image {

                    Image(uiImage: image)
                        .resizable()
                        .scaledToFit()

                } else {

                    Image(systemName: "pills")
                        .resizable()
                        .scaledToFit()
                        .foregroundStyle(Theme.accentDark)
                        .padding(35)
                }
            }
            .frame(height: 150)
            .frame(maxWidth: .infinity)
            .background(
                Theme.chipGray,
                in: RoundedRectangle(cornerRadius: 18)
            )

            Text(draft.name)
                .font(.system(size: 21, weight: .bold))
                .foregroundStyle(Theme.primaryText)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    // MARK: - セクション

    private func detailSection<Content: View>(
        title: String,
        icon: String,
        @ViewBuilder content: () -> Content
    ) -> some View {

        VStack(alignment: .leading, spacing: 16) {

            HStack(spacing: 8) {

                Image(systemName: icon)
                    .foregroundStyle(Theme.accentDark)

                Text(title)
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(Theme.primaryText)
            }

            VStack(spacing: 12) {
                content()
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            Theme.chipGray,
            in: RoundedRectangle(cornerRadius: 16)
        )
    }

    // MARK: - 項目行

    private func detailRow(
        title: String,
        value: String,
        isEnabled: Bool? = nil
    ) -> some View {

        HStack {

            Text(title)
                .font(.system(size: 13))
                .foregroundStyle(Theme.secondaryText)

            Spacer()

            Text(value)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(
                    isEnabled == nil
                    ? Theme.primaryText
                    : (isEnabled! ? Theme.accentDark : Theme.secondaryText)
                )
        }
    }
}
