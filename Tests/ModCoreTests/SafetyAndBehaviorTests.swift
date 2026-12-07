import XCTest
@testable import ModCore

final class SafetyAndBehaviorTests: XCTestCase {
    func testAimAssistConfigSanitizesNonFiniteAndClampsBounds() {
        let cfg = AimAssistConfig(
            strength: .nan,
            fovRadians: .infinity,
            humanJitterRadians: -1.0,
            maxTurnRadians: 99.0
        )
        XCTAssertEqual(cfg.strength, 0.0)
        XCTAssertTrue(cfg.fovRadians.isFinite && cfg.fovRadians >= 0.0)
        XCTAssertEqual(cfg.humanJitterRadians, 0.0)
        XCTAssertEqual(cfg.maxTurnRadians, 1.0)
    }

    func testDodgeSystemHandlesInvalidInputsSafely() {
        let threat = DodgeThreat(position: Vec2(40, 0), velocity: Vec2(-200, 0), radius: 10)
        let decision = DodgeSystem.evaluate(
            playerPosition: Vec2(.nan, 0),
            playerRadius: -5,
            manualInput: Vec2(1, 0),
            threats: [threat],
            config: DodgeConfig(dangerRadius: 100, lookaheadTime: 0.5, dodgeStrength: 0.8)
        )
        XCTAssertFalse(decision.isDodging)
        XCTAssertTrue(decision.moveDirection.isFinite)
    }

    func testCombatModEngineProducesFiniteOutputsWithInvalidInputs() {
        var engine = CombatModEngine(settings: ModPresets.settings(for: .subtleHumanized), seed: 123)
        let input = CombatTickInput(
            playerPosition: Vec2(.infinity, 10),
            playerRadius: -10,
            manualMoveInput: Vec2(.nan, 1),
            manualAimDirection: Vec2(1, 0),
            projectile: ProjectileSpec(origin: Vec2(0, 0), speed: 400, maxRange: 500),
            targets: [AimTarget(position: Vec2(100, 5), velocity: .zero, radius: 12)],
            threats: [DodgeThreat(position: Vec2(50, 0), velocity: Vec2(-220, 0), radius: 12)]
        )
        let output = engine.step(input: input)
        XCTAssertTrue(output.moveDirection.isFinite)
        XCTAssertTrue(output.dodgeDecision.moveDirection.isFinite)
        if let aim = output.aimSolution {
            XCTAssertTrue(aim.direction.isFinite)
            XCTAssertTrue(aim.aimPoint.isFinite)
        }
    }

    func testSubtleHumanizedPresetHasModerateAimStrengthAndActiveDodge() {
        let subtle = ModPresets.settings(for: .subtleHumanized)
        let testing = ModPresets.settings(for: .testing)

        XCTAssertTrue(subtle.aimAssistEnabled)
        XCTAssertTrue(subtle.autoDodgeEnabled)
        XCTAssertGreaterThan(subtle.aimConfig.strength, 0.4)
        XCTAssertLessThan(subtle.aimConfig.strength, testing.aimConfig.strength)
        XCTAssertLessThan(subtle.aimConfig.maxTurnRadians, testing.aimConfig.maxTurnRadians)
    }
}
