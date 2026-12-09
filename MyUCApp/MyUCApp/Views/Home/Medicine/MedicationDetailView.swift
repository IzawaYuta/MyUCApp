
import SwiftUI

// MARK: - お薬詳細画面

struct MedicationDetailView: View {
    
    let draft: MedicationDraft
    
    private var hasMemo: Bool {
        !draft.memo.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
    
    var body: some View {
        
        ScrollView {
            
            VStack(alignment: .leading, spacing: 18) {
                
                basicInfo
                doseSection
                notificationSection
                stockSection
                
                if hasMemo {
                    memoSection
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
            .chipBackground(cornerRadius: 18)
            
            VStack(alignment: .leading, spacing: 8) {
                
                Text(draft.name)
                    .font(.system(size: 21, weight: .bold))
                    .foregroundStyle(Theme.primaryText)
                
                if draft.isStockManagementEnabled {
                    
                    Text("あと\(stockText(draft.stockAmount))")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(Theme.accentDark)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Theme.accentSoft, in: Capsule())
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
    
    // MARK: - 服用方法
    
    private var doseSection: some View {
        
        detailSection(title: "服用方法", icon: "pills") {
            
            detailRow(
                title: "1回の服用量",
                value: Dose(amount: draft.amount, unit: draft.unit).text
            )
            
            detailDivider
            
            detailRow(
                title: "服用タイミング",
                value: draft.timing.title
            )
        }
    }
    
    // MARK: - 服用通知
    
    private var notificationSection: some View {
        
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
    }
    
    // MARK: - 在庫管理
    
    private var stockSection: some View {
        
        detailSection(title: "在庫管理", icon: "archivebox") {
            
            detailRow(
                title: "在庫管理",
                value: onOffText(draft.isStockManagementEnabled),
                isEnabled: draft.isStockManagementEnabled
            )
            
            if draft.isStockManagementEnabled {
                
                detailDivider
                
                detailRow(
                    title: "現在の在庫",
                    value: stockText(draft.stockAmount)
                )
                
                detailDivider
                
                detailRow(
                    title: "在庫通知",
                    value: onOffText(draft.isStockNotificationEnabled),
                    isEnabled: draft.isStockNotificationEnabled
                )
                
                if draft.isStockNotificationEnabled {
                    
                    detailDivider
                    
                    detailRow(
                        title: "通知する残量",
                        value: stockText(draft.stockAlertAmount)
                    )
                }
            }
        }
    }
    
    // MARK: - メモ
    
    private var memoSection: some View {
        
        detailSection(title: "メモ", icon: "note.text") {
            
            Text(draft.memo)
                .font(.system(size: 14))
                .foregroundStyle(Theme.primaryText)
                .frame(maxWidth: .infinity, alignment: .leading)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
    
    // MARK: - 共通パーツ
    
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
        .chipBackground(cornerRadius: 16)
    }
    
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
                .foregroundStyle(valueStyle(isEnabled: isEnabled))
        }
    }
    
    private var detailDivider: some View {
        Divider()
            .overlay(Theme.line)
    }
    
    // MARK: - 表示用の変換
    
    private func valueStyle(isEnabled: Bool?) -> AnyShapeStyle {
        
        switch isEnabled {
        case .none:
            return AnyShapeStyle(Theme.primaryText)
        case .some(true):
            return AnyShapeStyle(Theme.accentDark)
        case .some(false):
            return AnyShapeStyle(Theme.secondaryText)
        }
    }
    
    private func onOffText(_ isOn: Bool) -> String {
        isOn ? "ON" : "OFF"
    }
    
    private func stockText(_ amount: Double) -> String {
        "\(amount.formatted())\(draft.stockUnit)"
    }
}

// MARK: - Preview

#Preview("お薬詳細") {
    NavigationStack {
        MedicationDetailView(
            draft: MedicationDraft(
                name: "ペンタサ錠",
                amount: 2,
                unit: "錠",
                timing: .afterMeal,
                notifications: [
                    MedicationNotification(
                        title: "朝の服薬",
                        time: Calendar.current.date(
                            from: DateComponents(hour: 8, minute: 0)
                        ) ?? Date()
                    ),
                    MedicationNotification(
                        title: "夜の服薬",
                        time: Calendar.current.date(
                            from: DateComponents(hour: 20, minute: 0)
                        ) ?? Date()
                    )
                ],
                isStockManagementEnabled: true,
                stockAmount: 30,
                stockUnit: "錠",
                stockAlertAmount: 10,
                isStockNotificationEnabled: true,
                memo: "服用時の注意点や、医師からの指示など"
            )
        )
    }
}
