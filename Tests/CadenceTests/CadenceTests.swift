import XCTest
@testable import CadenceCore

final class CadenceTests: XCTestCase {

    func testRateWindowCreation() {
        let window = RateWindow(usedPercent: 45.5)
        XCTAssertEqual(window.usedPercent, 45.5)
        // remainingPercent = 100 - Int(45.5.rounded()) = 100 - 46 = 54
        XCTAssertEqual(window.remainingPercent, 54)
    }

    func testRateWindowClamps() {
        let over = RateWindow(usedPercent: 150)
        XCTAssertEqual(over.usedPercent, 100)

        let under = RateWindow(usedPercent: -10)
        XCTAssertEqual(under.usedPercent, 0)
    }

    func testUsageSnapshotCreation() {
        let session = RateWindow(usedPercent: 30)
        let weekly = RateWindow(usedPercent: 50)

        let snapshot = UsageSnapshot(
            session5Hour: session,
            weeklyAllModels: weekly
        )

        XCTAssertEqual(snapshot.session5Hour.usedPercent, 30)
        XCTAssertEqual(snapshot.weeklyAllModels?.usedPercent, 50)
        XCTAssertTrue(snapshot.isValid)
        XCTAssertFalse(snapshot.hasError)
    }

    func testUsageSnapshotError() {
        let snapshot = UsageSnapshot.error(.cliNotInstalled)

        XCTAssertTrue(snapshot.hasError)
        XCTAssertFalse(snapshot.isValid)
        XCTAssertEqual(snapshot.error, .cliNotInstalled)
    }

    func testFetchErrorDescriptions() {
        XCTAssertNotNil(FetchError.oauthUnauthorized.errorDescription)
        XCTAssertNotNil(FetchError.webAPINoSessionKey.errorDescription)
        XCTAssertNotNil(FetchError.cliNotInstalled.errorDescription)
        XCTAssertNotNil(FetchError.cliNotInstalled.recoverySuggestion)
    }

    func testResetTimeFormatting() {
        let now = Date()

        // 2 hours from now
        let window1 = RateWindow(
            usedPercent: 50,
            resetsAt: now.addingTimeInterval(3600 * 2 + 60 * 30) // 2h 30m
        )
        let formatted1 = window1.formattedResetTime(from: now)
        XCTAssertTrue(formatted1?.contains("2h") ?? false)

        // 3 days from now
        let window2 = RateWindow(
            usedPercent: 50,
            resetsAt: now.addingTimeInterval(3600 * 24 * 3)
        )
        let formatted2 = window2.formattedResetTime(from: now)
        XCTAssertTrue(formatted2?.contains("3d") ?? false)
    }
}
