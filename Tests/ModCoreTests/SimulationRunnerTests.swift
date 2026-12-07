import XCTest
@testable import ModCore

final class SimulationRunnerTests: XCTestCase {
    func testRunnerExecutesStepsAndTracksDodgeAndAim() {
        let engine = CombatModEngine(seed: 42, playerPosition: Vec2(0, 0), playerSpeed: 100)
        var runner = SimulationRunner(engine: engine)
        var menu = ModMenuState()
        ModPresets.apply(preset: .testing, to: &menu)

        let projectile = Projectile(
            position: Vec2(60, 0),
            velocity: Vec2(-200, 0),
            radius: 10
        )
        let target = AimTarget(
            position: Vec2(120, 15),
            velocity: Vec2(0, 0),
            radius: 12
        )

        let summary = runner.run(
            steps: 5,
            deltaTime: 0.016,
            menuState: menu,
            manualMoveInput: Vec2(0, 0),
            projectiles: [projectile],
            targets: [target],
            aimOrigin: Vec2(0, 0),
            currentAimDirection: Vec2(1, 0)
        )

        XCTAssertEqual(summary.stepsExecuted, 5)
        XCTAssertGreaterThan(summary.dodgeStepsCount, 0)
        XCTAssertGreaterThan(summary.aimStepsCount, 0)
        XCTAssertNotEqual(summary.finalPlayerPosition, Vec2(0, 0))
    }

    func testRunnerRespectsDisabledFeaturesInMenuState() {
        let engine = CombatModEngine(seed: 42, playerPosition: Vec2(0, 0), playerSpeed: 100)
        var runner = SimulationRunner(engine: engine)
        var menu = ModMenuState()
        menu.toggleAutoDodge()
        menu.toggleAimAssist()

        let summary = runner.run(
            steps: 3,
            deltaTime: 0.016,
            menuState: menu,
            manualMoveInput: Vec2(1, 0)
        )

        XCTAssertEqual(summary.stepsExecuted, 3)
        XCTAssertEqual(summary.dodgeStepsCount, 0)
        XCTAssertEqual(summary.aimStepsCount, 0)
    }
}
