
import SwiftUI

// MARK: - STEP 3 服用通知

struct MedicationNotificationStepView: View {
    
    @Binding var draft: MedicationDraft
    
    @State private var showNotificationSheet = false
    @State private var notificationTitle = ""
    @State private var notificationTime = Calendar.current.date(
        from: DateComponents(hour: 8, minute: 0)
    ) ?? Date()
    @State private var editingNotificationID: UUID? = nil
    @State private var showDeleteAlert: Bool = false
    
    var body: some View {
        
        MedicationStepContainer(
            title: "服用通知",
            subtitle: "通知する名前と時刻を自由に設定できます"
        ) {
            
            VStack(alignment: .leading, spacing: 24) {
                
                // MARK: 登録済み通知
                
                VStack(alignment: .leading, spacing: 12) {
                    
                    MedicationStepSectionTitle(
                        title: "1/1 通知一覧",
                        required: false
                    )
                    
                    if draft.notifications.isEmpty {
                        
                        Text("通知が登録されていません")
                            .font(.system(size: 13))
                            .foregroundStyle(Theme.secondaryText)
                            .frame(maxWidth: .infinity)
                            .padding(20)
                            .background(
                                Theme.chipGray,
                                in: RoundedRectangle(cornerRadius: 14)
                            )
                        
                    } else {
                        
                        ForEach(draft.notifications) { notification in
                            
                            HStack(spacing: 12) {
                                
                                Button {
                                    editingNotificationID = notification.id
                                    notificationTitle = notification.title
                                    notificationTime = notification.time
                                    showNotificationSheet = true
                                } label: {
                                    
                                    VStack(alignment: .leading, spacing: 5) {
                                        
                                        Text(notification.title)
                                            .font(.system(size: 15, weight: .medium))
                                            .foregroundStyle(Theme.primaryText)
                                        
                                        Text(notification.time.formatted(
                                            date: .omitted,
                                            time: .shortened
                                        ))
                                        .font(.system(size: 13))
                                        .foregroundStyle(Theme.secondaryText)
                                    }
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding(.vertical, 16)
                                    .padding(.leading, 16)
                                    .background(
                                        Theme.chipGray,
                                        in: RoundedRectangle(cornerRadius: 14)
                                    )
                                    .contentShape(Rectangle())
                                }
                                .buttonStyle(.plain)
                                
                                Button(role: .destructive) {
                                    showDeleteAlert.toggle()
                                } label: {
                                    Image(systemName: "trash")
                                        .font(.system(size: 15))
                                        .foregroundStyle(.red)
                                        .frame(width: 52, height: 52)
                                        .background(
                                            Theme.chipGray,
                                            in: RoundedRectangle(cornerRadius: 14)
                                        )
                                }
                                .buttonStyle(.plain)
                                .alert("通知を削除", isPresented: $showDeleteAlert) {
                                    Button("キャンセル", role: .cancel) {}
                                    Button("削除", role: .destructive) {
                                        draft.notifications.removeAll {
                                            $0.id == notification.id
                                        }
                                    }
                                } message: {
                                    Text("\(notification.title)の通知を削除しますか？")
                                }
                            }
                        }
                    }
                }
                
                // MARK: 通知追加ボタン
                
                Button {
                    notificationTitle = ""
                    notificationTime = Calendar.current.date(
                        from: DateComponents(hour: 8, minute: 0)
                    ) ?? Date()
                    
                    showNotificationSheet = true
                    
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
            }
        }
        .sheet(isPresented: $showNotificationSheet) {
            
            NavigationStack {
                
                VStack(alignment: .leading, spacing: 24) {
                    
                    // MARK: 通知名
                    
                    VStack(alignment: .leading, spacing: 10) {
                        
                        Text("通知名")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundStyle(Theme.primaryText)
                        
                        TextField("例：朝の服薬", text: $notificationTitle)
                            .font(.system(size: 16))
                            .foregroundStyle(Theme.primaryText)
                            .padding(16)
                            .background(
                                Theme.chipGray,
                                in: RoundedRectangle(cornerRadius: 14)
                            )
                    }
                    
                    // MARK: 通知時刻
                    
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
                        Button((editingNotificationID != nil) ? "追加" : "更新") {
                            addNotification()
                        }
                        .foregroundStyle(Theme.accent)
                        .disabled(
                            notificationTitle.trimmingCharacters(
                                in: .whitespacesAndNewlines
                            ).isEmpty
                        )
                    }
                }
            }
            .presentationDetents([.medium, .large])
            .presentationDragIndicator(.visible)
        }
    }
    
    // MARK: 通知追加
    
    private func addNotification() {
        
        let title = notificationTitle.trimmingCharacters(
            in: .whitespacesAndNewlines
        )
        
        guard !title.isEmpty else { return }
        
        let notification = MedicationNotification(
            title: title,
            time: notificationTime
        )
        
        draft.notifications.append(notification)
        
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
