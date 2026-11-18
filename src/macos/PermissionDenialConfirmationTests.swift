import XCTest

final class PermissionDenialConfirmationTests: XCTestCase {
    func testAGrantIsAnAnswer() {
        var confirmation = PermissionDenialConfirmation()
        XCTAssertEqual(confirmation.read(denied: false, at: 100), .granted)
    }

    func testADenialIsRecheckedUntilTheWindowEnds() {
        var confirmation = PermissionDenialConfirmation()
        XCTAssertEqual(confirmation.read(denied: true, at: 100), .unconfirmed(recheckIn: 2))
        XCTAssertEqual(confirmation.read(denied: true, at: 102), .unconfirmed(recheckIn: 2))
        XCTAssertEqual(confirmation.read(denied: true, at: 105), .unconfirmed(recheckIn: 1))
        XCTAssertEqual(confirmation.read(denied: true, at: 106), .confirmed)
    }

    func testExtraReadsDoNotShortenTheWindow() {
        var confirmation = PermissionDenialConfirmation()
        for offset in stride(from: 0.0, to: 5.9, by: 0.1) {
            XCTAssertNotEqual(confirmation.read(denied: true, at: 100 + offset), .confirmed)
        }
    }

    func testAGrantInBetweenStartsANewWindow() {
        var confirmation = PermissionDenialConfirmation()
        _ = confirmation.read(denied: true, at: 100)
        XCTAssertEqual(confirmation.read(denied: false, at: 103), .granted)
        XCTAssertEqual(confirmation.read(denied: true, at: 110), .unconfirmed(recheckIn: 2))
    }

    func testAConfirmedDenialStaysConfirmed() {
        var confirmation = PermissionDenialConfirmation()
        _ = confirmation.read(denied: true, at: 100)
        XCTAssertEqual(confirmation.read(denied: true, at: 106), .confirmed)
        XCTAssertEqual(confirmation.read(denied: true, at: 200), .confirmed)
    }
}
