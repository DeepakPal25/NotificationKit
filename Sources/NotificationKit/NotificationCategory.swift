import UserNotifications

public struct NotificationAction: Sendable {
    public var identifier: String
    public var title: String
    public var options: Options
    public var textInputButtonTitle: String?
    public var textInputPlaceholder: String?

    public struct Options: OptionSet, Sendable {
        public let rawValue: UInt

        public init(rawValue: UInt) {
            self.rawValue = rawValue
        }

        public static let authenticationRequired = Options(rawValue: 1 << 0)
        public static let destructive = Options(rawValue: 1 << 1)
        public static let foreground = Options(rawValue: 1 << 2)
    }

    public init(
        identifier: String,
        title: String,
        options: Options = []
    ) {
        self.identifier = identifier
        self.title = title
        self.options = options
    }

    public static func textInput(
        identifier: String,
        title: String,
        buttonTitle: String,
        placeholder: String = "",
        options: Options = []
    ) -> NotificationAction {
        var action = NotificationAction(
            identifier: identifier,
            title: title,
            options: options
        )
        action.textInputButtonTitle = buttonTitle
        action.textInputPlaceholder = placeholder
        return action
    }

    func asUNNotificationAction() -> UNNotificationAction {
        var unOptions: UNNotificationActionOptions = []
        if options.contains(.authenticationRequired) {
            unOptions.insert(.authenticationRequired)
        }
        if options.contains(.destructive) {
            unOptions.insert(.destructive)
        }
        if options.contains(.foreground) {
            unOptions.insert(.foreground)
        }

        if let buttonTitle = textInputButtonTitle {
            return UNTextInputNotificationAction(
                identifier: identifier,
                title: title,
                options: unOptions,
                textInputButtonTitle: buttonTitle,
                textInputPlaceholder: textInputPlaceholder ?? ""
            )
        }

        return UNNotificationAction(
            identifier: identifier,
            title: title,
            options: unOptions
        )
    }
}

public struct NotificationCategory: Sendable {
    public var identifier: String
    public var actions: [NotificationAction]

    public init(
        identifier: String,
        actions: [NotificationAction]
    ) {
        self.identifier = identifier
        self.actions = actions
    }

    func asUNNotificationCategory() -> UNNotificationCategory {
        UNNotificationCategory(
            identifier: identifier,
            actions: actions.map { $0.asUNNotificationAction() },
            intentIdentifiers: [],
            options: []
        )
    }
}
