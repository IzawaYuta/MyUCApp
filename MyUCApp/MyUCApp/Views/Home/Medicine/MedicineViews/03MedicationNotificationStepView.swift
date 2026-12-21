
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
    
    /// 開いている通知のシート(追加または編集)。nil のときは、シートを閉じている。
    @State private var sheetTarget: ReminderSheetTarget?
    @State private var reminderToDelete: MedicationReminderDraft?
    
    /// 通知を追加するときの、時刻の初期値(8:00)
    fileprivate static let defaultTime = Calendar.current.date(
        from: DateComponents(hour: 8, minute: 0)
    ) ?? Date()
    
    /// 1つのお薬に登録できる通知の上限
    private static let maxNotificationCount = Medication.maxReminderCount
    
    /// 通知の行の高さ(削除ボタンはこの高さの正方形)
    private static let rowHeight: CGFloat = 64
    
    // MARK: 状態
    
    private var isLimitReached: Bool {
        draft.reminders.count >= Self.maxNotificationCount
    }
    
    private var isShowingDeleteAlert: Binding<Bool> {
        Binding(
            get: { reminderToDelete != nil },
            set: { if !$0 { reminderToDelete = nil } }
        )
    }
    
    // MARK: Body
    
    var body: some View {
        
        VStack(alignment: .leading, spacing: 24) {
            notificationListSection
            addButton
        }
        .sheet(item: $sheetTarget) { target in
            MedicationReminderSheet(reminder: target.reminder) { title, time in
                saveReminder(id: target.reminder?.id, title: title, time: time)
            }
        }
        .alert(
            "通知を削除",
            isPresented: isShowingDeleteAlert,
            presenting: reminderToDelete
        ) { reminder in
            
            Button("キャンセル", role: .cancel) {}
            
            Button("削除", role: .destructive) {
                draft.reminders.removeAll { $0.id == reminder.id }
            }
            
        } message: { reminder in
            Text("\(reminder.title)の通知を削除しますか？")
        }
    }
    
    // MARK: - 通知一覧
    
    private var notificationListSection: some View {
        
        VStack(alignment: .leading, spacing: 12) {
            
            MedicationStepSectionTitle(title: "通知一覧", required: false)
            
            if draft.reminders.isEmpty {
                
                Text("通知が登録されていません")
                    .font(.system(size: 13))
                    .foregroundStyle(Theme.secondaryText)
                    .frame(maxWidth: .infinity)
                    .padding(20)
                    .chipBackground()
                
            } else {
                
                ForEach(draft.reminders) { reminder in
                    notificationRow(reminder)
                }
            }
        }
    }
    
    private func notificationRow(_ reminder: MedicationReminderDraft) -> some View {
        
        HStack(spacing: 12) {
            
            Button {
                sheetTarget = ReminderSheetTarget(reminder: reminder)
            } label: {
                
                VStack(alignment: .leading, spacing: 5) {
                    
                    Text(reminder.title)
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(Theme.primaryText)
                    
                    Text(reminder.time.formatted(date: .omitted, time: .shortened))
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
                reminderToDelete = reminder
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
                guard !isLimitReached else { return }
                sheetTarget = ReminderSheetTarget(reminder: nil)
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
    
    // MARK: - 通知の保存
    
    /// `id` が、すでにある通知なら更新し、なければ(nil なら)追加する
    private func saveReminder(id: UUID?, title: String, time: Date) {
        
        if let id, let index = draft.reminders.firstIndex(where: { $0.id == id }) {
            
            draft.reminders[index].title = title
            draft.reminders[index].time = time
            
        } else {
            
            draft.reminders.append(
                MedicationReminderDraft(title: title, time: time)
            )
        }
    }
}

// MARK: - 開く通知のシートの指定

/// `reminder` が nil なら「追加」、あれば、その通知の「編集」
private struct ReminderSheetTarget: Identifiable {
    let id = UUID()
    let reminder: MedicationReminderDraft?
}

// MARK: - 通知の追加・編集シート

/// 開くたびに、新しく作られるので、入力中の値(通知名・時刻)は、
/// 開いた時点の通知の内容で、始まります。
private struct MedicationReminderSheet: View {
    
    @Environment(\.dismiss) private var dismiss
    
    let reminder: MedicationReminderDraft?
    let onSave: (String, Date) -> Void
    
    @State private var title: String
    @State private var time: Date
    
    init(
        reminder: MedicationReminderDraft?,
        onSave: @escaping (String, Date) -> Void
    ) {
        self.reminder = reminder
        self.onSave = onSave
        _title = State(initialValue: reminder?.title ?? "")
        _time = State(initialValue: reminder?.time ?? MedicationNotificationFields.defaultTime)
    }
    
    private var trimmedTitle: String {
        title.trimmingCharacters(in: .whitespacesAndNewlines)
    }
    
    private var isEditing: Bool {
        reminder != nil
    }
    
    var body: some View {
        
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
                        dismiss()
                    }
                    .foregroundStyle(Theme.secondaryText)
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button(isEditing ? "更新" : "追加") {
                        onSave(trimmedTitle, time)
                        dismiss()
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
            
            TextField("例：朝の服薬", text: $title)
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
                selection: $time,
                displayedComponents: .hourAndMinute
            )
            .datePickerStyle(.wheel)
            .labelsHidden()
            .frame(maxWidth: .infinity)
        }
    }
}

// MARK: - Preview

#Preview("STEP 3 - 通知設定") {
    MedicationNotificationPreview()
}

private struct MedicationNotificationPreview: View {
    
    @State private var draft = MedicationDraft(
        reminders: [
            MedicationReminderDraft(
                title: "朝の服薬",
                time: Calendar.current.date(
                    from: DateComponents(hour: 8, minute: 0)
                )!
            ),
            MedicationReminderDraft(
                title: "昼の服薬",
                time: Calendar.current.date(
                    from: DateComponents(hour: 12, minute: 30)
                )!
            ),
            MedicationReminderDraft(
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
