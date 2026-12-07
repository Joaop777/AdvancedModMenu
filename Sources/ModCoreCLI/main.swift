import Foundation
import ModCore

var steps = 20
var seed: UInt64 = 42
var presetKind: ModPresetKind = .subtleHumanized

var index = 1
while index < CommandLine.arguments.count {
    let arg = CommandLine.arguments[index]
    if arg == "--steps", index + 1 < CommandLine.arguments.count, let parsed = Int(CommandLine.arguments[index + 1]), parsed > 0 {
        steps = parsed
        index += 2
    } else if arg == "--seed", index + 1 < CommandLine.arguments.count, let parsed = UInt64(CommandLine.arguments[index + 1]) {
        seed = parsed
        index += 2
    } else if arg == "--preset", index + 1 < CommandLine.arguments.count {
        if CommandLine.arguments[index + 1].lowercased() == "testing" {
            presetKind = .testing
        } else {
            presetKind = .subtleHumanized
        }
        index += 2
    } else {
        index += 1
    }
}

var menuState = ModMenuState()
ModPresets.apply(preset: presetKind, to: &menuState)

let engine = CombatModEngine(seed: seed)
var runner = SimulationRunner(engine: engine)

let threat = DodgeThreat(position: Vec2(45, 0), velocity: Vec2(-220, 0), radius: 12)
let target = AimTarget(position: Vec2(100, 12), velocity: Vec2(0, 0), radius: 14)

let summary = runner.run(
    steps: steps,
    deltaTime: 0.016,
    menuState: menuState,
    initialPlayerPosition: Vec2(0, 0),
    playerSpeed: 120,
    playerRadius: 15,
    manualMoveInput: .zero,
    manualAimDirection: Vec2(1, 0),
    projectile: ProjectileSpec(origin: Vec2(0, 0), speed: 400, maxRange: 500),
    targets: [target],
    threats: [threat]
)

print("Preset: \(presetKind.rawValue) | Seed: \(seed) | Steps: \(summary.stepsExecuted)")
print("FinalPosition: (\(summary.finalPlayerPosition.x), \(summary.finalPlayerPosition.y))")
print("FinalMoveDirection: (\(summary.finalMoveDirection.x), \(summary.finalMoveDirection.y))")
print("DodgeSteps: \(summary.dodgeStepsCount) | AimSteps: \(summary.aimStepsCount)")
