import Foundation
import UserNotifications

public struct NotificationResponse: Sendable {
    public enum Action: Sendable, Equatable {
        case `default`
        case dismiss
        case custom(String)
    }

    public let notificationIdentifier: String
    public let action: Action
    public let deepLinkURL: URL?
    public let userText: String?
    public let userInfo: [String: String]

    init(response: UNNotificationResponse) {
        self.notificationIdentifier = response.notification.request.identifier

        switch response.actionIdentifier {
        case UNNotificationDefaultActionIdentifier:
            self.action = .default
        case UNNotificationDismissActionIdentifier:
            self.action = .dismiss
        default:
            self.action = .custom(response.actionIdentifier)
        }

        let rawUserInfo = response.notification.request.content.userInfo
        var stringInfo: [String: String] = [:]
        for (key, value) in rawUserInfo {
            if let k = key as? String, let v = value as? String {
                stringInfo[k] = v
            }
        }
        self.userInfo = stringInfo

        if let urlString = stringInfo[NotificationContent.deepLinkKey],
           let url = URL(string: urlString) {
            self.deepLinkURL = url
        } else {
            self.deepLinkURL = nil
        }

        if let textResponse = response as? UNTextInputNotificationResponse {
            self.userText = textResponse.userText
        } else {
            self.userText = nil
        }
    }

    /// Testing initializer
    public init(
        notificationIdentifier: String,
        action: Action,
        deepLinkURL: URL? = nil,
        userText: String? = nil,
        userInfo: [String: String] = [:]
    ) {
        self.notificationIdentifier = notificationIdentifier
        self.action = action
        self.deepLinkURL = deepLinkURL
        self.userText = userText
        self.userInfo = userInfo
    }
}
