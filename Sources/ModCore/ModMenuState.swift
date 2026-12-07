import Foundation

public struct ModMenuState: Equatable, Hashable, Codable, Sendable {
    public var isMenuExpanded: Bool
    public var isMenuHidden: Bool
    public var bubblePosition: Vec2
    public var settings: ModSettings

    public init(
        isMenuExpanded: Bool = false,
        isMenuHidden: Bool = false,
        bubblePosition: Vec2 = Vec2(0.85, 0.25),
        settings: ModSettings = ModSettings()
    ) {
        self.isMenuExpanded = isMenuExpanded
        self.isMenuHidden = isMenuHidden
        self.bubblePosition = bubblePosition
        self.settings = settings
    }

    public var isVisuallyRendered: Bool {
        !isMenuHidden
    }

    public var isHitAreaActive: Bool {
        true
    }

    public mutating func toggleMenuExpanded() {
        guard !isMenuHidden else { return }
        isMenuExpanded.toggle()
    }

    public mutating func hideMenu() {
        isMenuHidden = true
        isMenuExpanded = false
    }

    public mutating func revealMenu() {
        isMenuHidden = false
    }

    public mutating func handleHiddenMenuTap() -> Bool {
        guard isMenuHidden else { return false }
        revealMenu()
        return true
    }

    public mutating func toggleAutoDodge() {
        settings.autoDodgeEnabled.toggle()
    }

    public mutating func toggleAimAssist() {
        settings.aimAssistEnabled.toggle()
    }
}
