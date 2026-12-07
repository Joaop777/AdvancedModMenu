import Foundation

public enum ModPresetKind: String, CaseIterable, Codable, Sendable {
    case subtleHumanized
    case testing
}

public enum ModPresets {
    public static func settings(for kind: ModPresetKind) -> ModSettings {
        switch kind {
        case .subtleHumanized:
            return ModSettings(
                aimAssistEnabled: true,
                autoDodgeEnabled: true,
                aimConfig: AimAssistConfig(
                    strength: 0.62,
                    fovRadians: .pi / 4.5,
                    humanJitterRadians: 0.022,
                    maxTurnRadians: 0.11
                ),
                dodgeConfig: DodgeConfig(
                    dangerRadius: 120,
                    lookaheadTime: 0.52,
                    dodgeStrength: 0.88,
                    arenaHalfSize: nil
                )
            )
        case .testing:
            return ModSettings(
                aimAssistEnabled: true,
                autoDodgeEnabled: true,
                aimConfig: AimAssistConfig(
                    strength: 0.85,
                    fovRadians: .pi / 2,
                    humanJitterRadians: 0.005,
                    maxTurnRadians: 0.40
                ),
                dodgeConfig: DodgeConfig(
                    dangerRadius: 130,
                    lookaheadTime: 0.60,
                    dodgeStrength: 1.0,
                    arenaHalfSize: nil
                )
            )
        }
    }

    public static func apply(preset: ModPresetKind, to menuState: inout ModMenuState) {
        menuState.settings = settings(for: preset)
    }
}
