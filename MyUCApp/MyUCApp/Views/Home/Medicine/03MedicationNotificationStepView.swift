
import SwiftUI

// MARK: - STEP 3 服用通知

struct MedicationNotificationStepView: View {
    
    @Binding var draft: MedicationDraft
    
    var body: some View {
        
        MedicationStepContainer(
            title: "服用通知",
            subtitle: "通知する名前と時刻を自由に設定できます"
        ) {
            MedicationNotificationFields(draft: $draft)
        }
    }
}

// MARK: - 入力欄(STEP 3 と詳細画面の編集で共通)

struct MedicationNotificationFields: View {
    
    @Binding var draft: MedicationDraft
    
    @State private var showNotificationSheet = false
    @State private var notificationTitle = ""
    @State private var notificationTime = MedicationNotificationFields.defaultTime
    @State private var editingNotificationID: UUID?
    @State private var notificationToDelete: MedicationNotification?
    
    private static let defaultTime = Calendar.current.date(
        from: DateComponents(hour: 8, minute: 0)
    ) ?? Date()
    
    /// 1つのお薬に登録できる通知の上限
    private static let maxNotificationCount = 6
    
    /// 通知の行の高さ(削除ボタンはこの高さの正方形)
    private static let rowHeight: CGFloat = 64
    
    // MARK: 状態
    
    private var trimmedTitle: String {
        notificationTitle.trimmingCharacters(in: .whitespacesAndNewlines)
    }
    
    private var isEditing: Bool {
        editingNotificationID != nil
    }
    
    private var isLimitReached: Bool {
        draft.notifications.count >= Self.maxNotificationCount
    }
    
    private var isShowingDeleteAlert: Binding<Bool> {
        Binding(
            get: { notificationToDelete != nil },
            set: { if !$0 { notificationToDelete = nil } }
        )
    }
    
    // MARK: Body
    
    var body: some View {
        
        VStack(alignment: .leading, spacing: 24) {
            notificationListSection
            addButton
        }
        .sheet(isPresented: $showNotificationSheet) {
            notificationSheet
        }
        .alert(
            "通知を削除",
            isPresented: isShowingDeleteAlert,
            presenting: notificationToDelete
        ) { notification in
            
            Button("キャンセル", role: .cancel) {}
            
            Button("削除", role: .destructive) {
                draft.notifications.removeAll { $0.id == notification.id }
            }
            
        } message: { notification in
            Text("\(notification.title)の通知を削除しますか？")
        }
    }
    
    // MARK: - 通知一覧
    
    private var notificationListSection: some View {
        
        VStack(alignment: .leading, spacing: 12) {
            
            MedicationStepSectionTitle(title: "通知一覧", required: false)
            
            if draft.notifications.isEmpty {
                
                Text("通知が登録されていません")
                    .font(.system(size: 13))
                    .foregroundStyle(Theme.secondaryText)
                    .frame(maxWidth: .infinity)
                    .padding(20)
                    .chipBackground()
                
            } else {
                
                ForEach(draft.notifications) { notification in
                    notificationRow(notification)
                }
            }
        }
    }
    
