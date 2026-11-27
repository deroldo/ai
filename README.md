# ai

Skills e agentes de IA (Claude Code / Cowork) para o workflow de
desenvolvimento do Deroldo: Rust, centrado no framework
[derust](https://github.com/deroldo/derust) (Axum + Tokio), e Flutter.

## Estrutura

```
skills/
├── derust-scaffold/     # cria o esqueleto inicial de um novo serviço derust
├── derust-sdui-layout/  # telas SDUI com a DSL Rust do derust
├── flutter-architect/   # arquitetura de apps Flutter
├── flutter-layout/      # telas e design system em Flutter
└── ui-screen-craft/     # regras de UI/UX para qualquer stack
docs/superpowers/specs/  # documentos de design das skills
agents/                 # (em construção) subagents para tarefas mais abertas,
                          # como implementação de features em projetos existentes
```

## Skills

- **derust-scaffold** — gera um novo serviço Rust/Axum a partir do zero
  usando o derust: entrevista o usuário sobre arquitetura e features do
  crate, roda `cargo new`/`cargo add`, gera a estrutura de código, Taskfile,
  CI e `.gitignore`, e valida com `task lint && task test && task build`
  antes de entregar.
- **ui-screen-craft** — regras de UI/UX para qualquer stack: tokens,
  componentes, receitas de tela, textos e checklist. É a base das skills de
  layout.
- **derust-sdui-layout** — cria, refatora e revisa telas de apps Flutter
  servidas por SDUI com a DSL Rust do derust. Depende da skill
  `ui-screen-craft`. O harness em `assets/harness/`
  é validado com `cargo test` e `cargo clippy --all-targets -- -D warnings`.
- **flutter-layout** — cria, refatora e revisa telas em Flutter com um kit
  testado (tema, paleta derivada da cor da marca, componentes e 10 receitas
  de tela). Depende da skill
  `ui-screen-craft`.
- **flutter-architect** — padroniza camadas, estado (Riverpod 3), rotas
  (go_router), HTTP (dio), erros e testes, com um app de referência e um
  teste que confere as regras de camada. O app de referência usa o kit da
  `flutter-layout`.

Cada skill Flutter tem um projeto em `assets/harness/`. Depois de mudar uma
delas, rode nele `dart format .`, `flutter analyze` e `flutter test`.

## Como instalar

Rode o instalador interativo na raiz do repo:

```bash
./install-skills.sh
```

Ele descobre automaticamente as skills em `skills/*/SKILL.md`, mostra quais
já estão instaladas (symlink em `~/.claude/skills/`) e deixa escolher quais
instalar ou remover. Como é symlink, qualquer atualização feita aqui no
repo já reflete direto no Claude Code, sem precisar reinstalar.

Outros modos:

```bash
./install-skills.sh --list   # só mostra o status, não instala nada
./install-skills.sh --all    # instala todas sem perguntar
CLAUDE_SKILLS_DIR=/outro/destino ./install-skills.sh   # muda o destino do symlink
```
