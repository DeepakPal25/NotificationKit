import SwiftUI
import NotificationKit

struct ContentView: View {
    @Environment(NotificationHandler.self) private var handler
    @State private var permissionStatus: NotificationPermission = .notDetermined
    @State private var message: String?
    @State private var selectedDelay: Double = 5

    var body: some View {
        NavigationStack {
            List {
                // MARK: - Permission
                Section("Permission") {
                    HStack {
                        Text("Status")
                        Spacer()
                        Text(permissionStatus.label)
                            .foregroundStyle(permissionStatus.color)
                    }

                    Button("Request Permission") {
                        Task { await requestPermission() }
                    }
                }

                // MARK: - Quick Notifications
                Section {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Delay: \(Int(selectedDelay))s")
                        Slider(value: $selectedDelay, in: 1...30, step: 1)
                    }
                    .padding(.vertical, 4)

                    Button("Simple Notification") {
                        Task { await scheduleSimple() }
                    }

                    Button("Rich Notification (subtitle, badge, sound)") {
                        Task { await scheduleRich() }
                    }

                    Button("Notification with Deep Link") {
                        Task { await scheduleDeepLink() }
                    }
                } header: {
                    Text("Quick Notifications")
                } footer: {
                    Text("Minimize the app after scheduling to see the notification.")
                }

                // MARK: - Interactive Actions
                Section {
                    Button("Register Message Category") {
                        registerMessageCategory()
                    }

                    Button("Send Interactive Notification") {
                        Task { await scheduleInteractive() }
                    }
                } header: {
                    Text("Interactive Actions")
                } footer: {
                    Text("Register the category first, then send the notification. Long-press the notification to see actions.")
                }

                // MARK: - Repeating
                Section {
                    Button("Repeat Every 60 Seconds") {
                        Task { await scheduleRepeating() }
                    }

                    Button("Daily at 9:00 AM") {
                        Task { await scheduleDailyReminder() }
                    }
                } header: {
                    Text("Repeating Notifications")
                }

                // MARK: - Management
                Section("Manage") {
                    Button("Cancel All Notifications", role: .destructive) {
                        NotificationKit.shared.cancelAll()
                        message = "All notifications cancelled"
                    }

                    Button("Enable Foreground Display") {
                        NotificationKit.shared.setForegroundPresentation([.banner, .sound])
                        message = "Foreground presentation enabled"
                    }
                }

                // MARK: - Response Log
                Section("Response Log") {
                    if let response = handler.lastResponse {
                        Text(response)
                            .font(.callout.monospaced())
                    } else {
                        Text("No responses yet. Tap a notification to see data here.")
                            .foregroundStyle(.secondary)
                    }

                    if let url = handler.deepLinkURL {
                        HStack {
                            Text("Deep Link:")
                            Text(url.absoluteString)
                                .font(.callout.monospaced())
                                .foregroundStyle(.blue)
                        }
                    }
                }

                // MARK: - Feedback
                if let message {
                    Section {
                        Text(message)
                            .foregroundStyle(.green)
                    }
                }
            }
            .navigationTitle("NotificationKit Demo")
        }
    }

    // MARK: - Actions

    private func requestPermission() async {
        do {
            let granted = try await NotificationKit.shared.requestPermission()
            permissionStatus = await NotificationKit.shared.currentPermission()
            message = granted ? "Permission granted" : "Permission denied"
        } catch {
            message = "Error: \(error.localizedDescription)"
        }
    }

    private func scheduleSimple() async {
        let content = NotificationContent(title: "Hello!", body: "This is a simple notification.")
            .withSound(.default)

        do {
            try await NotificationKit.shared.schedule(
                id: "simple-\(UUID().uuidString)",
                content: content,
                trigger: .timeInterval(selectedDelay)
            )
            message = "Scheduled in \(Int(selectedDelay))s"
        } catch {
            message = "Error: \(error.localizedDescription)"
        }
    }

    private func scheduleRich() async {
        let content = NotificationContent(title: "Rich Notification", body: "This notification has all the extras.")
            .withSubtitle("NotificationKit Demo")
            .withSound(.default)
            .withBadge(1)
            .withThreadIdentifier("demo")

        do {
            try await NotificationKit.shared.schedule(
                id: "rich-\(UUID().uuidString)",
                content: content,
                trigger: .timeInterval(selectedDelay)
            )
            message = "Rich notification scheduled in \(Int(selectedDelay))s"
        } catch {
            message = "Error: \(error.localizedDescription)"
        }
    }

    private func scheduleDeepLink() async {
        let content = NotificationContent(title: "Tap to Navigate", body: "This notification carries a deep link.")
            .withSound(.default)
            .withDeepLink(URL(string: "notificationkit-demo://profile/42")!)

        do {
            try await NotificationKit.shared.schedule(
                id: "deeplink-\(UUID().uuidString)",
                content: content,
                trigger: .timeInterval(selectedDelay)
            )
            message = "Deep link notification scheduled in \(Int(selectedDelay))s"
        } catch {
            message = "Error: \(error.localizedDescription)"
        }
    }

    private func registerMessageCategory() {
        let reply = NotificationAction(
            identifier: "REPLY",
            title: "Reply",
            options: [.foreground]
        )
        let archive = NotificationAction(
            identifier: "ARCHIVE",
            title: "Archive",
            options: []
        )
        let quickReply = NotificationAction.textInput(
            identifier: "QUICK_REPLY",
            title: "Quick Reply",
            buttonTitle: "Send",
            placeholder: "Type a message..."
        )

        let category = NotificationCategory(
            identifier: "MESSAGE",
            actions: [reply, archive, quickReply]
        )

        NotificationKit.shared.registerCategories([category])
        message = "Message category registered"
    }

    private func scheduleInteractive() async {
        let content = NotificationContent(title: "New Message", body: "Hey! Are you coming to the event tonight?")
            .withSound(.default)
            .withCategory("MESSAGE")
            .withUserInfo(key: "sender", value: "Alice")

        do {
            try await NotificationKit.shared.schedule(
                id: "interactive-\(UUID().uuidString)",
                content: content,
                trigger: .timeInterval(selectedDelay)
            )
            message = "Interactive notification scheduled in \(Int(selectedDelay))s"
        } catch {
            message = "Error: \(error.localizedDescription)"
        }
    }

    private func scheduleRepeating() async {
        let content = NotificationContent(title: "Repeating", body: "This fires every 60 seconds.")
            .withSound(.default)

        do {
            try await NotificationKit.shared.schedule(
                id: "repeating-60s",
                content: content,
                trigger: .timeInterval(60, repeats: true)
            )
            message = "Repeating notification scheduled (every 60s)"
        } catch {
            message = "Error: \(error.localizedDescription)"
        }
    }

    private func scheduleDailyReminder() async {
        let content = NotificationContent(title: "Good Morning!", body: "Time to start the day.")
            .withSound(.default)

        do {
            try await NotificationKit.shared.schedule(
                id: "daily-9am",
                content: content,
                repeatRule: .daily(hour: 9, minute: 0)
            )
            message = "Daily reminder set for 9:00 AM"
        } catch {
            message = "Error: \(error.localizedDescription)"
        }
    }
}

// MARK: - Helpers

extension NotificationPermission {
    var label: String {
        switch self {
        case .authorized: "Authorized"
        case .denied: "Denied"
        case .notDetermined: "Not Determined"
        case .provisional: "Provisional"
        #if os(iOS)
        case .ephemeral: "Ephemeral"
        #endif
        }
    }

    var color: Color {
        switch self {
        case .authorized: .green
        case .denied: .red
        case .notDetermined: .secondary
        case .provisional: .orange
        #if os(iOS)
        case .ephemeral: .orange
        #endif
        }
    }
}

#Preview {
    ContentView()
        .environment(NotificationHandler())
}
