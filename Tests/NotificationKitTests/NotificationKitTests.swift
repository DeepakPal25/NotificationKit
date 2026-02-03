import XCTest
import UserNotifications
@testable import NotificationKit

final class NotificationContentTests: XCTestCase {

    func testBasicContentCreation() {
        let content = NotificationContent(title: "Hello", body: "World")
        XCTAssertEqual(content.title, "Hello")
        XCTAssertEqual(content.body, "World")
        XCTAssertEqual(content.subtitle, "")
        XCTAssertNil(content.sound)
        XCTAssertNil(content.badge)
        XCTAssertEqual(content.categoryIdentifier, "")
        XCTAssertTrue(content.userInfo.isEmpty)
    }

    func testFluentBuilder() {
        let url = URL(string: "myapp://test")!
        let content = NotificationContent(title: "Title", body: "Body")
            .withSubtitle("Sub")
            .withSound(.default)
            .withBadge(5)
            .withCategory("CATEGORY")
            .withDeepLink(url)
            .withUserInfo(key: "custom", value: "data")
            .withThreadIdentifier("thread-1")

        XCTAssertEqual(content.title, "Title")
        XCTAssertEqual(content.body, "Body")
        XCTAssertEqual(content.subtitle, "Sub")
        XCTAssertNotNil(content.sound)
        XCTAssertEqual(content.badge, NSNumber(value: 5))
        XCTAssertEqual(content.categoryIdentifier, "CATEGORY")
        XCTAssertEqual(content.threadIdentifier, "thread-1")
        XCTAssertEqual(
            content.userInfo[NotificationContent.deepLinkKey],
            "myapp://test"
        )
        XCTAssertEqual(content.userInfo["custom"], "data")
    }

    func testFluentBuilderImmutability() {
        let original = NotificationContent(title: "Original", body: "Body")
        let modified = original.withTitle("Modified")
        XCTAssertEqual(original.title, "Original")
        XCTAssertEqual(modified.title, "Modified")
    }

    func testUNNotificationContentConversion() {
        let content = NotificationContent(title: "Title", body: "Body")
            .withSubtitle("Sub")
            .withSound(.default)
            .withBadge(3)
            .withCategory("CAT")
            .withDeepLink(URL(string: "myapp://link")!)

        let unContent = content.asUNNotificationContent()
        XCTAssertEqual(unContent.title, "Title")
        XCTAssertEqual(unContent.body, "Body")
        XCTAssertEqual(unContent.subtitle, "Sub")
        XCTAssertNotNil(unContent.sound)
        XCTAssertEqual(unContent.badge, NSNumber(value: 3))
        XCTAssertEqual(unContent.categoryIdentifier, "CAT")
        XCTAssertEqual(
            unContent.userInfo[NotificationContent.deepLinkKey] as? String,
            "myapp://link"
        )
    }
}

final class NotificationTriggerTests: XCTestCase {

    func testTimeIntervalTrigger() throws {
        let trigger = NotificationTrigger.timeInterval(30)
        let unTrigger = try trigger.asUNNotificationTrigger()
        let timeTrigger = try XCTUnwrap(unTrigger as? UNTimeIntervalNotificationTrigger)
        XCTAssertEqual(timeTrigger.timeInterval, 30)
        XCTAssertFalse(timeTrigger.repeats)
    }

    func testRepeatingTimeIntervalTrigger() throws {
        let trigger = NotificationTrigger.timeInterval(120, repeats: true)
        let unTrigger = try trigger.asUNNotificationTrigger()
        let timeTrigger = try XCTUnwrap(unTrigger as? UNTimeIntervalNotificationTrigger)
        XCTAssertEqual(timeTrigger.timeInterval, 120)
        XCTAssertTrue(timeTrigger.repeats)
    }

    func testInvalidTimeInterval() {
        let trigger = NotificationTrigger.timeInterval(0)
        XCTAssertThrowsError(try trigger.asUNNotificationTrigger())
    }

    func testRepeatingIntervalTooShort() {
        let trigger = NotificationTrigger.timeInterval(30, repeats: true)
        XCTAssertThrowsError(try trigger.asUNNotificationTrigger())
    }

