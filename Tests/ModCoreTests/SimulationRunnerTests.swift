import XCTest
@testable import ModCore

final class SimulationRunnerTests: XCTestCase {
    func testRunnerExecutesStepsAndRespectsMenuSettings() {
        let engine = CombatModEngine(seed: 42)
        var runner = SimulationRunner(engine: engine)
        var menu = ModMenuState()
        ModPresets.apply(preset: .testing, to: &menu)

        let summary = runner.run(
            steps: 5,
            deltaTime: 0.016,
            menuState: menu,
            initialPlayerPosition: Vec2(0, 0),
            playerSpeed: 100,
            manualMoveInput: Vec2(1, 0),
            manualAimDirection: Vec2(1, 0)
        )

        XCTAssertEqual(summary.stepsExecuted, 5)
        XCTAssertNotEqual(summary.finalPlayerPosition, Vec2(0, 0))
        XCTAssertEqual(summary.dodgeStepsCount, 0)
        XCTAssertEqual(summary.aimStepsCount, 0)
    }

    func testRunnerDisablesFeaturesWhenToggledOff() {
        let engine = CombatModEngine(seed: 42)
        var runner = SimulationRunner(engine: engine)
        var menu = ModMenuState()
        menu.toggleAutoDodge()
        menu.toggleAimAssist()

        let summary = runner.run(
            steps: 3,
            deltaTime: 0.016,
            menuState: menu,
            initialPlayerPosition: Vec2(10, 20),
            playerSpeed: 0,
            manualMoveInput: .zero
        )

        XCTAssertEqual(summary.stepsExecuted, 3)
        XCTAssertEqual(summary.finalPlayerPosition, Vec2(10, 20))
        XCTAssertEqual(summary.dodgeStepsCount, 0)
        XCTAssertEqual(summary.aimStepsCount, 0)
    }

    func testRunnerTriggersDodgeAndAimWhenThreatAndTargetAreInRange() {
        let engine = CombatModEngine(seed: 7)
        var runner = SimulationRunner(engine: engine)
        var menu = ModMenuState()
        ModPresets.apply(preset: .testing, to: &menu)

        let threat = DodgeThreat(
            position: Vec2(35, 0),
            velocity: Vec2(-220, 0),
            radius: 12
        )
        let target = AimTarget(
            position: Vec2(90, 8),
            velocity: Vec2(0, 0),
            radius: 14
        )

        let summary = runner.run(
            steps: 5,
            deltaTime: 0.016,
            menuState: menu,
            initialPlayerPosition: Vec2(0, 0),
            playerSpeed: 120,
            playerRadius: 15,
            manualMoveInput: .zero,
            manualAimDirection: Vec2(1, 0),
            projectile: ProjectileSpec(origin: Vec2(0, 0), speed: 400, maxRange: 500),
            targets: [target],
            threats: [threat]
        )

        XCTAssertEqual(summary.stepsExecuted, 5)
        XCTAssertGreaterThan(summary.dodgeStepsCount, 0)
        XCTAssertGreaterThan(summary.aimStepsCount, 0)
        XCTAssertNotEqual(summary.finalPlayerPosition, Vec2(0, 0))
    }
}
