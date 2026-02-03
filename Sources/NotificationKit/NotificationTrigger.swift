import UserNotifications
#if os(iOS)
import CoreLocation
#endif

public enum NotificationTrigger: Sendable {
    case timeInterval(TimeInterval, repeats: Bool = false)
    case calendar(DateComponents, repeats: Bool = false)
    #if os(iOS)
    case location(CLCircularRegion, repeats: Bool = false)
    #endif

    func asUNNotificationTrigger() throws -> UNNotificationTrigger {
        switch self {
        case .timeInterval(let interval, let repeats):
            guard interval > 0 else {
                throw NotificationError.invalidTrigger(
                    "Time interval must be greater than 0."
                )
            }
            if repeats {
                guard interval >= 60 else {
                    throw NotificationError.invalidTrigger(
                        "Repeating time interval must be at least 60 seconds."
                    )
                }
            }
            return UNTimeIntervalNotificationTrigger(
                timeInterval: interval,
                repeats: repeats
            )

        case .calendar(let components, let repeats):
            return UNCalendarNotificationTrigger(
                dateMatching: components,
                repeats: repeats
            )

        #if os(iOS)
        case .location(let region, let repeats):
            return UNLocationNotificationTrigger(
                region: region,
                repeats: repeats
            )
        #endif
        }
    }
}
