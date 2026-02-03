@preconcurrency import UserNotifications

public final class NotificationKit: Sendable {
    public static let shared = NotificationKit()

    private let center: UNUserNotificationCenter
    private let delegate: NotificationDelegate

    public let responses: AsyncStream<NotificationResponse>

    public init(center: UNUserNotificationCenter = .current()) {
        self.center = center
        let (stream, continuation) = AsyncStream<NotificationResponse>.makeStream()
        self.responses = stream
        self.delegate = NotificationDelegate(
            presentationOptions: [.banner, .sound],
            continuation: continuation
        )
        center.delegate = delegate
    }

    deinit {
        delegate.finish()
    }

    // MARK: - Permissions

    @discardableResult
    public func requestPermission(
        options: NotificationPermissionOptions = .default
    ) async throws -> Bool {
        let granted = try await center.requestAuthorization(
            options: options.asUNAuthorizationOptions
        )
        if !granted {
            throw NotificationError.permissionDenied
        }
        return granted
    }

    public func currentPermission() async -> NotificationPermission {
        let settings = await center.notificationSettings()
        return NotificationPermission(status: settings.authorizationStatus)
    }

    // MARK: - Scheduling

    public func schedule(
        id: String,
        content: NotificationContent,
        trigger: NotificationTrigger
    ) async throws {
        let unTrigger = try trigger.asUNNotificationTrigger()
        let request = UNNotificationRequest(
            identifier: id,
            content: content.asUNNotificationContent(),
            trigger: unTrigger
        )
        do {
            try await center.add(request)
        } catch {
            throw NotificationError.schedulingFailed(error.localizedDescription)
        }
    }

    public func schedule(
        id: String,
        content: NotificationContent,
        repeatRule: NotificationRepeatRule
    ) async throws {
        let trigger = try repeatRule.asTrigger()
        try await schedule(id: id, content: content, trigger: trigger)
    }

    // MARK: - Cancellation

    public func cancel(id: String) {
        center.removePendingNotificationRequests(withIdentifiers: [id])
        center.removeDeliveredNotifications(withIdentifiers: [id])
    }

    public func cancelAll() {
        center.removeAllPendingNotificationRequests()
        center.removeAllDeliveredNotifications()
    }

    // MARK: - Categories

    public func registerCategories(_ categories: [NotificationCategory]) {
        let unCategories = Set(categories.map { $0.asUNNotificationCategory() })
        center.setNotificationCategories(unCategories)
    }

    // MARK: - Foreground Presentation

    public func setForegroundPresentation(_ options: UNNotificationPresentationOptions) {
        delegate.presentationOptions = options
    }
}
