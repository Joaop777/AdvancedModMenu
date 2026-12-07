import XCTest
@testable import ModCore

final class MathUtilTests: XCTestCase {

    func testClamp() {
        XCTAssertEqual(MathUtil.clamp(5, 0, 10), 5)
        XCTAssertEqual(MathUtil.clamp(-3, 0, 10), 0)
        XCTAssertEqual(MathUtil.clamp(42, 0, 10), 10)
        XCTAssertEqual(MathUtil.clamp(0.5, 0.0, 1.0), 0.5)
    }

    func testWrapAngle() {
        XCTAssertEqual(MathUtil.wrapAngle(0), 0)
        XCTAssertEqual(MathUtil.wrapAngle(2 * .pi + 0.5), 0.5, accuracy: 1e-9)
        XCTAssertEqual(MathUtil.wrapAngle(-2 * .pi - 0.5), -0.5, accuracy: 1e-9)
        XCTAssertEqual(MathUtil.wrapAngle(1.5 * .pi), -0.5 * .pi, accuracy: 1e-9)
        XCTAssertEqual(MathUtil.wrapAngle(-1.5 * .pi), 0.5 * .pi, accuracy: 1e-9)
        XCTAssertEqual(MathUtil.wrapAngle(.pi), .pi, accuracy: 1e-9)
        XCTAssertEqual(MathUtil.wrapAngle(-.pi), .pi, accuracy: 1e-9)
    }

    func testWrapAngleAlwaysInRange() {
        for i in -1000..<1000 {
            let w = MathUtil.wrapAngle(Double(i) * 0.37)
            XCTAssertGreaterThan(w, -Double.pi - 1e-12)
            XCTAssertLessThanOrEqual(w, Double.pi + 1e-12)
        }
    }

    func testQuadraticTwoPositiveRoots() throws {
        // (t-1)(t-2) e (t-2)(t-3): devolve a menor.
        XCTAssertEqual(try XCTUnwrap(MathUtil.smallestPositiveRoot(a: 1, b: -3, c: 2)), 1, accuracy: 1e-9)
        XCTAssertEqual(try XCTUnwrap(MathUtil.smallestPositiveRoot(a: 1, b: -5, c: 6)), 2, accuracy: 1e-9)
    }

    func testQuadraticOneNegativeRoot() throws {
        // (t+1)(t-3): só a raiz 3 é positiva.
        XCTAssertEqual(try XCTUnwrap(MathUtil.smallestPositiveRoot(a: 1, b: -2, c: -3)), 3, accuracy: 1e-9)
        // -(t-1)(t-2) = -t² + 3t - 2 (a negativo).
        XCTAssertEqual(try XCTUnwrap(MathUtil.smallestPositiveRoot(a: -1, b: 3, c: -2)), 1, accuracy: 1e-9)
    }

    func testQuadraticNoPositiveRoot() {
        XCTAssertNil(MathUtil.smallestPositiveRoot(a: 1, b: 0, c: 1))   // sem raízes reais
        XCTAssertNil(MathUtil.smallestPositiveRoot(a: 1, b: 3, c: 2))   // ambas negativas
        XCTAssertNil(MathUtil.smallestPositiveRoot(a: 0, b: 2, c: 4))   // linear, raiz negativa
        XCTAssertNil(MathUtil.smallestPositiveRoot(a: 0, b: 0, c: 5))   // linear degenerada
        XCTAssertNil(MathUtil.smallestPositiveRoot(a: 0, b: 0, c: 0))
    }

    func testQuadraticLinearAndDoubleRoot() throws {
        XCTAssertEqual(try XCTUnwrap(MathUtil.smallestPositiveRoot(a: 0, b: 2, c: -4)), 2, accuracy: 1e-9)
        XCTAssertEqual(try XCTUnwrap(MathUtil.smallestPositiveRoot(a: 1, b: -2, c: 1)), 1, accuracy: 1e-9)
    }

    func testQuadraticIgnoresRootAtZero() throws {
        // t² - t = 0 → raízes 0 e 1; 0 não conta como positiva.
        XCTAssertEqual(try XCTUnwrap(MathUtil.smallestPositiveRoot(a: 1, b: -1, c: 0)), 1, accuracy: 1e-9)
    }

    func testQuadraticNumericalStability() throws {
        // Raízes ≈ 1e8 e ≈ 1e-8. A fórmula ingênua perderia a raiz pequena.
        let r = try XCTUnwrap(MathUtil.smallestPositiveRoot(a: 1, b: -1e8, c: 1))
        XCTAssertEqual(r, 1e-8, accuracy: 1e-14)
    }

    func testQuadraticRejectsNonFiniteInput() {
        XCTAssertNil(MathUtil.smallestPositiveRoot(a: .nan, b: 1, c: 1))
        XCTAssertNil(MathUtil.smallestPositiveRoot(a: 1, b: .infinity, c: 1))
    }
}
