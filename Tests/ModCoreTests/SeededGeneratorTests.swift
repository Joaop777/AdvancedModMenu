import XCTest
@testable import ModCore

final class SeededGeneratorTests: XCTestCase {

    func testKnownSplitMix64Vector() {
        // Vetor de referência publicado do SplitMix64 para semente 0.
        var rng = SeededGenerator(seed: 0)
        let first = rng.next()
        let second = rng.next()
        let third = rng.next()
        XCTAssertEqual(first, 0xE220_A839_7B1D_CDAF as UInt64)
        XCTAssertEqual(second, 0x6E78_9E6A_A1B9_65F4 as UInt64)
        XCTAssertEqual(third, 0x06C4_5D18_8009_454F as UInt64)
    }

    func testDeterministic() {
        var a = SeededGenerator(seed: 123)
        var b = SeededGenerator(seed: 123)
        for _ in 0..<100 {
            let x = a.next()
            let y = b.next()
            XCTAssertEqual(x, y)
        }
    }

    func testDifferentSeedsDiffer() {
        var a = SeededGenerator(seed: 1)
        var b = SeededGenerator(seed: 2)
        let x = a.next()
        let y = b.next()
        XCTAssertNotEqual(x, y)
    }

    func testUnitDoublesAreInRangeWithSaneMean() {
        var rng = SeededGenerator(seed: 7)
        var sum = 0.0
        let n = 10_000
        for _ in 0..<n {
            let d = Double.random(in: 0..<1, using: &rng)
            XCTAssertGreaterThanOrEqual(d, 0)
            XCTAssertLessThan(d, 1)
            sum += d
        }
        XCTAssertEqual(sum / Double(n), 0.5, accuracy: 0.05)
    }
}
