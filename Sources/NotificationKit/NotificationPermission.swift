import UserNotifications

public enum NotificationPermission: Sendable {
    case notDetermined
    case denied
    case authorized
    case provisional
    #if os(iOS)
    case ephemeral
    #endif

    init(status: UNAuthorizationStatus) {
        switch status {
        case .notDetermined:
            self = .notDetermined
        case .denied:
            self = .denied
        case .authorized:
            self = .authorized
        case .provisional:
            self = .provisional
        #if os(iOS)
        case .ephemeral:
            self = .ephemeral
        #endif
        @unknown default:
            self = .denied
        }
    }
}

public struct NotificationPermissionOptions: OptionSet, Sendable {
    public let rawValue: UInt

    public init(rawValue: UInt) {
        self.rawValue = rawValue
    }

    public static let alert = NotificationPermissionOptions(rawValue: 1 << 0)
    public static let sound = NotificationPermissionOptions(rawValue: 1 << 1)
    public static let badge = NotificationPermissionOptions(rawValue: 1 << 2)
    public static let criticalAlert = NotificationPermissionOptions(rawValue: 1 << 3)
    public static let provisional = NotificationPermissionOptions(rawValue: 1 << 4)

    public static let `default`: NotificationPermissionOptions = [.alert, .sound, .badge]

    var asUNAuthorizationOptions: UNAuthorizationOptions {
        var options: UNAuthorizationOptions = []
        if contains(.alert) { options.insert(.alert) }
        if contains(.sound) { options.insert(.sound) }
        if contains(.badge) { options.insert(.badge) }
        if contains(.criticalAlert) { options.insert(.criticalAlert) }
        if contains(.provisional) { options.insert(.provisional) }
        return options
    }
}
