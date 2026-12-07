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
                    strength: 0.35,
                    fovRadians: .pi / 6,
                    maxPredictionTime: 1.0,
                    humanJitterRadians: 0.035
                ),
                dodgeConfig: DodgeConfig(
                    dangerRadius: 95,
                    lookaheadTime: 0.40,
                    dodgeStrength: 0.75,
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
                    maxPredictionTime: 1.5,
                    humanJitterRadians: 0.005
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
