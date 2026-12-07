import XCTest
@testable import ModCore

final class ModPresetsTests: XCTestCase {
    func testSubtleIsMoreDiscreetThanTesting() {
        let subtle = ModPresets.settings(for: .subtleHumanized)
        let testing = ModPresets.settings(for: .testing)
        XCTAssertLessThan(subtle.aimConfig.strength, testing.aimConfig.strength)
        XCTAssertGreaterThan(subtle.aimConfig.humanJitterRadians, testing.aimConfig.humanJitterRadians)
        XCTAssertLessThan(subtle.dodgeConfig.dodgeStrength, testing.dodgeConfig.dodgeStrength)
    }

    func testApplyPresetUpdatesMenuState() {
        var menu = ModMenuState()
        let expected = ModPresets.settings(for: .subtleHumanized)
        ModPresets.apply(preset: .subtleHumanized, to: &menu)
        XCTAssertEqual(menu.settings, expected)
    }
}
