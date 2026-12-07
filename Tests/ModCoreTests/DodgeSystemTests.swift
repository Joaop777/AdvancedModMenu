import XCTest
@testable import ModCore

final class DodgeSystemTests: XCTestCase {
    func testNoThreatPreservesManualInput() {
        let manual = Vec2(0, 1).normalized()
        let decision = DodgeSystem.evaluate(playerPosition: Vec2(0, 0), playerRadius: 15, manualInput: manual, threats: [])
        XCTAssertFalse(decision.isDodging)
        XCTAssertEqual(decision.urgency, 0, accuracy: 1e-9)
        XCTAssertTrue(decision.moveDirection.isApproximatelyEqual(to: manual, tolerance: 1e-9))
    }

    func testIncomingProjectileTriggersEvade() {
        let threat = DodgeThreat(position: Vec2(0, 80), velocity: Vec2(0, -240), radius: 10)
        let decision = DodgeSystem.evaluate(playerPosition: Vec2(0, 0), playerRadius: 15, manualInput: .zero, threats: [threat])
        XCTAssertTrue(decision.isDodging)
        XCTAssertGreaterThan(decision.urgency, 0)
        XCTAssertGreaterThan(abs(decision.moveDirection.x), 0.2)
    }
}
