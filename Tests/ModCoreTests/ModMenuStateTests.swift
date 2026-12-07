import XCTest
@testable import ModCore

final class ModMenuStateTests: XCTestCase {
    func testToggleFeatures() {
        var menu = ModMenuState()
        XCTAssertTrue(menu.settings.autoDodgeEnabled)
        XCTAssertTrue(menu.settings.aimAssistEnabled)
        menu.toggleAutoDodge()
        menu.toggleAimAssist()
        XCTAssertFalse(menu.settings.autoDodgeEnabled)
        XCTAssertFalse(menu.settings.aimAssistEnabled)
    }

    func testHiddenMenuRemainsClickableAndRevealsOnTap() {
        var menu = ModMenuState(isMenuExpanded: true, isMenuHidden: false)
        menu.hideMenu()
        XCTAssertTrue(menu.isMenuHidden)
        XCTAssertFalse(menu.isVisuallyRendered)
        XCTAssertFalse(menu.isMenuExpanded)
        XCTAssertTrue(menu.isHitAreaActive)
        let revealed = menu.handleHiddenMenuTap()
        XCTAssertTrue(revealed)
        XCTAssertFalse(menu.isMenuHidden)
        XCTAssertTrue(menu.isVisuallyRendered)
    }
}
