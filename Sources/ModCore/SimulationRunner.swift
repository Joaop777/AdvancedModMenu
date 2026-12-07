import Foundation

public struct SimulationSummary: Equatable, Sendable {
    public let stepsExecuted: Int
    public let finalPlayerPosition: Vec2
    public let finalMoveDirection: Vec2
    public let dodgeStepsCount: Int
    public let aimStepsCount: Int

    public init(
        stepsExecuted: Int,
        finalPlayerPosition: Vec2,
        finalMoveDirection: Vec2,
        dodgeStepsCount: Int,
        aimStepsCount: Int
    ) {
        self.stepsExecuted = stepsExecuted
        self.finalPlayerPosition = finalPlayerPosition
        self.finalMoveDirection = finalMoveDirection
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
        initialPlayerPosition: Vec2 = .zero,
        playerSpeed: Double = 100,
        playerRadius: Double = 15,
        manualMoveInput: Vec2 = .zero,
        manualAimDirection: Vec2 = Vec2(1, 0),
        projectile: ProjectileSpec = ProjectileSpec(position: Vec2(1000, 1000), velocity: .zero, radius: 0),
        targets: [AimTarget] = [],
        threats: [DodgeThreat] = []
    ) -> SimulationSummary {
        engine.settings = menuState.settings
        var currentPosition = initialPlayerPosition
        var lastMoveDirection = manualMoveInput.normalized()

        guard steps > 0 else {
            return SimulationSummary(
                stepsExecuted: 0,
                finalPlayerPosition: currentPosition,
                finalMoveDirection: lastMoveDirection,
                dodgeStepsCount: 0,
                aimStepsCount: 0
            )
        }

        var dodgeCount = 0
        var aimCount = 0

        for _ in 0..<steps {
            let input = CombatTickInput(
                playerPosition: currentPosition,
                playerRadius: playerRadius,
                manualMoveInput: manualMoveInput,
                manualAimDirection: manualAimDirection,
                projectile: projectile,
                targets: targets,
                threats: threats
            )
            let output = engine.step(input: input)
            lastMoveDirection = output.moveDirection
            currentPosition = currentPosition + output.moveDirection * (playerSpeed * deltaTime)
            if output.dodgeDecision.isDodging {
                dodgeCount += 1
            }
            if output.aimSolution != nil {
                aimCount += 1
            }
        }

        return SimulationSummary(
            stepsExecuted: steps,
            finalPlayerPosition: currentPosition,
            finalMoveDirection: lastMoveDirection,
            dodgeStepsCount: dodgeCount,
            aimStepsCount: aimCount
        )
    }
}
