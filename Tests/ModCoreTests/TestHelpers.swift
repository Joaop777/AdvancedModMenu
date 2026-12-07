import XCTest
@testable import ModCore

func XCTAssertVec2Equal(
    _ a: Vec2, _ b: Vec2, accuracy: Double = 1e-9,
    file: StaticString = #filePath, line: UInt = #line
) {
    XCTAssertEqual(a.x, b.x, accuracy: accuracy, "x difere", file: file, line: line)
    XCTAssertEqual(a.y, b.y, accuracy: accuracy, "y difere", file: file, line: line)
}
