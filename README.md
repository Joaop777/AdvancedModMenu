# AdvancedModMenu

Núcleo modular em Swift puro (ModCore) com assistência de mira humanizada, evasão reativa de ameaças, estado de menu com modo oculto clicável e simulação determinística validada em CI.

## Módulos principais (Sources/ModCore)

* AimSystem e AimTarget: mira preditiva com suavização, FOV e variação humanizada.
* DodgeSystem: avaliação de ameaças com evasão lateral mantendo o controlo manual.
* CombatModEngine: orquestração determinística por semente (SeededGenerator).
* ModMenuState e ModPresets: estados, perfis (subtleHumanized e testing) e modo oculto clicável.
* FloatingBubbleController: estado visual do balão flutuante, painel e alternância de opções.
* SimulationRunner: simulação contínua com métricas de desvio, mira, direção e posição final.

## Como correr os testes

swift test

A compilação e os testes unitários do ModCore são validados automaticamente em Linux pelo GitHub Actions.
