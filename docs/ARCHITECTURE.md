# Arquitetura e riscos conhecidos

## Camadas

| Camada | Depende de | Roda em Linux? | Onde é validada |
|---|---|---|---|
| `ModCore` (lógica pura) | Foundation | Sim | `swift test` no CI (Linux + macOS) |
| `Simulation` (SpriteKit) | ModCore, SpriteKit | **Não** | CI macOS (build + testes no simulador) |
| `MenuUI` (SwiftUI) | ModCore, SwiftUI | **Não** | CI macOS + teste manual no iPhone |
| App iOS | Todas | **Não** | CI macOS (build) + iPhone |

Regra: **`ModCore` nunca importa UIKit, SpriteKit, SwiftUI ou CoreGraphics.**
É isso que permite testar mira e desvio sem Mac.

## Risco 1: SpriteKit/SwiftUI dentro do `Package.swift`

Se `Simulation` e `MenuUI` forem adicionados como targets do mesmo pacote,
`swift build` no job Linux **falha** (SpriteKit não existe lá).

Decisão para a Etapa 4: o app iOS ficará num projeto Xcode **gerado pelo
XcodeGen** (ferramenta gratuita, definida em `project.yml`, roda no runner
macOS), consumindo `ModCore` como pacote local. O `Package.swift` continuará
com apenas `ModCore`, e o job Linux continuará válido.

## Risco 2: sem Mac, não há Xcode local

O projeto Xcode não será versionado à mão. Será gerado no CI a partir de
`project.yml`. Quem não tem Mac nunca precisa abrir o Xcode.

## Risco 3: precisão numérica

`Double` em toda a lógica. Conversão para `CGFloat`/`CGPoint` somente na borda
SpriteKit. Evita erros de arredondamento acumulados na previsão de trajetória.

## Risco 4: determinismo

Toda aleatoriedade usa `SeededGenerator`. Testes de mira e desvio serão
reproduzíveis; nenhuma chamada a `Double.random` sem gerador explícito
dentro de `ModCore`.

## Fora do escopo, por decisão

O app não lê tela, não injeta código e não interage com o Brawl Stars real.
Opera apenas sobre a simulação própria.
