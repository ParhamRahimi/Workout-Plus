// SPDX-License-Identifier: PolyForm-Noncommercial-1.0.0
// Copyright (c) 2026 Parham Rahimi
// See LICENSE and NOTICE for license terms and required attribution.

import XCTest

final class WorkoutPlusUITests: XCTestCase {
    override func setUpWithError() throws { continueAfterFailure = false }
    private func application(timed: Bool = false, welcome: Bool = false) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["--synthetic-screenshot-demo", "-appLockEnabled", "NO", "-restTimerEnabled", "YES", "-hkSyncWorkouts", "NO", "-hkSyncBodyweight", "NO", "-hkWriteCalories", "NO", "-restAlertsEnabled", "NO", "-expiryAlertsEnabled", "NO"]
        if welcome { app.launchArguments.append("--synthetic-first-use") }
        else { app.launchArguments += ["-hasCompletedWelcome", "YES"] }
        if timed { app.launchArguments.append("--synthetic-timed-exercise") }
        app.launch()
        if app.alerts["Unfinished workout"].waitForExistence(timeout: 2) {
            app.alerts["Unfinished workout"].buttons["Discard"].tap()
        }
        if welcome {
            XCTAssertTrue(app.staticTexts["Welcome to Workout Plus"].waitForExistence(timeout: 15))
        } else { XCTAssertTrue(app.tabBars.buttons["Workouts"].waitForExistence(timeout: 15)) }
        return app
    }
    private func shot(_ name: String, _ app: XCUIApplication) {
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = name; attachment.lifetime = .keepAlways; add(attachment)
    }
    private func start(_ app: XCUIApplication, timed: Bool = false) {
        app.staticTexts["Workout A — Pull-up, Chest & Side Delts"].firstMatch.tap()
        XCTAssertTrue(app.buttons["Start Workout"].waitForExistence(timeout: 5))
        app.buttons["Start Workout"].tap()
        XCTAssertTrue(app.buttons["Finish"].waitForExistence(timeout: 5))
    }
    private func log(_ app: XCUIApplication, name: String = "Pull-up") {
        app.staticTexts[name].firstMatch.tap()
        XCTAssertTrue(app.buttons["Log Sets"].waitForExistence(timeout: 5))
        app.buttons["Log Sets"].tap()
        XCTAssertTrue(app.pickerWheels.firstMatch.waitForExistence(timeout: 10))
    }
    func testImmediateLaunchAndWorkoutReturn() {
        let app = application()
        XCTAssertFalse(app.staticTexts["Welcome to Workout Plus"].exists)
        start(app)
        XCUIDevice.shared.press(.home)
        app.activate()
        XCTAssertTrue(app.buttons["Finish"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.staticTexts["Workout Plus — Private"].exists)
        shot("restored-workout-return", app)
    }
    func testWeightAndRepWheelsAndRestTimer() {
        let app = application(); start(app); log(app)
        XCTAssertEqual(app.pickerWheels.count, 2)
        app.pickerWheels.element(boundBy: 0).adjust(toPickerWheelValue: "15")
        app.pickerWheels.element(boundBy: 1).adjust(toPickerWheelValue: "8")
        shot("restored-weight-and-rep-wheels", app)
        app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "Finish set")).firstMatch.tap()
        XCTAssertTrue(app.buttons["Skip"].waitForExistence(timeout: 5))
        shot("restored-set-rest-timer", app)
    }
    func testTimedSetWheel() {
        let app = application(timed: true); start(app); log(app, name: "Demo timed hold")
        XCTAssertEqual(app.pickerWheels.count, 1)
        app.pickerWheels.firstMatch.adjust(toPickerWheelValue: "45 sec")
        shot("restored-timed-set-wheel", app)
    }
    func testBodyMeasurementWheels() {
        let app = application(); app.tabBars.buttons["Body"].tap(); app.buttons["Add entry"].tap()
        XCTAssertTrue(app.pickerWheels.firstMatch.waitForExistence(timeout: 5))
        shot("restored-bodyweight-wheel", app)
        app.swipeUp()
        XCTAssertTrue(app.pickerWheels.firstMatch.exists)
        shot("restored-waist-wheel", app)
    }
    func testDirectPlanImportAndOriginalSettings() {
        let app = application(); app.buttons["Plans"].tap(); app.buttons["Import"].tap()
        XCTAssertTrue(app.navigationBars["Import Plan"].waitForExistence(timeout: 5))
        shot("restored-direct-plan-import", app)
        app.buttons["Cancel"].tap(); app.buttons["Done"].tap(); app.buttons["Settings"].tap()
        XCTAssertTrue(app.switches["Start rest automatically"].waitForExistence(timeout: 5))
        let details = app.switches["Show workout details in widgets and Live Activities"]
        for _ in 0..<15 { if details.isHittable { break }; app.swipeUp() }
        XCTAssertTrue(details.exists)
        XCTAssertTrue(app.switches["Require device authentication"].exists)
        shot("restored-workout-settings", app)
    }
    func testWelcomeAndPlanCreationAlongsideImport() {
        let app = application(welcome: true)
        let startTracking = app.buttons["Start tracking"]
        for _ in 0..<5 { if startTracking.isHittable { break }; app.swipeUp() }
        startTracking.tap()
        let plans = app.buttons["Plans"]
        expectation(for: NSPredicate(format: "isHittable == true"), evaluatedWith: plans)
        waitForExpectations(timeout: 10)
        plans.tap()
        XCTAssertTrue(app.buttons["Import"].waitForExistence(timeout: 5))
        app.buttons["Create plan"].tap()
        XCTAssertTrue(app.textFields["Name"].waitForExistence(timeout: 5))
        app.buttons["Cancel"].tap()
        XCTAssertTrue(app.buttons["Import"].waitForExistence(timeout: 5))
    }

}
