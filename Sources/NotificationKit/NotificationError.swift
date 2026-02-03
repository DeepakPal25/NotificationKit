import Foundation

public enum NotificationError: LocalizedError, Sendable {
    case permissionDenied
    case invalidTrigger(String)
    case schedulingFailed(String)
    case categoryRegistrationFailed(String)

    public var errorDescription: String? {
        switch self {
        case .permissionDenied:
            "Notification permission was denied by the user."
        case .invalidTrigger(let reason):
            "Invalid notification trigger: \(reason)"
        case .schedulingFailed(let reason):
            "Failed to schedule notification: \(reason)"
        case .categoryRegistrationFailed(let reason):
            "Failed to register notification category: \(reason)"
        }
    }
}
