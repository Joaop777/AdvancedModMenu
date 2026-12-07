import Foundation

public struct DodgeThreat: Equatable, Hashable, Codable, Sendable {
    public var position: Vec2
    public var velocity: Vec2
    public var radius: Double

    public init(position: Vec2, velocity: Vec2, radius: Double = 0) {
        self.position = position.isFinite ? position : .zero
        self.velocity = velocity.isFinite ? velocity : .zero
        self.radius = (radius.isFinite && radius > 0) ? radius : 0
    }
}

public struct DodgeConfig: Equatable, Hashable, Codable, Sendable {
    public var dangerRadius: Double
    public var lookaheadTime: Double
    public var dodgeStrength: Double
    public var arenaHalfSize: Vec2?

    public init(
        dangerRadius: Double = 125,
        lookaheadTime: Double = 0.55,
        dodgeStrength: Double = 1.0,
        arenaHalfSize: Vec2? = nil
    ) {
        let safeRadius = dangerRadius.isFinite ? Swift.max(0, dangerRadius) : 0
        let safeLookahead = lookaheadTime.isFinite ? Swift.max(0.01, lookaheadTime) : 0.55
        let safeStrength = dodgeStrength.isFinite ? dodgeStrength : 0.0

        self.dangerRadius = safeRadius
        self.lookaheadTime = safeLookahead
        self.dodgeStrength = MathUtil.clamp(safeStrength, 0.0, 1.0)
        self.arenaHalfSize = arenaHalfSize
    }
}

public struct DodgeDecision: Equatable, Sendable {
    public let isDodging: Bool
    public let moveDirection: Vec2
    public let urgency: Double

    public init(isDodging: Bool, moveDirection: Vec2, urgency: Double) {
        self.isDodging = isDodging
        self.moveDirection = moveDirection.isFinite ? moveDirection : .zero
        let safeUrgency = urgency.isFinite ? urgency : 0.0
        self.urgency = MathUtil.clamp(safeUrgency, 0.0, 1.0)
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
        let manualUnit = manualInput.isFinite ? manualInput.normalized() : .zero
        guard playerPosition.isFinite, !threats.isEmpty else {
            return DodgeDecision(isDodging: false, moveDirection: manualUnit, urgency: 0)
        }

        let safePlayerRadius = (playerRadius.isFinite && playerRadius > 0) ? playerRadius : 0
        var avoidSum = Vec2.zero
        var maxUrgency = 0.0

        for threat in threats {
            guard threat.position.isFinite, threat.velocity.isFinite else { continue }
            let speed = threat.velocity.length
            guard speed.isFinite, speed > 1e-9 else { continue }

            let toPlayer = playerPosition - threat.position
            let dist = toPlayer.length
            guard dist.isFinite else { continue }

            let combinedRadius = safePlayerRadius + threat.radius + config.dangerRadius
            let proj = toPlayer.dot(threat.velocity) / speed
            guard proj.isFinite, proj >= -combinedRadius, proj <= speed * config.lookaheadTime else { continue }

            let threatDir = threat.velocity.normalized()
            let closestPoint = threat.position + threatDir * Swift.max(0, proj)
            let closestDist = (playerPosition - closestPoint).length
            guard closestDist.isFinite, closestDist <= combinedRadius else { continue }

            let timeToClosest = Swift.max(0, proj) / speed
            let timeFactor = 1.0 - MathUtil.clamp(timeToClosest / config.lookaheadTime, 0.0, 1.0)
            let distFactor = 1.0 - MathUtil.clamp(closestDist / Swift.max(1e-6, combinedRadius), 0.0, 1.0)

            // Urgencia responsiva e suave para dar esquiva eficaz sem parecer tranco mecanico
            let rawUrgency = Swift.max(timeFactor * 0.9 + distFactor * 0.35, Swift.max(timeFactor, distFactor))
            let clampedRaw = MathUtil.clamp(rawUrgency, 0.0, 1.0)
            let urgency = clampedRaw * clampedRaw * (3.0 - 2.0 * clampedRaw)

            let dirToPlayer = dist > 1e-9 ? (toPlayer / dist) : Vec2.zero
            let perp = threatDir.perpendicular
            let sideSign: Double = perp.dot(dirToPlayer) >= 0 ? 1.0 : -1.0

            // Movimentacao lateral rapida e fluida com leve afastamento da trajetoria
            let lateralDir = (perp * sideSign * 0.92 + dirToPlayer * 0.28).normalized()
            guard lateralDir.isFinite, lateralDir != .zero else { continue }

            let weight = Swift.max(0.15, urgency * urgency)
            avoidSum = avoidSum + lateralDir * weight
            if urgency > maxUrgency {
                maxUrgency = urgency
            }
        }

        guard maxUrgency > 0.01, avoidSum.length > 1e-9 else {
            return DodgeDecision(isDodging: false, moveDirection: manualUnit, urgency: 0)
        }

        let dodgeUnit = avoidSum.normalized()
        guard dodgeUnit.isFinite, dodgeUnit != .zero else {
            return DodgeDecision(isDodging: false, moveDirection: manualUnit, urgency: 0)
        }

        // Mistura rapida quando o perigo e real, preservando fluidez com input manual
        let effectiveUrgency = MathUtil.clamp(Swift.max(maxUrgency, 0.45), 0.0, 1.0)
        let movementFactor = (manualUnit == .zero) ? 1.0 : (0.70 + 0.30 * effectiveUrgency)
        let blend = MathUtil.clamp(config.dodgeStrength * effectiveUrgency * movementFactor, 0.0, 0.95)
        let finalDir = manualUnit == .zero ? dodgeUnit : manualUnit.lerp(to: dodgeUnit, t: blend).normalized()

        return DodgeDecision(isDodging: true, moveDirection: finalDir.isFinite ? finalDir : dodgeUnit, urgency: maxUrgency)
    }
}
