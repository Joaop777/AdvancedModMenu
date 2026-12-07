# ADVANCED MOD MENU (simulador independente para iOS)

Aplicativo **autocontido**: arena, brawlers, inimigos e projéteis próprios, com
arte original. **Não lê a tela, não injeta código e não interage com o
Brawl Stars real.** A mira automática e o desvio automático operam apenas sobre
as entidades da simulação.

## Estado atual: Etapa 1 de 7 (27 testes, aguardando validação do CI)

| Etapa | Conteúdo | Código escrito | Testado onde? |
|---|---|---|---|
| 1 | Projeto base, `Vec2`, `MathUtil`, `SeededGenerator` | Sim | Valores esperados conferidos em Python (rodado). **`swift test` ainda não rodou** |
| 2 | `AimSystem` | Não | - |
| 3 | `DodgeSystem` | Não | - |
| 4 | Cena SpriteKit | Não | - |
| 5 | Mod Menu (SwiftUI) | Não | - |
| 6 | Desempenho e estabilidade | Não | - |
| 7 | Documentação, build e instalação | Não | - |

**Importante:** o ambiente em que este código foi escrito não tem Swift nem Mac.
Por isso, "pronto" aqui significa "escrito e revisado". Só passa a ser "validado"
quando o CI (veja `docs/TESTING_WITHOUT_MAC.md`) ficar verde.

## Estrutura

```
Package.swift
Sources/ModCore/          # lógica pura (sem UIKit/SpriteKit)
  Vec2.swift              # vetor 2D
  MathUtil.swift          # clamp, wrapAngle, raiz quadrática estável
  SeededGenerator.swift   # RNG determinístico (SplitMix64)
Tests/ModCoreTests/       # XCTest
tools/reference_check.py  # referência independente em Python
.github/workflows/ci.yml  # testes grátis em Linux e macOS
docs/TESTING_WITHOUT_MAC.md
docs/ARCHITECTURE.md
```

## Decisões da Etapa 1

- **`Double` em vez de `CGFloat`**: a lógica não depende de CoreGraphics, então
  roda em Linux. A conversão para `CGPoint` fica só na camada SpriteKit.
- **Solução quadrática estável**: base da interceptação da mira (Etapa 2).
- **RNG com semente**: simulações e testes reproduzíveis.
- **Swift tools 5.9, iOS 16+**: ampla compatibilidade, sem exigir Xcode muito novo.
