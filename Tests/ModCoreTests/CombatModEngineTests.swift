import XCTest
@testable import ModCore

final class CombatModEngineTests: XCTestCase {
    func testStepCombinesDodgeAndAim() {
        var engine = CombatModEngine(settings: ModSettings(), seed: 7)
        let spec = ProjectileSpec(origin: Vec2(0, 0), speed: 300)
        let target = AimTarget(position: Vec2(160, 15), velocity: Vec2(0, 5))
        let threat = DodgeThreat(position: Vec2(0, 75), velocity: Vec2(0, -220), radius: 10)
        let input = CombatTickInput(
            playerPosition: Vec2(0, 0),
            playerRadius: 15,
            manualMoveInput: .zero,
            manualAimDirection: Vec2(1, 0),
            projectile: spec,
            targets: [target],
            threats: [threat]
        )
        let out = engine.step(input: input)
        XCTAssertTrue(out.dodgeDecision.isDodging)
        XCTAssertNotNil(out.aimSolution)
    }

    func testSettingsDisableFeatures() {
        let settings = ModSettings(aimAssistEnabled: false, autoDodgeEnabled: false)
        var engine = CombatModEngine(settings: settings, seed: 7)
        let spec = ProjectileSpec(origin: Vec2(0, 0), speed: 300)
        let target = AimTarget(position: Vec2(160, 0), velocity: .zero)
        let threat = DodgeThreat(position: Vec2(0, 75), velocity: Vec2(0, -220), radius: 10)
        let input = CombatTickInput(
            playerPosition: Vec2(0, 0),
            manualMoveInput: Vec2(1, 0),
            manualAimDirection: Vec2(1, 0),
            projectile: spec,
            targets: [target],
            threats: [threat]
        )
        let out = engine.step(input: input)
        XCTAssertFalse(out.dodgeDecision.isDodging)
        XCTAssertNil(out.aimSolution)
        XCTAssertTrue(out.moveDirection.isApproximatelyEqual(to: Vec2(1, 0), tolerance: 1e-9))
    }

    func testDeterministicAcrossEnginesWithSameSeed() {
        let spec = ProjectileSpec(origin: Vec2(0, 0), speed: 300)
        let target = AimTarget(position: Vec2(150, 20), velocity: Vec2(0, 10))
        let cfg = AimAssistConfig(strength: 0.6, fovRadians: .pi / 3, humanJitterRadians: 0.02)
        let settings = ModSettings(aimAssistEnabled: true, autoDodgeEnabled: false, aimConfig: cfg)
        var e1 = CombatModEngine(settings: settings, seed: 99)
        var e2 = CombatModEngine(settings: settings, seed: 99)
        let input = CombatTickInput(playerPosition: Vec2(0, 0), manualAimDirection: Vec2(1, 0), projectile: spec, targets: [target])
        XCTAssertEqual(e1.step(input: input), e2.step(input: input))
    }
}
