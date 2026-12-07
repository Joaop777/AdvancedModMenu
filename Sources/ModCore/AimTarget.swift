import Foundation

/// Representa um alvo movel dentro da simulacao (sem dependencia de UIKit/SpriteKit).
public struct AimTarget: Equatable, Hashable, Codable, Sendable {
    public var position: Vec2
    public var velocity: Vec2
    public var radius: Double

    public init(position: Vec2, velocity: Vec2 = .zero, radius: Double = 0) {
        self.position = position
        self.velocity = velocity
        self.radius = Swift.max(0, radius)
    }

    /// Posicao prevista do alvo apos dt segundos assumindo velocidade constante.
    public func predictedPosition(after dt: Double) -> Vec2 {
        position + velocity * dt
    }
}

/// Parametros de lancamento usados pelo AimSystem.
public struct ProjectileSpec: Equatable, Hashable, Codable, Sendable {
    public var origin: Vec2
    public var speed: Double
    public var maxRange: Double?

    public init(origin: Vec2, speed: Double, maxRange: Double? = nil) {
        self.origin = origin
        self.speed = speed
        self.maxRange = maxRange
    }
}

/// Resultado de um calculo de mira.
public struct AimSolution: Equatable, Sendable {
    public let aimPoint: Vec2
    public let direction: Vec2
    public let angle: Double
    public let timeToImpact: Double?

    public init(aimPoint: Vec2, direction: Vec2, angle: Double, timeToImpact: Double?) {
        self.aimPoint = aimPoint
        self.direction = direction
        self.angle = angle
        self.timeToImpact = timeToImpact
    }
}
