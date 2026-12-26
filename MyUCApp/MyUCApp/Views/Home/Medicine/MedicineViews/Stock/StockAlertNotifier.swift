
import Foundation
import UserNotifications

// MARK: - 在庫アラートの通知

/// 在庫が、通知する残量以下になったときに、すぐ(約1秒後に)通知を出します。
/// 通知が許可されていないときは、何もしません。
/// アプリを開いているときも表示するには、ForegroundNotificationPresenter を登録してください。
enum StockAlertNotifier {

    @MainActor
    static func notifyLowStock(for medication: Medication) async {

        let center = UNUserNotificationCenter.current()

        guard await MedicationNotificationScheduler.isAuthorized(center) else { return }

        let remaining = Medication.doseText(
            amount: medication.stockAmount ?? 0,
            unitName: medication.stockUnit?.name ?? ""
        )

        let content = UNMutableNotificationContent()
        content.title = "在庫が少なくなっています"
        content.body = "\(medication.name):残り\(remaining)"
        content.sound = .default

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)

        // お薬ごとに、同じ識別子にする(前の通知が残っていれば、置き換わる)
        let request = UNNotificationRequest(
            identifier: "stock-alert-" + medication.id.uuidString,
            content: content,
            trigger: trigger
        )

        try? await center.add(request)
    }
}
