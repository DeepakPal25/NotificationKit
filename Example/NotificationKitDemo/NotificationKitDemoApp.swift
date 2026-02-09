import SwiftUI
import NotificationKit

@main
struct NotificationKitDemoApp: App {
    @State private var notificationHandler = NotificationHandler()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(notificationHandler)
                .task {
                    notificationHandler.startListening()
                }
        }
    }
}

/// Handles incoming notification responses and tracks the latest one for display.
@Observable
@MainActor
final class NotificationHandler {
    var lastResponse: String?
    var deepLinkURL: URL?

    func startListening() {
        Task {
            for await response in NotificationKit.shared.responses {
                switch response.action {
                case .default:
                    lastResponse = "Tapped: \(response.notificationIdentifier)"
                case .dismiss:
                    lastResponse = "Dismissed: \(response.notificationIdentifier)"
                case .custom(let actionId):
                    if let text = response.userText {
                        lastResponse = "Action '\(actionId)': \"\(text)\""
                    } else {
                        lastResponse = "Action '\(actionId)' on \(response.notificationIdentifier)"
                    }
                }

                if let url = response.deepLinkURL {
                    deepLinkURL = url
                }
            }
        }
    }
}