    func testCalendarTrigger() throws {
        var components = DateComponents()
        components.hour = 9
        components.minute = 30
        let trigger = NotificationTrigger.calendar(components, repeats: true)
        let unTrigger = try trigger.asUNNotificationTrigger()
        let calTrigger = try XCTUnwrap(unTrigger as? UNCalendarNotificationTrigger)
        XCTAssertEqual(calTrigger.dateComponents.hour, 9)
        XCTAssertEqual(calTrigger.dateComponents.minute, 30)
        XCTAssertTrue(calTrigger.repeats)
    }
}

final class NotificationRepeatRuleTests: XCTestCase {

    func testDailyRule() throws {
        let trigger = try NotificationRepeatRule.daily(hour: 8, minute: 30).asTrigger()
        guard case .calendar(let components, let repeats) = trigger else {
            XCTFail("Expected calendar trigger")
            return
        }
        XCTAssertEqual(components.hour, 8)
        XCTAssertEqual(components.minute, 30)
        XCTAssertTrue(repeats)
    }

    func testWeeklyRule() throws {
        let trigger = try NotificationRepeatRule.weekly(
            weekday: 2, hour: 10, minute: 0
        ).asTrigger()
        guard case .calendar(let components, let repeats) = trigger else {
            XCTFail("Expected calendar trigger")
            return
        }
        XCTAssertEqual(components.weekday, 2)
        XCTAssertEqual(components.hour, 10)
        XCTAssertEqual(components.minute, 0)
        XCTAssertTrue(repeats)
    }

    func testIntervalRule() throws {
        let trigger = try NotificationRepeatRule.interval(300).asTrigger()
        guard case .timeInterval(let seconds, let repeats) = trigger else {
            XCTFail("Expected time interval trigger")
            return
        }
        XCTAssertEqual(seconds, 300)
        XCTAssertTrue(repeats)
    }

    func testCustomRule() throws {
        var components = DateComponents()
        components.day = 1
        components.hour = 12
        let trigger = try NotificationRepeatRule.custom(components).asTrigger()
        guard case .calendar(let resultComponents, let repeats) = trigger else {
            XCTFail("Expected calendar trigger")
            return
        }
        XCTAssertEqual(resultComponents.day, 1)
        XCTAssertEqual(resultComponents.hour, 12)
        XCTAssertTrue(repeats)
    }

    func testInvalidDailyHour() {
        XCTAssertThrowsError(
            try NotificationRepeatRule.daily(hour: 25, minute: 0).asTrigger()
        )
    }

    func testInvalidWeekday() {
        XCTAssertThrowsError(
            try NotificationRepeatRule.weekly(weekday: 0, hour: 10, minute: 0).asTrigger()
        )
    }

    func testIntervalTooShort() {
        XCTAssertThrowsError(
            try NotificationRepeatRule.interval(30).asTrigger()
        )
    }
}

final class NotificationCategoryTests: XCTestCase {

    func testActionCreation() {
        let action = NotificationAction(
            identifier: "REPLY",
            title: "Reply",
            options: [.foreground]
        )
        XCTAssertEqual(action.identifier, "REPLY")
        XCTAssertEqual(action.title, "Reply")
        XCTAssertTrue(action.options.contains(.foreground))
        XCTAssertNil(action.textInputButtonTitle)
    }

    func testTextInputAction() {
        let action = NotificationAction.textInput(
            identifier: "TEXT",
            title: "Type",
            buttonTitle: "Send",
            placeholder: "Enter text..."
        )
        XCTAssertEqual(action.identifier, "TEXT")
        XCTAssertEqual(action.textInputButtonTitle, "Send")
        XCTAssertEqual(action.textInputPlaceholder, "Enter text...")
    }

    func testActionToUNConversion() {
        let action = NotificationAction(
            identifier: "DELETE",
            title: "Delete",
            options: [.destructive, .authenticationRequired]
        )
        let unAction = action.asUNNotificationAction()
        XCTAssertEqual(unAction.identifier, "DELETE")
        XCTAssertEqual(unAction.title, "Delete")
        XCTAssertTrue(unAction.options.contains(.destructive))
        XCTAssertTrue(unAction.options.contains(.authenticationRequired))
    }

    func testTextInputActionToUNConversion() {
        let action = NotificationAction.textInput(
            identifier: "REPLY",
            title: "Reply",
            buttonTitle: "Send",
            placeholder: "Type here"
        )
        let unAction = action.asUNNotificationAction()
        XCTAssertTrue(unAction is UNTextInputNotificationAction)
        let textAction = unAction as! UNTextInputNotificationAction
        XCTAssertEqual(textAction.textInputButtonTitle, "Send")
        XCTAssertEqual(textAction.textInputPlaceholder, "Type here")
    }

