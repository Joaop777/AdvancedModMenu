import Foundation

public struct SimulationSummary: Equatable, Sendable {
    public let stepsExecuted: Int
    public let finalPlayerPosition: Vec2
    public let dodgeStepsCount: Int
    public let aimStepsCount: Int

    public init(
        stepsExecuted: Int,
        finalPlayerPosition: Vec2,
        dodgeStepsCount: Int,
        aimStepsCount: Int
    ) {
        self.stepsExecuted = stepsExecuted
        self.finalPlayerPosition = finalPlayerPosition
        self.dodgeStepsCount = dodgeStepsCount
        self.aimStepsCount = aimStepsCount
    }
}

public struct SimulationRunner: Sendable {
    public var engine: CombatModEngine

    public init(engine: CombatModEngine) {
        self.engine = engine
    }

    public mutating func run(
        steps: Int,
        deltaTime: Double,
        menuState: ModMenuState,
        manualMoveInput: Vec2 = .zero,
        projectiles: [Projectile] = [],
        targets: [AimTarget] = [],
        aimOrigin: Vec2 = .zero,
        currentAimDirection: Vec2 = Vec2(1, 0)
    ) -> SimulationSummary {
        guard steps > 0 else {
            return SimulationSummary(
                stepsExecuted: 0,
                finalPlayerPosition: engine.playerPosition,
                dodgeStepsCount: 0,
                aimStepsCount: 0
            )
        }

        var dodgeCount = 0
        var aimCount = 0

        for _ in 0..<steps {
            let result = engine.step(
                deltaTime: deltaTime,
                manualMoveInput: manualMoveInput,
                projectiles: projectiles,
                targets: targets,
                aimOrigin: aimOrigin,
                currentAimDirection: currentAimDirection,
                settings: menuState.settings
            )
            if result.dodgeApplied {
                dodgeCount += 1
            }
            if result.aimApplied {
                aimCount += 1
            }
        }

        return SimulationSummary(
            stepsExecuted: steps,
            finalPlayerPosition: engine.playerPosition,
            dodgeStepsCount: dodgeCount,
            aimStepsCount: aimCount
        )
    }
}
