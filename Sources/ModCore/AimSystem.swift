import Foundation

public struct AimAssistConfig: Equatable, Hashable, Codable, Sendable {
    public var strength: Double
    public var fovRadians: Double
    public var humanJitterRadians: Double
    public var maxTurnRadians: Double

    public init(
        strength: Double = 0.62,
        fovRadians: Double = .pi / 3,
        humanJitterRadians: Double = 0.025,
        maxTurnRadians: Double = 0.14
    ) {
        let safeStrength = strength.isFinite ? strength : 0.0
        let safeFov = fovRadians.isFinite ? fovRadians : 0.0
        let safeJitter = humanJitterRadians.isFinite ? humanJitterRadians : 0.0
        let safeMaxTurn = maxTurnRadians.isFinite ? maxTurnRadians : 0.08

        self.strength = MathUtil.clamp(safeStrength, 0.0, 1.0)
        self.fovRadians = Swift.max(0.0, safeFov)
        self.humanJitterRadians = Swift.max(0.0, safeJitter)
        self.maxTurnRadians = MathUtil.clamp(safeMaxTurn, 0.001, 1.0)
    }
}

public enum AimSystem {
    public static func directAim(from origin: Vec2, toward target: AimTarget, maxRange: Double? = nil) -> AimSolution? {
        guard origin.isFinite, target.position.isFinite else { return nil }
        let delta = target.position - origin
        let dist = delta.length
        guard dist.isFinite, dist > 1e-12 else { return nil }
        if let maxRange {
            guard maxRange.isFinite, maxRange > 0, dist <= maxRange else { return nil }
        }
        let dir = delta / dist
        guard dir.isFinite else { return nil }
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
        guard let t = MathUtil.smallestPositiveRoot(a: a, b: b, c: c), t.isFinite, t > 0 else {
            return nil
        }
        let aimPoint = target.predictedPosition(after: t)
        guard aimPoint.isFinite else { return nil }
        let delta = aimPoint - projectile.origin
        let dist = delta.length
        guard dist.isFinite, dist > 1e-12 else { return nil }
        if let maxRange = projectile.maxRange, dist > maxRange {
            return nil
        }
        let dir = delta / dist
        guard dir.isFinite else { return nil }
        return AimSolution(aimPoint: aimPoint, direction: dir, angle: dir.angle, timeToImpact: t)
    }

    public static func assistedAim(
        projectile: ProjectileSpec,
        manualDirection: Vec2,
        targets: [AimTarget],
        config: AimAssistConfig = AimAssistConfig(),
        rng: inout SeededGenerator
    ) -> AimSolution? {
        guard manualDirection.isFinite, projectile.origin.isFinite else { return nil }
        let manualUnit = manualDirection.normalized()
        guard manualUnit != .zero, manualUnit.isFinite, config.strength > 0 else { return nil }

        var bestSolution: AimSolution?
        var bestAngleDiff = Double.infinity

        for target in targets {
            guard let exact = interceptAim(projectile: projectile, target: target) else { continue }
            let angleDiff = abs(MathUtil.wrapAngle(exact.angle - manualUnit.angle))
            guard angleDiff.isFinite, angleDiff <= config.fovRadians * 0.5 else { continue }
            if angleDiff < bestAngleDiff {
                bestAngleDiff = angleDiff
                bestSolution = exact
            }
        }

        guard let chosen = bestSolution else { return nil }
        let angleDelta = MathUtil.wrapAngle(chosen.angle - manualUnit.angle)
        guard angleDelta.isFinite else { return nil }

        // Mantem o auxilio na faixa util (~55% a 70% de ganho efetivo) sem virar aimbot 100% cravado
        let bandScale = MathUtil.clamp(0.55 + 0.15 * MathUtil.clamp(abs(angleDelta) / 0.30, 0.0, 1.0), 0.50, 0.70)
        let effectiveStrength = config.strength * bandScale
        let desiredStep = angleDelta * effectiveStrength
        let clampedStep = MathUtil.clamp(desiredStep, -config.maxTurnRadians, config.maxTurnRadians)

        // Micro-variacao natural concentrada perto de zero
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
        guard finalDir.isFinite else { return nil }

        let dist = (chosen.aimPoint - projectile.origin).length
        let safeDist = (dist.isFinite && dist > 1e-6) ? dist : 1.0
        let finalPoint = projectile.origin + finalDir * safeDist
        return AimSolution(aimPoint: finalPoint, direction: finalDir, angle: finalAngle, timeToImpact: chosen.timeToImpact)
    }
}
