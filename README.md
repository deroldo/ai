# ai

Skills e agentes de IA (Claude Code / Cowork) para o workflow de
desenvolvimento em Rust do Deroldo, centrados no framework
[derust](https://github.com/deroldo/derust) (Axum + Tokio).

## Estrutura

```
skills/
└── derust-scaffold/   # cria o esqueleto inicial de um novo serviço derust
agents/                 # (em construção) subagents para tarefas mais abertas,
                          # como implementação de features em projetos existentes
```

## Skills

- **derust-scaffold** — gera um novo serviço Rust/Axum a partir do zero
  usando o derust: entrevista o usuário sobre arquitetura e features do
  crate, roda `cargo new`/`cargo add`, gera a estrutura de código, Taskfile,
  CI e `.gitignore`, e valida com `task lint && task test && task build`
  antes de entregar.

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
