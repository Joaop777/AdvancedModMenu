import Foundation

/// Vetor 2D em `Double`. Sem dependência de CoreGraphics, para que a lógica
/// possa ser testada em qualquer plataforma. A conversão para `CGPoint`
/// acontece apenas na camada SpriteKit (Etapa 4).
public struct Vec2: Equatable, Hashable, Codable, Sendable {
    public var x: Double
    public var y: Double

    public init(_ x: Double, _ y: Double) {
        self.x = x
        self.y = y
    }

    public init(x: Double, y: Double) {
        self.x = x
        self.y = y
    }

    public static let zero = Vec2(0, 0)
    public static let unitX = Vec2(1, 0)
    public static let unitY = Vec2(0, 1)

    /// Vetor a partir de ângulo (radianos, sentido anti-horário) e comprimento.
    public static func fromAngle(_ radians: Double, length: Double = 1) -> Vec2 {
        Vec2(cos(radians) * length, sin(radians) * length)
    }

    // MARK: - Propriedades

    public var lengthSquared: Double { x * x + y * y }
    public var length: Double { lengthSquared.squareRoot() }
    /// Ângulo em radianos, no intervalo (-π, π].
    public var angle: Double { atan2(y, x) }
    public var isFinite: Bool { x.isFinite && y.isFinite }
    /// Perpendicular girada 90° no sentido anti-horário.
    public var perpendicular: Vec2 { Vec2(-y, x) }

    // MARK: - Operações

    public func dot(_ other: Vec2) -> Double { x * other.x + y * other.y }

    /// Produto vetorial 2D (componente z): positivo se `other` está
    /// no sentido anti-horário em relação a `self`.
    public func cross(_ other: Vec2) -> Double { x * other.y - y * other.x }

    public func distance(to other: Vec2) -> Double { (other - self).length }
    public func distanceSquared(to other: Vec2) -> Double { (other - self).lengthSquared }

    /// Retorna o vetor unitário, ou `.zero` se o comprimento for menor que `epsilon`
    /// (evita NaN por divisão por zero).
    public func normalized(epsilon: Double = 1e-12) -> Vec2 {
        let len = length
        guard len > epsilon else { return .zero }
        return Vec2(x / len, y / len)
    }

    /// Limita o comprimento a `maxLength` (valores negativos contam como 0).
    public func clampedLength(max maxLength: Double) -> Vec2 {
        let limit = Swift.max(0, maxLength)
        let len = length
        guard len > limit else { return self }
        return self * (limit / len)
    }

    public func rotated(by radians: Double) -> Vec2 {
        let c = cos(radians)
        let s = sin(radians)
        return Vec2(x * c - y * s, x * s + y * c)
    }

    public func lerp(to other: Vec2, t: Double) -> Vec2 {
        self + (other - self) * t
    }

    public func isApproximatelyEqual(to other: Vec2, tolerance: Double = 1e-9) -> Bool {
        abs(x - other.x) <= tolerance && abs(y - other.y) <= tolerance
    }

    // MARK: - Operadores

    public static func + (lhs: Vec2, rhs: Vec2) -> Vec2 { Vec2(lhs.x + rhs.x, lhs.y + rhs.y) }
    public static func - (lhs: Vec2, rhs: Vec2) -> Vec2 { Vec2(lhs.x - rhs.x, lhs.y - rhs.y) }
    public static func * (lhs: Vec2, rhs: Double) -> Vec2 { Vec2(lhs.x * rhs, lhs.y * rhs) }
    public static func * (lhs: Double, rhs: Vec2) -> Vec2 { Vec2(lhs * rhs.x, lhs * rhs.y) }
    public static func / (lhs: Vec2, rhs: Double) -> Vec2 { Vec2(lhs.x / rhs, lhs.y / rhs) }
    public static prefix func - (v: Vec2) -> Vec2 { Vec2(-v.x, -v.y) }

    public static func += (lhs: inout Vec2, rhs: Vec2) { lhs = lhs + rhs }
    public static func -= (lhs: inout Vec2, rhs: Vec2) { lhs = lhs - rhs }
    public static func *= (lhs: inout Vec2, rhs: Double) { lhs = lhs * rhs }
}
