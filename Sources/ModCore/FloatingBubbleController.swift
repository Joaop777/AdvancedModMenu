import Foundation

public struct ModMenuPresentation: Equatable, Sendable {
    public let isBubbleVisible: Bool
    public let isPanelVisible: Bool
    public let isHitAreaActive: Bool
    public let bubblePosition: Vec2
    public let autoDodgeEnabled: Bool
    public let aimAssistEnabled: Bool
    public let activePreset: ModPresetKind?

    public init(state: ModMenuState, activePreset: ModPresetKind? = nil) {
        self.isBubbleVisible = state.isVisuallyRendered
        self.isPanelVisible = state.isVisuallyRendered && state.isMenuExpanded
        self.isHitAreaActive = state.isHitAreaActive
        self.bubblePosition = state.bubblePosition
        self.autoDodgeEnabled = state.settings.autoDodgeEnabled
        self.aimAssistEnabled = state.settings.aimAssistEnabled
        self.activePreset = activePreset
    }
}

public struct FloatingBubbleController: Equatable, Sendable {
    public var state: ModMenuState
    public var activePreset: ModPresetKind?

    public init(state: ModMenuState = ModMenuState(), activePreset: ModPresetKind? = .subtleHumanized) {
        self.state = state
        self.activePreset = activePreset
    }

    public var presentation: ModMenuPresentation {
        ModMenuPresentation(state: state, activePreset: activePreset)
    }

    public mutating func onBubbleTap() {
        if state.isMenuHidden {
            _ = state.handleHiddenMenuTap()
        } else {
            state.toggleMenuExpanded()
        }
    }

    public mutating func hideMenu() {
        state.hideMenu()
    }

    public mutating func revealMenu() {
        state.revealMenu()
    }

    public mutating func toggleAutoDodge() {
        state.toggleAutoDodge()
    }

    public mutating func toggleAimAssist() {
        state.toggleAimAssist()
    }

    public mutating func selectPreset(_ preset: ModPresetKind) {
        ModPresets.apply(preset: preset, to: &state)
        activePreset = preset
    }

    public mutating func moveBubble(to position: Vec2) {
        state.bubblePosition = position
    }
}
