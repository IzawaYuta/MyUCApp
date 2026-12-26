
import Foundation
import UserNotifications

// MARK: - アプリを開いているときの通知の表示

/// iOS は、初期の設定では、アプリを開いている間は、通知を表示しません。
/// 通知を受け取る側(delegate)で、表示する方法を指定すると、開いている間も表示できます。
///
/// アプリの入口(App の init)で、次のように登録してください。
///
///     UNUserNotificationCenter.current().delegate = ForegroundNotificationPresenter.shared
final class ForegroundNotificationPresenter: NSObject, UNUserNotificationCenterDelegate {

    static let shared = ForegroundNotificationPresenter()

    /// 通知が届いたとき、アプリが開いていても、バナーと音で知らせ、通知の一覧にも残す
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification
    ) async -> UNNotificationPresentationOptions {
        [.banner, .list, .sound]
    }
}
