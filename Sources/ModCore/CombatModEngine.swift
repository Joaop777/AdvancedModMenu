import Foundation

public struct ModSettings: Equatable, Hashable, Codable, Sendable {
    public var aimAssistEnabled: Bool
    public var autoDodgeEnabled: Bool
    public var aimConfig: AimAssistConfig
    public var dodgeConfig: DodgeConfig

    public init(
        aimAssistEnabled: Bool = true,
        autoDodgeEnabled: Bool = true,
        aimConfig: AimAssistConfig = AimAssistConfig(),
        dodgeConfig: DodgeConfig = DodgeConfig()
    ) {
        self.aimAssistEnabled = aimAssistEnabled
        self.autoDodgeEnabled = autoDodgeEnabled
        self.aimConfig = aimConfig
        self.dodgeConfig = dodgeConfig
    }
}

public struct CombatTickInput: Equatable, Sendable {
    public var playerPosition: Vec2
    public var playerRadius: Double
    public var manualMoveInput: Vec2
    public var manualAimDirection: Vec2
    public var projectile: ProjectileSpec
    public var targets: [AimTarget]
    public var threats: [DodgeThreat]

    public init(
        playerPosition: Vec2,
        playerRadius: Double = 15,
        manualMoveInput: Vec2 = .zero,
        manualAimDirection: Vec2 = Vec2(1, 0),
        projectile: ProjectileSpec,
        targets: [AimTarget] = [],
        threats: [DodgeThreat] = []
    ) {
        self.playerPosition = playerPosition
        self.playerRadius = Swift.max(0, playerRadius)
        self.manualMoveInput = manualMoveInput
        self.manualAimDirection = manualAimDirection
        self.projectile = projectile
        self.targets = targets
        self.threats = threats
    }
}

public struct CombatTickOutput: Equatable, Sendable {
    public let moveDirection: Vec2
    public let dodgeDecision: DodgeDecision
    public let aimSolution: AimSolution?

    public init(moveDirection: Vec2, dodgeDecision: DodgeDecision, aimSolution: AimSolution?) {
        self.moveDirection = moveDirection
        self.dodgeDecision = dodgeDecision
        self.aimSolution = aimSolution
    }
}

public struct CombatModEngine: Sendable {
    public var settings: ModSettings
    public var rng: SeededGenerator

    public init(settings: ModSettings = ModSettings(), seed: UInt64 = 1) {
        self.settings = settings
        self.rng = SeededGenerator(seed: seed)
    }

    public mutating func step(input: CombatTickInput) -> CombatTickOutput {
        let dodge: DodgeDecision
        if settings.autoDodgeEnabled {
            dodge = DodgeSystem.evaluate(
                playerPosition: input.playerPosition,
                playerRadius: input.playerRadius,
                manualInput: input.manualMoveInput,
                threats: input.threats,
                config: settings.dodgeConfig
            )
        } else {
            dodge = DodgeDecision(isDodging: false, moveDirection: input.manualMoveInput.normalized(), urgency: 0)
        }

        let aim: AimSolution?
        if settings.aimAssistEnabled {
            aim = AimSystem.assistedAim(
                projectile: input.projectile,
                manualDirection: input.manualAimDirection,
                targets: input.targets,
                config: settings.aimConfig,
                rng: &rng
            )
        } else {
            aim = nil
        }

        return CombatTickOutput(moveDirection: dodge.moveDirection, dodgeDecision: dodge, aimSolution: aim)
    }
}
