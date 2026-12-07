import Foundation

/// Utilidades numéricas usadas pela mira (interceptação) e pelo desvio.
public enum MathUtil {

    public static func clamp<T: Comparable>(_ value: T, _ lower: T, _ upper: T) -> T {
        Swift.min(Swift.max(value, lower), upper)
    }

    /// Normaliza um ângulo para o intervalo (-π, π].
    public static func wrapAngle(_ angle: Double) -> Double {
        var r = angle.truncatingRemainder(dividingBy: 2 * Double.pi)
        if r > Double.pi {
            r -= 2 * Double.pi
        } else if r <= -Double.pi {
            r += 2 * Double.pi
        }
        return r
    }

    /// Menor raiz estritamente positiva (> `epsilon`) de `a·t² + b·t + c = 0`.
    /// Retorna `nil` se não houver raiz real positiva.
    ///
    /// Usa a forma numericamente estável (evita cancelamento catastrófico
    /// quando `b²` é muito maior que `4ac`) e trata o caso linear (`a ≈ 0`).
    /// É a base do cálculo de interceptação do `AimSystem` (Etapa 2).
    public static func smallestPositiveRoot(
        a: Double, b: Double, c: Double, epsilon: Double = 1e-9
    ) -> Double? {
        guard a.isFinite, b.isFinite, c.isFinite else { return nil }

        if abs(a) < 1e-12 {
            guard abs(b) >= 1e-12 else { return nil }
            let t = -c / b
            return t > epsilon ? t : nil
        }

        let discriminant = b * b - 4 * a * c
        guard discriminant >= 0 else { return nil }

        let sq = discriminant.squareRoot()
        let q = -0.5 * (b + (b >= 0 ? sq : -sq))
        let r1 = q / a
        let r2 = q != 0 ? c / q : r1

        var best: Double?
        for r in [r1, r2] where r > epsilon {
            if let current = best {
                best = Swift.min(current, r)
            } else {
                best = r
            }
        }
        return best
    }
}
