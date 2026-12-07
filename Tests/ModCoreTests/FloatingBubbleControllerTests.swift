import XCTest
@testable import ModCore

final class FloatingBubbleControllerTests: XCTestCase {
    func testBubbleTapExpandsCollapsesAndRevealsWhenHidden() {
        var controller = FloatingBubbleController()
        XCTAssertTrue(controller.presentation.isBubbleVisible)
        XCTAssertFalse(controller.presentation.isPanelVisible)
        controller.onBubbleTap()
        XCTAssertTrue(controller.presentation.isPanelVisible)
        controller.hideMenu()
        XCTAssertFalse(controller.presentation.isBubbleVisible)
        XCTAssertFalse(controller.presentation.isPanelVisible)
        XCTAssertTrue(controller.presentation.isHitAreaActive)
        controller.onBubbleTap()
        XCTAssertTrue(controller.presentation.isBubbleVisible)
        XCTAssertFalse(controller.presentation.isPanelVisible)
    }

    func testPresetSelectionAndFeatureTogglesReflectInPresentation() {
        var controller = FloatingBubbleController()
        controller.selectPreset(.testing)
        XCTAssertEqual(controller.presentation.activePreset, .testing)
        XCTAssertTrue(controller.presentation.autoDodgeEnabled)
        XCTAssertTrue(controller.presentation.aimAssistEnabled)
        controller.toggleAutoDodge()
        controller.toggleAimAssist()
        XCTAssertFalse(controller.presentation.autoDodgeEnabled)
        XCTAssertFalse(controller.presentation.aimAssistEnabled)
    }
}
