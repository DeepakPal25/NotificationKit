import Foundation

public enum NotificationRepeatRule: Sendable {
    case daily(hour: Int, minute: Int)
    case weekly(weekday: Int, hour: Int, minute: Int)
    case interval(TimeInterval)
    case custom(DateComponents)

    func asTrigger() throws -> NotificationTrigger {
        switch self {
        case .daily(let hour, let minute):
            guard (0...23).contains(hour), (0...59).contains(minute) else {
                throw NotificationError.invalidTrigger(
                    "Daily repeat rule requires hour 0-23 and minute 0-59."
                )
            }
            var components = DateComponents()
            components.hour = hour
            components.minute = minute
            return .calendar(components, repeats: true)

        case .weekly(let weekday, let hour, let minute):
            guard (1...7).contains(weekday) else {
                throw NotificationError.invalidTrigger(
                    "Weekly repeat rule requires weekday 1-7 (Sunday=1)."
                )
            }
            guard (0...23).contains(hour), (0...59).contains(minute) else {
                throw NotificationError.invalidTrigger(
                    "Weekly repeat rule requires hour 0-23 and minute 0-59."
                )
            }
            var components = DateComponents()
            components.weekday = weekday
            components.hour = hour
            components.minute = minute
            return .calendar(components, repeats: true)

        case .interval(let seconds):
            guard seconds >= 60 else {
                throw NotificationError.invalidTrigger(
                    "Repeating interval must be at least 60 seconds."
                )
            }
            return .timeInterval(seconds, repeats: true)

        case .custom(let components):
            return .calendar(components, repeats: true)
        }
    }
}