    private func notificationRow(_ notification: MedicationNotification) -> some View {
        
        HStack(spacing: 12) {
            
            Button {
                presentEditSheet(for: notification)
            } label: {
                
                VStack(alignment: .leading, spacing: 5) {
                    
                    Text(notification.title)
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(Theme.primaryText)
                    
                    Text(notification.time.formatted(date: .omitted, time: .shortened))
                        .font(.system(size: 13))
                        .foregroundStyle(Theme.secondaryText)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.leading, 16)
                .frame(height: Self.rowHeight)
                .chipBackground()
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            
            Button(role: .destructive) {
                notificationToDelete = notification
            } label: {
                
                Image(systemName: "trash")
                    .font(.system(size: 15))
                    .foregroundStyle(.red)
                    .frame(width: Self.rowHeight, height: Self.rowHeight)
                    .chipBackground()
            }
            .buttonStyle(.plain)
        }
    }
    
    // MARK: - 通知追加ボタン
    
    private var addButton: some View {
        
        VStack(alignment: .leading, spacing: 8) {
            
            Button {
                presentAddSheet()
            } label: {
                
                Label("通知を追加", systemImage: "plus")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(Theme.accentDark)
                    .frame(maxWidth: .infinity)
                    .padding(15)
                    .background(
                        Theme.accentSoft,
                        in: RoundedRectangle(cornerRadius: 14)
                    )
            }
            .buttonStyle(.plain)
            .disabled(isLimitReached)
            .opacity(isLimitReached ? 0.5 : 1)
            
            if isLimitReached {
                
                Text("通知は\(Self.maxNotificationCount)件まで登録できます。")
                    .font(.caption2)
                    .foregroundStyle(Theme.secondaryText)
            }
        }
    }
    
    // MARK: - 通知シート
    
    private var notificationSheet: some View {
        
        NavigationStack {
            
            VStack(alignment: .leading, spacing: 24) {
                titleField
                timePicker
                Spacer()
            }
            .padding(20)
            .background(Theme.card)
            .navigationTitle("通知を追加")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                
                ToolbarItem(placement: .cancellationAction) {
                    Button("キャンセル") {
                        showNotificationSheet = false
                    }
                    .foregroundStyle(Theme.secondaryText)
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button(isEditing ? "更新" : "追加") {
                        saveNotification()
                    }
                    .foregroundStyle(Theme.accent)
                    .disabled(trimmedTitle.isEmpty)
                }
            }
        }
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
    }
    
    private var titleField: some View {
        
        VStack(alignment: .leading, spacing: 10) {
            
            Text("通知名")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(Theme.primaryText)
            
            TextField("例：朝の服薬", text: $notificationTitle)
                .font(.system(size: 16))
                .foregroundStyle(Theme.primaryText)
                .padding(16)
                .chipBackground()
        }
    }
    
    private var timePicker: some View {
        
        VStack(alignment: .leading, spacing: 10) {
            
            Text("通知時刻")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(Theme.primaryText)
            
            DatePicker(
                "通知時刻",
                selection: $notificationTime,
                displayedComponents: .hourAndMinute
            )
            .datePickerStyle(.wheel)
            .labelsHidden()
            .frame(maxWidth: .infinity)
        }
    }
    
    // MARK: - シートの表示
    
    private func presentAddSheet() {
        guard !isLimitReached else { return }
        
        editingNotificationID = nil
        notificationTitle = ""
        notificationTime = Self.defaultTime
        showNotificationSheet = true
    }
    
    private func presentEditSheet(for notification: MedicationNotification) {
        editingNotificationID = notification.id
        notificationTitle = notification.title
        notificationTime = notification.time
        showNotificationSheet = true
    }
    
    // MARK: - 通知の保存
    
    private func saveNotification() {
        
        guard !trimmedTitle.isEmpty else { return }
        
        if let id = editingNotificationID,
           let index = draft.notifications.firstIndex(where: { $0.id == id }) {
            
            draft.notifications[index].title = trimmedTitle
            draft.notifications[index].time = notificationTime
            
        } else {
            
            draft.notifications.append(
                MedicationNotification(
                    title: trimmedTitle,
                    time: notificationTime
                )
            )
        }
        
        showNotificationSheet = false
    }
}

// MARK: - Preview

#Preview("STEP 3 - 通知設定") {
    MedicationNotificationPreview()
}

private struct MedicationNotificationPreview: View {
    
    @State private var draft = MedicationDraft(
        notifications: [
            MedicationNotification(
                title: "朝の服薬",
                time: Calendar.current.date(
                    from: DateComponents(hour: 8, minute: 0)
                )!
            ),
            MedicationNotification(
                title: "昼の服薬",
                time: Calendar.current.date(
                    from: DateComponents(hour: 12, minute: 30)
                )!
            ),
            MedicationNotification(
                title: "夜の服薬",
                time: Calendar.current.date(
                    from: DateComponents(hour: 20, minute: 0)
                )!
            )
        ]
    )
    
    var body: some View {
        MedicationNotificationStepView(draft: $draft)
    }
}
