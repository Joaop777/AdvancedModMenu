# Como testar sem Mac (grátis)

## Opção A: GitHub Actions (recomendada)

1. Crie uma conta gratuita em github.com e um repositório **público**
   (runners macOS são gratuitos em repositórios públicos; em privados o uso
   é limitado e macOS consome a cota mais rápido).
2. Envie esta pasta para o repositório (pelo site: "Add file → Upload files",
   ou com `git push`). Mantenha a pasta `.github`.
3. Abra a aba **Actions**. O workflow **CI** roda sozinho a cada envio.
4. Três jobs devem ficar verdes:
   - Referência matemática (Python)
   - ModCore - swift test (Linux)
   - ModCore - swift test (macOS)
5. Nos jobs Linux e macOS, o log do `swift test` deve terminar com
   `Executed 27 tests, with 0 failures`. Outro número é sinal de problema.
6. Se algum falhar, abra o job, copie o log de erro e me envie. Eu corrijo.

## Opção B: Linux/Windows local

- **Windows com WSL2** ou Linux: instale o toolchain Swift (swift.org/install)
  e rode `swift test` na raiz do projeto.
- **Docker**: `docker run --rm -v "$PWD":/w -w /w swift:5.10 swift test`

(Comandos padrão, mas não foram executados por mim neste ambiente.)

## O que nenhuma opção sem Mac cobre

SpriteKit e SwiftUI (Etapas 4 e 5) só compilam em macOS. O job macOS do CI
cobrirá compilação e testes automatizados. A **aparência e a fluidez no
iPhone** só podem ser confirmadas por você, no aparelho, após a instalação
(Etapa 7: build do IPA no CI e instalação com ferramenta gratuita de sideload).
