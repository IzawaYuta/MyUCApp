
import Foundation
import SwiftData
import UserNotifications

// MARK: - 服用通知の予約

/// お薬の服用通知を、端末のローカル通知として予約します。
///
/// - 使用中のお薬の通知だけを、毎日、決めた時刻に出します。
/// - お薬や通知を変更したときは、`reschedule(in:)` で、予約を最新の状態に作り直します。
/// - 通知の許可は、予約する通知が初めてできたときに、お願いします。
enum MedicationNotificationScheduler {

    /// お薬の通知だけを見分けて取り消すための、識別子の接頭辞
    private static let identifierPrefix = "medication-reminder-"

    /// iOS が予約できる通知の上限
    private static let maxPendingCount = 64

    // MARK: 予約の作り直し

    /// 予約済みのお薬の通知をすべて取り消し、いまの使用中のお薬の通知を、予約し直す。
    @MainActor
    static func reschedule(in context: ModelContext) async {

        let center = UNUserNotificationCenter.current()

        // 予約する通知(使用中のお薬の、通知のタイトルと時間)
        let descriptor = FetchDescriptor<Medication>(
            predicate: #Predicate { $0.isActive }
        )
        let medications = (try? context.fetch(descriptor)) ?? []

        let requests = medications
            .flatMap { medication in
                (medication.reminders ?? []).map { reminder in
                    makeRequest(for: reminder, medicationName: medication.name)
                }
            }
            .prefix(maxPendingCount)

        // 古い予約を、先に取り消す
        let pending = await center.pendingNotificationRequests()
        let oldIdentifiers = pending
            .map(\.identifier)
            .filter { $0.hasPrefix(identifierPrefix) }
        center.removePendingNotificationRequests(withIdentifiers: oldIdentifiers)

        // 予約する通知がなければ、許可はお願いしない
        guard !requests.isEmpty else { return }
        guard await isAuthorized(center) else { return }

        for request in requests {
            try? await center.add(request)
        }
    }

    // MARK: 通知の中身

    /// 題名は通知のタイトル、本文はお薬の名前。毎日、時と分が合ったときに出す。
    private static func makeRequest(
        for reminder: MedicationReminder,
        medicationName: String
    ) -> UNNotificationRequest {

        let content = UNMutableNotificationContent()
        content.title = reminder.title
        content.body = medicationName
        content.sound = .default

        let trigger = UNCalendarNotificationTrigger(
            dateMatching: DateComponents(hour: reminder.hour, minute: reminder.minute),
            repeats: true
        )

        return UNNotificationRequest(
            identifier: identifierPrefix + reminder.id.uuidString,
            content: content,
            trigger: trigger
        )
    }

    // MARK: 許可

    /// 通知が許可されているか。まだ決まっていなければ、許可をお願いする。
    private static func isAuthorized(_ center: UNUserNotificationCenter) async -> Bool {

        let settings = await center.notificationSettings()

        switch settings.authorizationStatus {

        case .authorized, .provisional, .ephemeral:
            return true

        case .notDetermined:
            return (try? await center.requestAuthorization(options: [.alert, .sound])) ?? false

        case .denied:
            return false

        @unknown default:
            return false
        }
    }
}
