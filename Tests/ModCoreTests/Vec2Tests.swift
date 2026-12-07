import XCTest
import Foundation
@testable import ModCore

final class Vec2Tests: XCTestCase {

    func testArithmetic() {
        XCTAssertEqual(Vec2(1, 2) + Vec2(3, 4), Vec2(4, 6))
        XCTAssertEqual(Vec2(5, 5) - Vec2(2, 3), Vec2(3, 2))
        XCTAssertEqual(Vec2(1, 2) * 3, Vec2(3, 6))
        XCTAssertEqual(3 * Vec2(1, 2), Vec2(3, 6))
        XCTAssertEqual(Vec2(4, 6) / 2, Vec2(2, 3))
        XCTAssertEqual(-Vec2(1, -2), Vec2(-1, 2))

        var v = Vec2(1, 1)
        v += Vec2(2, 3)
        XCTAssertEqual(v, Vec2(3, 4))
        v -= Vec2(1, 1)
        XCTAssertEqual(v, Vec2(2, 3))
        v *= 2
        XCTAssertEqual(v, Vec2(4, 6))
    }

    func testDotAndCross() {
        XCTAssertEqual(Vec2(1, 0).dot(Vec2(0, 1)), 0)
        XCTAssertEqual(Vec2(2, 3).dot(Vec2(4, 5)), 23)
        XCTAssertEqual(Vec2(1, 0).cross(Vec2(0, 1)), 1)
        XCTAssertEqual(Vec2(0, 1).cross(Vec2(1, 0)), -1)
        XCTAssertEqual(Vec2(2, 3).cross(Vec2(4, 5)), -2)
    }

    func testLengthAndDistance() {
        XCTAssertEqual(Vec2(3, 4).length, 5)
        XCTAssertEqual(Vec2(3, 4).lengthSquared, 25)
        XCTAssertEqual(Vec2(1, 1).distance(to: Vec2(4, 5)), 5)
        XCTAssertEqual(Vec2(1, 1).distanceSquared(to: Vec2(4, 5)), 25)
    }

    func testNormalized() {
        XCTAssertEqual(Vec2(0, 5).normalized(), Vec2(0, 1))
        XCTAssertEqual(Vec2.zero.normalized(), Vec2.zero)
        XCTAssertEqual(Vec2(1e-15, 0).normalized(), Vec2.zero)
        XCTAssertEqual(Vec2(3, 4).normalized().length, 1, accuracy: 1e-12)
    }

    func testClampedLength() {
        XCTAssertVec2Equal(Vec2(6, 8).clampedLength(max: 5), Vec2(3, 4))
        XCTAssertEqual(Vec2(0.3, 0.4).clampedLength(max: 5), Vec2(0.3, 0.4))
        XCTAssertEqual(Vec2(3, 4).clampedLength(max: -1), Vec2.zero)
        XCTAssertEqual(Vec2.zero.clampedLength(max: 0), Vec2.zero)
    }

    func testRotation() {
        XCTAssertVec2Equal(Vec2(1, 0).rotated(by: .pi / 2), Vec2(0, 1))
        XCTAssertVec2Equal(Vec2(1, 0).rotated(by: .pi), Vec2(-1, 0))

        // Rotação preserva comprimento (vetores pseudoaleatórios reproduzíveis).
        var rng = SeededGenerator(seed: 42)
        for _ in 0..<200 {
            let v = Vec2(Double.random(in: -100...100, using: &rng),
                         Double.random(in: -100...100, using: &rng))
            let a = Double.random(in: -10...10, using: &rng)
            XCTAssertEqual(v.rotated(by: a).length, v.length, accuracy: 1e-9)
        }
    }

    func testPerpendicular() {
        XCTAssertEqual(Vec2(1, 0).perpendicular, Vec2(0, 1))
        XCTAssertEqual(Vec2(3, 4).perpendicular.dot(Vec2(3, 4)), 0)
    }

    func testFromAngleAndAngle() {
        XCTAssertVec2Equal(Vec2.fromAngle(.pi / 2, length: 2), Vec2(0, 2))
        XCTAssertEqual(Vec2(0, 1).angle, .pi / 2, accuracy: 1e-12)
        XCTAssertEqual(Vec2(-1, 0).angle, .pi, accuracy: 1e-12)
    }

    func testLerp() {
        XCTAssertVec2Equal(Vec2(0, 0).lerp(to: Vec2(10, 20), t: 0.5), Vec2(5, 10))
        XCTAssertVec2Equal(Vec2(3, 4).lerp(to: Vec2(10, 20), t: 0), Vec2(3, 4))
        XCTAssertVec2Equal(Vec2(3, 4).lerp(to: Vec2(10, 20), t: 1), Vec2(10, 20))
    }

    func testIsFinite() {
        XCTAssertTrue(Vec2(1, 2).isFinite)
        XCTAssertFalse(Vec2(.infinity, 0).isFinite)
        XCTAssertFalse(Vec2(.nan, 1).isFinite)
    }

    func testApproximateEquality() {
        XCTAssertTrue(Vec2(1, 1).isApproximatelyEqual(to: Vec2(1 + 1e-10, 1)))
        XCTAssertFalse(Vec2(1, 1).isApproximatelyEqual(to: Vec2(1.1, 1)))
    }

    func testCodableRoundTrip() throws {
        let original = Vec2(1.5, -2.25)
        let data = try JSONEncoder().encode(original)
        let decoded = try JSONDecoder().decode(Vec2.self, from: data)
        XCTAssertEqual(decoded, original)
    }

    func testHashable() {
        let set: Set<Vec2> = [Vec2(1, 2), Vec2(1, 2), Vec2(2, 1)]
        XCTAssertEqual(set.count, 2)
    }
}
