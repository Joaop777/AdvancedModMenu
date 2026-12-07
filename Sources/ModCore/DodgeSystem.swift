import Foundation

public struct DodgeThreat: Equatable, Hashable, Codable, Sendable {
    public var position: Vec2
    public var velocity: Vec2
    public var radius: Double

    public init(position: Vec2, velocity: Vec2, radius: Double = 0) {
        self.position = position
        self.velocity = velocity
        self.radius = Swift.max(0, radius)
    }
}

public struct DodgeConfig: Equatable, Hashable, Codable, Sendable {
    public var dangerRadius: Double
    public var lookaheadTime: Double
    public var dodgeStrength: Double
    public var arenaHalfSize: Vec2?

    public init(
        dangerRadius: Double = 110,
        lookaheadTime: Double = 0.45,
        dodgeStrength: Double = 1.0,
        arenaHalfSize: Vec2? = nil
    ) {
        self.dangerRadius = Swift.max(0, dangerRadius)
        self.lookaheadTime = Swift.max(0.01, lookaheadTime)
        self.dodgeStrength = MathUtil.clamp(dodgeStrength, 0.0, 1.0)
        self.arenaHalfSize = arenaHalfSize
    }
}

public struct DodgeDecision: Equatable, Sendable {
    public let isDodging: Bool
    public let moveDirection: Vec2
    public let urgency: Double

    public init(isDodging: Bool, moveDirection: Vec2, urgency: Double) {
        self.isDodging = isDodging
        self.moveDirection = moveDirection
        self.urgency = MathUtil.clamp(urgency, 0.0, 1.0)
    }
}

public enum DodgeSystem {
    public static func evaluate(
        playerPosition: Vec2,
        playerRadius: Double,
        manualInput: Vec2,
        threats: [DodgeThreat],
        config: DodgeConfig = DodgeConfig()
    ) -> DodgeDecision {
        let manualUnit = manualInput.normalized()
        guard playerPosition.isFinite, !threats.isEmpty else {
            return DodgeDecision(isDodging: false, moveDirection: manualUnit, urgency: 0)
        }

        let safePlayerRadius = Swift.max(0, playerRadius)
        var avoidSum = Vec2.zero
        var maxUrgency = 0.0

        for threat in threats {
            guard threat.position.isFinite, threat.velocity.isFinite else { continue }
            let speed = threat.velocity.length
            guard speed > 1e-9 else { continue }

            let toPlayer = playerPosition - threat.position
            let dist = toPlayer.length
            let combinedRadius = safePlayerRadius + threat.radius + config.dangerRadius
            let proj = toPlayer.dot(threat.velocity) / speed
            guard proj >= -combinedRadius, proj <= speed * config.lookaheadTime else { continue }

            let closestPoint = threat.position + threat.velocity.normalized() * Swift.max(0, proj)
            let closestDist = (playerPosition - closestPoint).length
            guard closestDist <= combinedRadius else { continue }

            let timeToClosest = Swift.max(0, proj) / speed
            let timeFactor = 1.0 - MathUtil.clamp(timeToClosest / config.lookaheadTime, 0.0, 1.0)
            let distFactor = 1.0 - MathUtil.clamp(closestDist / Swift.max(1e-6, combinedRadius), 0.0, 1.0)

            let urgency = Swift.max(timeFactor, distFactor)
            let dirToPlayer = dist > 1e-9 ? (toPlayer / dist) : Vec2.zero
            let perp = threat.velocity.normalized().perpendicular
            let sideSign: Double = perp.dot(dirToPlayer) >= 0 ? 1.0 : -1.0
            let lateralDir = (perp * sideSign + dirToPlayer * 0.45).normalized()

            let weight = urgency * urgency
            avoidSum = avoidSum + lateralDir * weight
            if urgency > maxUrgency {
                maxUrgency = urgency
            }
        }

        guard maxUrgency > 0.0, avoidSum.length > 1e-9 else {
            return DodgeDecision(isDodging: false, moveDirection: manualUnit, urgency: 0)
        }

        let dodgeUnit = avoidSum.normalized()
        let shapedUrgency = MathUtil.clamp(maxUrgency * 0.85 + (maxUrgency * maxUrgency) * 0.15, 0.0, 1.0)
        let blend = MathUtil.clamp(config.dodgeStrength * shapedUrgency, 0.0, 1.0)
        let finalDir = manualUnit == .zero ? dodgeUnit : manualUnit.lerp(to: dodgeUnit, t: blend).normalized()

        return DodgeDecision(isDodging: true, moveDirection: finalDir, urgency: maxUrgency)
    }
}
