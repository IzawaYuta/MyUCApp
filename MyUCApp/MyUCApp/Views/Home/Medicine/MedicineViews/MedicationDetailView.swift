
import SwiftUI
import SwiftData
import UIKit

// MARK: - お薬詳細画面

struct MedicationDetailView: View {
    
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    /// 表示するお薬(SwiftData のモデル。内容が変わると、画面も自動で更新される)
    let medication: Medication
    
    /// 編集して保存したあとに呼ぶ(保存は、この画面の中で済ませています)
    let onSave: () -> Void
    
    @State private var editingDraft = MedicationDraft()     // 編集中
    @State private var isEditing = false
    @State private var saveErrorMessage: String?
    @State private var showDeleteAlert = false
    @State private var isDeleting = false
    
    init(
        medication: Medication,
        onSave: @escaping () -> Void = {}
    ) {
        self.medication = medication
        self.onSave = onSave
    }
    
    private var hasMemo: Bool {
        !(medication.memo ?? "").trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
    
    private var isShowingSaveError: Binding<Bool> {
        Binding(
            get: { saveErrorMessage != nil },
            set: { if !$0 { saveErrorMessage = nil } }
        )
    }
    
    // MARK: - Body
    
    var body: some View {
        
        Group {
            
            if isDeleting {
                
                // 削除中は、お薬のデータを読まない(消えたデータを読んで、落ちるのを防ぐ)
                Color.clear
                
            } else {
                
                ScrollView {
                    
                    VStack(alignment: .leading, spacing: 18) {
                        
                        basicInfo
                        doseSection
                        notificationSection
                        stockSection
                        
                        if isEditing || hasMemo {
                            memoSection
                        }
                    }
                    .padding(18)
                }
            }
        }
        .background(Theme.card.ignoresSafeArea())
        .navigationTitle(isEditing ? "お薬を編集" : "お薬詳細")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(isEditing)
        .toolbar { toolbarContent }
        .alert("保存できません", isPresented: isShowingSaveError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(saveErrorMessage ?? "")
        }
        .alert("お薬を削除", isPresented: $showDeleteAlert) {
            Button("キャンセル", role: .cancel) {}
            Button("削除", role: .destructive) {
                deleteMedication()
            }
        } message: {
            Text(deleteMessage)
        }
    }
    
    // MARK: - ツールバー
    
    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        
        if isEditing {
            
            ToolbarItem(placement: .topBarLeading) {
                Button("キャンセル") {
                    isEditing = false
                }
                .foregroundStyle(Theme.secondaryText)
            }
            
            ToolbarItem(placement: .topBarTrailing) {
                Button("保存") {
                    saveChanges()
                }
                .fontWeight(.bold)
                .foregroundStyle(Theme.accent)
                .disabled(!editingDraft.isValid)
            }
            
        } else {
            
            ToolbarItemGroup(placement: .topBarTrailing) {
                
                Menu {
                    
                    Button {
                        medication.isActive.toggle()
                        try? modelContext.save()
                        rescheduleNotifications()
                    } label: {
                        Label(
                            isMedicationActive ? "使用中をやめる" : "使用中にする",
                            systemImage: isMedicationActive ? "pause.circle" : "checkmark.circle"
                        )
                    }
                    
                    Button(role: .destructive) {
                        showDeleteAlert = true
                    } label: {
                        Label("削除", systemImage: "trash")
                    }
                    
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
                .foregroundStyle(Theme.accent)
                
                Button("編集") {
                    startEditing()
                }
                .foregroundStyle(Theme.accent)
            }
        }
    }
    
    /// 削除の確認の文。削除中は、お薬のデータを読まない
    private var deleteMessage: String {
        
        guard !isDeleting else { return "" }
        
        return "\(medication.name)を削除しますか？\n服用の記録は、残ります。"
    }
    
    /// メニューの表示用。削除中は、お薬のデータを読まない
    private var isMedicationActive: Bool {
        isDeleting ? true : medication.isActive
    }
    
    // MARK: - 編集の開始と保存
    
    private func startEditing() {
        editingDraft = MedicationDraft(medication: medication)
        isEditing = true
    }
    
    /// 編集中の内容を、お薬に上書きする。
    /// キャンセルしたときは、下書きを捨てるだけなので、お薬は変わらない。
    private func saveChanges() {
        
        if let error = editingDraft.validationErrors.first {
            saveErrorMessage = error.message
            return
        }
        
        editingDraft.apply(to: medication, in: modelContext)
        rescheduleNotifications()
        
        onSave()
        isEditing = false
    }
    
    // MARK: - 削除
    
    /// お薬を削除する。服用の記録は残る(記録には、名前・服用量・単位のコピーがある)。
    /// 削除したお薬を、この画面が表示し続けて、落ちることがないように、
    /// 先に画面を閉じてから、少し待って削除する。
    private func deleteMedication() {
        
        let target = medication
        let context = modelContext
        
        // 先に印を付けて、画面を、お薬のデータを読まない表示に切り替えてから、削除する
        isDeleting = true
        dismiss()
        
        Task { @MainActor in
            await Task.yield()
            
            context.delete(target)
            try? context.save()
            await MedicationNotificationScheduler.reschedule(in: context)
        }
    }
    
    // MARK: - 通知の予約
    
    /// 服用通知の予約を、最新のお薬の状態に作り直す
    private func rescheduleNotifications() {
        let context = modelContext
        Task { await MedicationNotificationScheduler.reschedule(in: context) }
    }
    
    // MARK: - 基本情報
    
    @ViewBuilder
    private var basicInfo: some View {
        
        if isEditing {
            MedicationBasicInfoFields(draft: $editingDraft)
        } else {
            basicInfoContent
        }
    }
    
    private var basicInfoContent: some View {
        
        VStack(spacing: 14) {
            
            Group {
                
                if let image = medication.imageData.flatMap({ UIImage(data: $0) }) {
                    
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
            
            Text(medication.name)
                .font(.system(size: 21, weight: .bold))
                .foregroundStyle(Theme.primaryText)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity, alignment: .center)
        }
    }
    
    // MARK: - 服用方法
    
    private var doseSection: some View {
        
        detailSection(title: "服用方法", icon: "pills") {
            
            if isEditing {
                
                MedicationDoseFields(draft: $editingDraft)
                
            } else {
                
                detailRow(
                    title: "1回の服用量",
                    value: medication.doseText
                )
                
                detailDivider
                
                detailRow(
                    title: "服用タイミング",
                    value: timingText
                )
            }
        }
    }
    
    /// 「その他」のときは、入力された文字を表示する
    private var timingText: String {
        
        let customTiming = (medication.customTiming ?? "")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        
        if medication.timing == .other, !customTiming.isEmpty {
            return customTiming
        }
        
        return medication.timing.title
    }
    
    // MARK: - 服用通知
    
    private var notificationSection: some View {
        
        detailSection(title: "服用通知", icon: "bell") {
            
            if isEditing {
                
                MedicationNotificationFields(draft: $editingDraft)
                
            } else if sortedReminders.isEmpty {
                
                detailRow(
                    title: "通知設定",
                    value: "未設定",
                    isEnabled: false
                )
                
            } else {
                
                ForEach(sortedReminders) { reminder in
                    
                    detailRow(
                        title: reminder.title,
                        value: reminder.timeDate.formatted(
                            date: .omitted,
                            time: .shortened
                        ),
                        isEnabled: true
                    )
                }
            }
        }
    }
    
    /// 時間の順に並べた通知
    private var sortedReminders: [MedicationReminder] {
        (medication.reminders ?? [])
            .sorted { ($0.hour, $0.minute) < ($1.hour, $1.minute) }
    }
    
    // MARK: - 在庫管理
    
    private var stockSection: some View {
        
        detailSection(title: "在庫管理", icon: "archivebox") {
            
            if isEditing {
                
                MedicationStockFields(draft: $editingDraft)
                
            } else {
                
                if medication.isStockManagementEnabled {
                    
                    detailRow(
                        title: "現在の在庫",
                        value: stockText(medication.stockAmount),
                        badge: medication.isStockLow ? "不足" : nil
                    )
                    
                    detailDivider
                    
                    detailRow(
                        title: "在庫通知",
                        value: onOffText(medication.isStockAlertEnabled),
                        isEnabled: medication.isStockAlertEnabled
                    )
                    
                    if medication.isStockAlertEnabled {
                        
                        detailDivider
                        
                        detailRow(
                            title: "通知する残量",
                            value: stockText(medication.stockAlertAmount)
                        )
                    }
                } else {
                    
                    detailRow(
                        title: "在庫管理",
                        value: "未設定",
                        isEnabled: false
                    )
                }
            }
        }
    }
    
    // MARK: - メモ
    
    private var memoSection: some View {
        
        detailSection(title: "メモ", icon: "note.text") {
            
            if isEditing {
                
                MedicationMemoFields(draft: $editingDraft)
                
            } else {
                
                Text(medication.memo ?? "")
                    .font(.system(size: 14))
                    .foregroundStyle(Theme.primaryText)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
    
    // MARK: - 共通パーツ
    
    /// 閲覧中はグレーのカード、編集中は白いカード(入力欄のグレーを見分けるため)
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
            isEditing ? AnyShapeStyle(Theme.card) : AnyShapeStyle(Theme.chipGray),
            in: RoundedRectangle(cornerRadius: 16)
        )
        .overlay {
            if isEditing {
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Theme.line, lineWidth: 1)
            }
        }
    }
    
    private func detailRow(
        title: String,
        value: String,
        isEnabled: Bool? = nil,
        badge: String? = nil
    ) -> some View {
        
        HStack {
            
            Text(title)
                .font(.system(size: 13))
                .foregroundStyle(Theme.secondaryText)
            
            Spacer()
            
            if let badge {
                Text(badge)
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(Color.red)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 2)
                    .background(Color.red.opacity(0.12), in: Capsule())
            }
            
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
        isOn ? "ON" : "未設定"
    }
    
    /// 在庫数や残量と、在庫の単位。例: "30錠"
    private func stockText(_ amount: Double?) -> String {
        "\((amount ?? 0).formatted())\(medication.stockUnit?.name ?? "")"
    }
}

// MARK: - Preview

#Preview("お薬詳細") {
    let container = makeUnitPreviewContainer()
    let medication = makePreviewMedication(in: container.mainContext)
    
    NavigationStack {
        MedicationDetailView(medication: medication)
    }
    .modelContainer(container)
}

private func makePreviewMedication(in context: ModelContext) -> Medication {
    
    let units = (try? context.fetch(
        FetchDescriptor<MedicationUnit>(sortBy: [SortDescriptor(\.sortOrder)])
    )) ?? []
    
    let tablet = units.first
    
    let medication = Medication(
        name: "薬A",
        doseAmount: 2,
        doseUnit: tablet,
        timing: .afterMeal
    )
    context.insert(medication)
    
    medication.reminders = [
        MedicationReminder(title: "朝の服薬", hour: 8, minute: 0),
        MedicationReminder(title: "夜の服薬", hour: 20, minute: 0)
    ]
    
    medication.isStockManagementEnabled = true
    medication.stockAmount = 30
    medication.isStockAlertEnabled = true
    medication.stockAlertAmount = 10
    
    medication.memo = "食後に水またはぬるま湯で服用する"
    
    return medication
}
