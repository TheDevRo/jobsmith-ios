import XCTest

/// App Store screenshot pass: drives the four listing screens (inbox, job
/// detail, pipeline, activity) over fictional postings seeded by
/// -StoreScreenshotData, with mock AI — no network, so it runs deterministically
/// on any simulator. Run it on the current 6.9" device (iPhone Pro Max class)
/// and export the attachments from the xcresult bundle; names match
/// beta-release/ios/screenshots/. There is no Settings shot: the profile stays
/// empty, and we don't invent one.
final class StoreScreenshotsTests: XCTestCase {
    func testCaptureListingScreenshots() {
        let app = XCUIApplication()
        app.launchArguments = ["-SkipOnboarding", "-SeedDemoData", "-StoreScreenshotData", "-UseMockAI"]
        app.launch()

        XCTAssertTrue(app.staticTexts["5 TO SCOUT"].waitForExistence(timeout: 10))
        snap(app, "01-inbox")

        // The seed already shortlists and scores a few postings.
        app.tabBars.buttons["Pipeline"].tap()
        let row = app.buttons.matching(
            NSPredicate(format: "label CONTAINS[c] %@", "Senior Product Designer")).firstMatch
        XCTAssertTrue(row.waitForExistence(timeout: 5))
        snap(app, "03-pipeline")

        row.tap()
        let reasoning = app.staticTexts.containing(
            NSPredicate(format: "label CONTAINS %@", "Remote, with a posted salary range"))
        XCTAssertTrue(reasoning.firstMatch.waitForExistence(timeout: 10))
        snap(app, "02-job-detail")

        app.tabBars.buttons["Activity"].tap()
        XCTAssertTrue(app.tabBars.buttons["Activity"].isSelected)
        snap(app, "04-activity")
    }

    private func snap(_ app: XCUIApplication, _ name: String) {
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
