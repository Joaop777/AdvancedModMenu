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
        let safePlayerPos = input.playerPosition.isFinite ? input.playerPosition : .zero
        let safePlayerRadius = (input.playerRadius.isFinite && input.playerRadius > 0) ? input.playerRadius : 0
        let safeManualMove = input.manualMoveInput.isFinite ? input.manualMoveInput : .zero
        let safeManualAim = input.manualAimDirection.isFinite ? input.manualAimDirection : .zero
        let manualMoveUnit = safeManualMove.normalized()

        let dodge: DodgeDecision
        if settings.autoDodgeEnabled {
            let evaluated = DodgeSystem.evaluate(
                playerPosition: safePlayerPos,
                playerRadius: safePlayerRadius,
                manualInput: safeManualMove,
                threats: input.threats,
                config: settings.dodgeConfig
            )

            // Pequeno respiro orgânico apenas quando a urgência é baixa para evitar padrão frame-a-frame rígido
            if evaluated.isDodging, evaluated.urgency < 0.35 {
                let roll = Double.random(in: 0.0...1.0, using: &rng)
                if roll < 0.14 {
                    let relaxedDir = (manualMoveUnit == .zero)
                        ? evaluated.moveDirection
                        : manualMoveUnit.lerp(to: evaluated.moveDirection, t: 0.35).normalized()
                    dodge = DodgeDecision(
                        isDodging: true,
                        moveDirection: relaxedDir.isFinite ? relaxedDir : evaluated.moveDirection,
                        urgency: evaluated.urgency
                    )
                } else {
                    dodge = evaluated
                }
            } else {
                dodge = evaluated
            }
        } else {
            dodge = DodgeDecision(isDodging: false, moveDirection: manualMoveUnit, urgency: 0)
        }

        let aim: AimSolution?
        if settings.aimAssistEnabled, safeManualAim != .zero {
            let rawAim = AimSystem.assistedAim(
                projectile: input.projectile,
                manualDirection: safeManualAim,
                targets: input.targets,
                config: settings.aimConfig,
                rng: &rng
            )

            // Respiro sutil ocasional para não parecer assistência colada em 100% dos ticks
            if let solution = rawAim {
                let roll = Double.random(in: 0.0...1.0, using: &rng)
                if roll < 0.08 {
                    aim = nil
                } else {
                    aim = solution
                }
            } else {
                aim = nil
            }
        } else {
            aim = nil
        }

        let safeMoveDir = dodge.moveDirection.isFinite ? dodge.moveDirection : manualMoveUnit
        return CombatTickOutput(moveDirection: safeMoveDir, dodgeDecision: dodge, aimSolution: aim)
    }
}
