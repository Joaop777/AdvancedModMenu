import XCTest
@testable import ModCore

final class AimSystemTests: XCTestCase {
    func testDirectAimAndRange() {
        let origin = Vec2(0, 0)
        let target = AimTarget(position: Vec2(100, 0))
        let sol = AimSystem.directAim(from: origin, toward: target, maxRange: 150)
        XCTAssertNotNil(sol)
        XCTAssertEqual(sol?.angle ?? 999, 0, accuracy: 1e-9)
        XCTAssertNil(AimSystem.directAim(from: origin, toward: target, maxRange: 50))
    }

    func testInterceptAimMovingTarget() {
        let spec = ProjectileSpec(origin: Vec2(0, 0), speed: 200)
        let target = AimTarget(position: Vec2(200, 100), velocity: Vec2(0, 50))
        let sol = AimSystem.interceptAim(projectile: spec, target: target)
        XCTAssertNotNil(sol)
        guard let s = sol, let t = s.timeToImpact else { return }
        XCTAssertGreaterThan(t, 0)
        let expectedTargetPos = target.predictedPosition(after: t)
        XCTAssertTrue(s.aimPoint.isApproximatelyEqual(to: expectedTargetPos, tolerance: 1e-6))
        let projTravel = (s.aimPoint - spec.origin).length
        XCTAssertEqual(projTravel, spec.speed * t, accuracy: 1e-6)
    }

    func testAssistedAimFovAndDeterminism() {
        let spec = ProjectileSpec(origin: Vec2(0, 0), speed: 300)
        let inFov = AimTarget(position: Vec2(150, 20), velocity: Vec2(0, 10))
        let outOfFov = AimTarget(position: Vec2(-150, 0), velocity: .zero)
        var rng1 = SeededGenerator(seed: 42)
        var rng2 = SeededGenerator(seed: 42)
        let cfg = AimAssistConfig(strength: 0.5, fovRadians: .pi / 3, humanJitterRadians: 0.02)
        let r1 = AimSystem.assistedAim(projectile: spec, manualDirection: Vec2(1, 0), targets: [outOfFov, inFov], config: cfg, rng: &rng1)
        let r2 = AimSystem.assistedAim(projectile: spec, manualDirection: Vec2(1, 0), targets: [outOfFov, inFov], config: cfg, rng: &rng2)
        XCTAssertNotNil(r1)
        XCTAssertEqual(r1, r2)
        XCTAssertNil(AimSystem.assistedAim(projectile: spec, manualDirection: Vec2(1, 0), targets: [outOfFov], config: cfg, rng: &rng1))
    }
}
