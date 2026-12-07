import Foundation

public struct AimAssistConfig: Equatable, Hashable, Codable, Sendable {
    public var strength: Double
    public var fovRadians: Double
    public var humanJitterRadians: Double
    public var maxTurnRadians: Double

    public init(
        strength: Double = 0.65,
        fovRadians: Double = .pi / 3,
        humanJitterRadians: Double = 0.03,
        maxTurnRadians: Double = 0.14
    ) {
        self.strength = MathUtil.clamp(strength, 0.0, 1.0)
        self.fovRadians = Swift.max(0.0, fovRadians)
        self.humanJitterRadians = Swift.max(0.0, humanJitterRadians)
        self.maxTurnRadians = Swift.max(0.001, maxTurnRadians)
    }
}

public enum AimSystem {
    public static func directAim(from origin: Vec2, toward target: AimTarget, maxRange: Double? = nil) -> AimSolution? {
        guard origin.isFinite, target.position.isFinite else { return nil }
        let delta = target.position - origin
        let dist = delta.length
        guard dist > 1e-12 else { return nil }
        if let maxRange {
            guard maxRange.isFinite, maxRange > 0, dist <= maxRange else { return nil }
        }
        let dir = delta / dist
        return AimSolution(aimPoint: target.position, direction: dir, angle: dir.angle, timeToImpact: nil)
    }

    public static func interceptAim(projectile: ProjectileSpec, target: AimTarget) -> AimSolution? {
        guard projectile.origin.isFinite, projectile.speed.isFinite, projectile.speed > 1e-9,
              target.position.isFinite, target.velocity.isFinite else {
            return nil
        }
        if let maxRange = projectile.maxRange {
            guard maxRange.isFinite, maxRange > 0 else { return nil }
        }
        let r0 = target.position - projectile.origin
        let v = target.velocity
        let s = projectile.speed
        let a = v.dot(v) - s * s
        let b = 2.0 * r0.dot(v)
        let c = r0.dot(r0)
        guard let t = MathUtil.smallestPositiveRoot(a: a, b: b, c: c) else {
            return nil
        }
        let aimPoint = target.predictedPosition(after: t)
        let delta = aimPoint - projectile.origin
        let dist = delta.length
        guard dist > 1e-12 else { return nil }
        if let maxRange = projectile.maxRange, dist > maxRange {
            return nil
        }
        let dir = delta / dist
        return AimSolution(aimPoint: aimPoint, direction: dir, angle: dir.angle, timeToImpact: t)
    }

    public static func assistedAim(
        projectile: ProjectileSpec,
        manualDirection: Vec2,
        targets: [AimTarget],
        config: AimAssistConfig = AimAssistConfig(),
        rng: inout SeededGenerator
    ) -> AimSolution? {
        let manualUnit = manualDirection.normalized()
        guard manualUnit != .zero, config.strength > 0 else { return nil }

        var bestSolution: AimSolution?
        var bestAngleDiff = Double.infinity

        for target in targets {
            guard let exact = interceptAim(projectile: projectile, target: target) else { continue }
            let angleDiff = abs(MathUtil.wrapAngle(exact.angle - manualUnit.angle))
            guard angleDiff <= config.fovRadians * 0.5 else { continue }
            if angleDiff < bestAngleDiff {
                bestAngleDiff = angleDiff
                bestSolution = exact
            }
        }

        guard let chosen = bestSolution else { return nil }
        let angleDelta = MathUtil.wrapAngle(chosen.angle - manualUnit.angle)

        let proximityScale = MathUtil.clamp(abs(angleDelta) / 0.25, 0.35, 1.0)
        let desiredStep = angleDelta * config.strength * proximityScale
        let clampedStep = MathUtil.clamp(desiredStep, -config.maxTurnRadians, config.maxTurnRadians)

        let jitter: Double
        if config.humanJitterRadians > 0 {
            let r1 = Double.random(in: -config.humanJitterRadians...config.humanJitterRadians, using: &rng)
            let r2 = Double.random(in: -config.humanJitterRadians...config.humanJitterRadians, using: &rng)
            jitter = (r1 + r2) * 0.5
        } else {
            jitter = 0.0
        }

        let finalAngle = MathUtil.wrapAngle(manualUnit.angle + clampedStep + jitter)
        let finalDir = Vec2.fromAngle(finalAngle)
        let dist = (chosen.aimPoint - projectile.origin).length
        let finalPoint = projectile.origin + finalDir * dist
        return AimSolution(aimPoint: finalPoint, direction: finalDir, angle: finalAngle, timeToImpact: chosen.timeToImpact)
    }
}