    func testCategoryCreation() {
        let category = NotificationCategory(
            identifier: "MESSAGE",
            actions: [
                NotificationAction(identifier: "REPLY", title: "Reply"),
                NotificationAction(identifier: "DELETE", title: "Delete", options: [.destructive]),
            ]
        )
        XCTAssertEqual(category.identifier, "MESSAGE")
        XCTAssertEqual(category.actions.count, 2)
    }

    func testCategoryToUNConversion() {
        let category = NotificationCategory(
            identifier: "ALERT",
            actions: [
                NotificationAction(identifier: "ACK", title: "Acknowledge"),
            ]
        )
        let unCategory = category.asUNNotificationCategory()
        XCTAssertEqual(unCategory.identifier, "ALERT")
        XCTAssertEqual(unCategory.actions.count, 1)
        XCTAssertEqual(unCategory.actions.first?.identifier, "ACK")
    }
}

final class NotificationResponseTests: XCTestCase {

    func testDefaultAction() {
        let response = NotificationResponse(
            notificationIdentifier: "test-1",
            action: .default
        )
        XCTAssertEqual(response.notificationIdentifier, "test-1")
        XCTAssertEqual(response.action, .default)
        XCTAssertNil(response.deepLinkURL)
        XCTAssertNil(response.userText)
    }

    func testCustomAction() {
        let response = NotificationResponse(
            notificationIdentifier: "test-2",
            action: .custom("REPLY")
        )
        XCTAssertEqual(response.action, .custom("REPLY"))
    }

    func testDeepLink() {
        let url = URL(string: "myapp://page/123")!
        let response = NotificationResponse(
            notificationIdentifier: "test-3",
            action: .default,
            deepLinkURL: url
        )
        XCTAssertEqual(response.deepLinkURL, url)
    }

    func testUserText() {
        let response = NotificationResponse(
            notificationIdentifier: "test-4",
            action: .custom("TEXT_INPUT"),
            userText: "Hello there"
        )
        XCTAssertEqual(response.userText, "Hello there")
    }
}

final class NotificationPermissionTests: XCTestCase {

    func testPermissionMapping() {
        XCTAssertEqual(
            NotificationPermission(status: .notDetermined),
            .notDetermined
        )
        XCTAssertEqual(
            NotificationPermission(status: .denied),
            .denied
        )
        XCTAssertEqual(
            NotificationPermission(status: .authorized),
            .authorized
        )
        XCTAssertEqual(
            NotificationPermission(status: .provisional),
            .provisional
        )
        #if os(iOS)
        XCTAssertEqual(
            NotificationPermission(status: .ephemeral),
            .ephemeral
        )
        #endif
    }

    func testPermissionOptions() {
        let options: NotificationPermissionOptions = [.alert, .sound, .badge]
        let unOptions = options.asUNAuthorizationOptions
        XCTAssertTrue(unOptions.contains(.alert))
        XCTAssertTrue(unOptions.contains(.sound))
        XCTAssertTrue(unOptions.contains(.badge))
        XCTAssertFalse(unOptions.contains(.criticalAlert))
    }

    func testDefaultOptions() {
        let defaultOptions = NotificationPermissionOptions.default
        XCTAssertTrue(defaultOptions.contains(.alert))
        XCTAssertTrue(defaultOptions.contains(.sound))
        XCTAssertTrue(defaultOptions.contains(.badge))
    }
}

final class NotificationErrorTests: XCTestCase {

    func testErrorDescriptions() {
        let permDenied = NotificationError.permissionDenied
        XCTAssertNotNil(permDenied.errorDescription)
        XCTAssertTrue(permDenied.errorDescription!.contains("denied"))

        let invalidTrigger = NotificationError.invalidTrigger("bad value")
        XCTAssertTrue(invalidTrigger.errorDescription!.contains("bad value"))

        let schedulingFailed = NotificationError.schedulingFailed("timeout")
        XCTAssertTrue(schedulingFailed.errorDescription!.contains("timeout"))

        let catFailed = NotificationError.categoryRegistrationFailed("unknown")
        XCTAssertTrue(catFailed.errorDescription!.contains("unknown"))
    }
}
