@preconcurrency import UserNotifications

final class NotificationDelegate: NSObject, UNUserNotificationCenterDelegate, @unchecked Sendable {
    private let lock = NSLock()
    private var _presentationOptions: UNNotificationPresentationOptions
    private let continuation: AsyncStream<NotificationResponse>.Continuation

    var presentationOptions: UNNotificationPresentationOptions {
        get {
            lock.lock()
            defer { lock.unlock() }
            return _presentationOptions
        }
        set {
            lock.lock()
            defer { lock.unlock() }
            _presentationOptions = newValue
        }
    }

    init(
        presentationOptions: UNNotificationPresentationOptions,
        continuation: AsyncStream<NotificationResponse>.Continuation
    ) {
        self._presentationOptions = presentationOptions
        self.continuation = continuation
        super.init()
    }

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        completionHandler(presentationOptions)
    }

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping () -> Void
    ) {
        let parsed = NotificationResponse(response: response)
        continuation.yield(parsed)
        completionHandler()
    }

    func finish() {
        continuation.finish()
    }
}
