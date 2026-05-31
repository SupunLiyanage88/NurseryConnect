//
//  NurseryConnectWatch_Watch_AppUITests.swift
//  NurseryConnectWatch Watch AppUITests
//
//  Created by Supun Hemarathne on 5/30/26.
//

import XCTest

final class NurseryConnectWatch_Watch_AppUITests: XCTestCase {

    override func setUpWithError() throws {
        // Put setup code here. This method is called before the invocation of each test method in the class.

        // In UI tests it is usually best to stop immediately when a failure occurs.
        continueAfterFailure = false

        // In UI tests it’s important to set the initial state - such as interface orientation - required for your tests before they run. The setUp method is a good place to do this.
    }

    override func tearDownWithError() throws {
        // Put teardown code here. This method is called after the invocation of each test method in the class.
    }

    @MainActor
    func testShowsChildrenList() throws {
        let app = XCUIApplication()
        app.launchArguments = ["ui-testing"]
        app.launch()

        XCTAssertTrue(app.staticTexts["Ava"].waitForExistence(timeout: 2))
        XCTAssertTrue(app.staticTexts["Liam"].exists)
    }

    @MainActor
    func testNavigatesToChildDetail() throws {
        let app = XCUIApplication()
        app.launchArguments = ["ui-testing"]
        app.launch()

        let avaCell = app.staticTexts["Ava"]
        XCTAssertTrue(avaCell.waitForExistence(timeout: 2))
        avaCell.tap()

        XCTAssertTrue(app.staticTexts["Ava"].waitForExistence(timeout: 2))
        XCTAssertTrue(app.staticTexts.matching(NSPredicate(format: "label CONTAINS 'Updated'")).firstMatch.exists)
    }

    @MainActor
    func testLaunchPerformance() throws {
        // This measures how long it takes to launch your application.
        measure(metrics: [XCTApplicationLaunchMetric()]) {
            XCUIApplication().launch()
        }
    }
}
