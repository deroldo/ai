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

Aponte o Claude Code / Cowork para este repositório como diretório de skills
(ou copie/symlink `skills/<nome>` para `~/.claude/skills/` ou
`.claude/skills/` do projeto onde for usar).
