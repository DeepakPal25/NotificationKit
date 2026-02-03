@preconcurrency import UserNotifications

public struct NotificationContent: Sendable {
    public static let deepLinkKey = "com.notificationkit.deepLink"

    public var title: String
    public var body: String
    public var subtitle: String
    public var sound: UNNotificationSound?
    public var badge: NSNumber?
    public var categoryIdentifier: String
    public var userInfo: [String: String]
    public var threadIdentifier: String

    public init(title: String, body: String) {
        self.title = title
        self.body = body
        self.subtitle = ""
        self.sound = nil
        self.badge = nil
        self.categoryIdentifier = ""
        self.userInfo = [:]
        self.threadIdentifier = ""
    }

    public func withTitle(_ title: String) -> NotificationContent {
        var copy = self
        copy.title = title
        return copy
    }

    public func withBody(_ body: String) -> NotificationContent {
        var copy = self
        copy.body = body
        return copy
    }

    public func withSubtitle(_ subtitle: String) -> NotificationContent {
        var copy = self
        copy.subtitle = subtitle
        return copy
    }

    public func withSound(_ sound: UNNotificationSound) -> NotificationContent {
        var copy = self
        copy.sound = sound
        return copy
    }

    public func withBadge(_ badge: Int) -> NotificationContent {
        var copy = self
        copy.badge = NSNumber(value: badge)
        return copy
    }

    public func withCategory(_ categoryIdentifier: String) -> NotificationContent {
        var copy = self
        copy.categoryIdentifier = categoryIdentifier
        return copy
    }

    public func withDeepLink(_ url: URL) -> NotificationContent {
        var copy = self
        copy.userInfo[NotificationContent.deepLinkKey] = url.absoluteString
        return copy
    }

    public func withUserInfo(key: String, value: String) -> NotificationContent {
        var copy = self
        copy.userInfo[key] = value
        return copy
    }

    public func withThreadIdentifier(_ threadIdentifier: String) -> NotificationContent {
        var copy = self
        copy.threadIdentifier = threadIdentifier
        return copy
    }

    func asUNNotificationContent() -> UNNotificationContent {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.subtitle = subtitle
        content.categoryIdentifier = categoryIdentifier
        content.threadIdentifier = threadIdentifier
        content.userInfo = userInfo
        if let sound {
            content.sound = sound
        }
        if let badge {
            content.badge = badge
        }
        return content
    }
}
