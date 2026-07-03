---
name: derust-scaffold
description: Cria o scaffold (esqueleto inicial) de um novo serviço Rust em cima do framework derust (Axum + Tokio, github.com/deroldo/derust) do usuário, seguindo um padrão de clean architecture com use cases já validado em produção. Todo o código de referência necessário já está embutido nesta skill (references/ e assets/) — não é preciso e não se deve procurar outros projetos Rust no disco para gerar o scaffold. Use sempre que o usuário pedir para começar/criar/iniciar um novo projeto ou serviço Rust, um "novo serviço com derust", uma API em Axum, ou mencionar "cargo new" no contexto de um serviço HTTP em Rust — mesmo que não cite "derust" ou "scaffold" explicitamente. Não use para adicionar uma feature a um projeto derust já existente (isso é trabalho de implementação, não de scaffold).
---

# derust-scaffold

Gera a estrutura inicial de um novo serviço HTTP em Rust usando
[derust](https://github.com/deroldo/derust), o crate do próprio usuário que
faz o bootstrap de um servidor Axum + Tokio (contexto de app, middlewares,
health-check, métricas, etc.).

O objetivo desta skill é sempre produzir um projeto que compila, com
`task lint` e `task test` passando, seguindo um padrão de arquitetura
consistente — pronto para começar a adicionar features sem retrabalho de
arquitetura depois.

**Esta skill é auto-contida.** Todo o padrão de código (model, repository,
use case, handler, erros, autorização, testes) já está descrito com
templates prontos em `references/patterns.md`, e o boilerplate de projeto
(Taskfile, CI, docker-compose, etc.) já está em `assets/`. Não leia nem
explore outros projetos/repositórios no disco (nem mesmo se o usuário tiver
outros serviços Rust no computador) para "confirmar" ou re-derivar esses
padrões — isso tornaria a skill dependente de arquivos que não existem em
outras máquinas. Se algo parecer ambíguo, siga o que está documentado aqui
ou pergunte ao usuário; não vá procurar exemplos fora da skill.

**Limite de escopo — leia isto com atenção.** Esta skill entrega só
esqueleto e wiring: estrutura de crates, config/state/app_context, erros,
autorização (se pedida), boilerplate de projeto, e o `CLAUDE.md` com o
padrão de código documentado (model/repository/usecase/handler). Ela
**não gera nenhum model, repository, usecase ou handler de negócio** —
nem um "de exemplo". O motivo: código de exemplo tende a ficar esquecido
no projeto (ninguém lembra de remover), enquanto um padrão bem documentado
no `CLAUDE.md` cumpre o mesmo papel de guiar a primeira feature real sem
deixar lixo. Quando a primeira feature de verdade for implementada (em uma
tarefa separada, não durante o scaffold), quem for fazer isso — humano ou
Claude — segue o padrão documentado no `CLAUDE.md` do projeto.

Consequência prática: o serviço gerado compila e passa em `task
lint`/`task test`/`task build` só com a rota de health-check automática do
derust (e um teste de integração batendo nela) — não porque tem uma
feature de mentira, mas porque não precisa de mais nada para provar que o
wiring está correto.

Esta skill **nunca** implementa as features reais do serviço, mesmo que o
diretório de destino já tenha um `CLAUDE.md`, `README`, backlog, ou
qualquer outra documentação descrevendo o que o serviço deve fazer de
verdade. Se você notar esse tipo de documentação ao explorar o diretório de
destino:
- **não** leia esses documentos em busca de "quais features implementar" —
  isso não é scaffold, é implementação, e é explicitamente fora do escopo
  desta skill (ver a descrição no frontmatter).
- gere o esqueleto normalmente e, ao final (seção "7. Entrega"), avise o
  usuário que notou documentação de features reais e pergunte se ele quer
  abrir uma nova conversa/tarefa para implementá-las — não comece a
  implementar sozinho na mesma execução do scaffold.

Isso vale mesmo que a descrição da skill pareça convidar a "ver o que falta
fazer" — o objetivo aqui é só destravar um projeto novo com a arquitetura
certa, não entregar o serviço pronto.

Esta skill tem dois arquivos de referência, leia ambos antes de gerar
qualquer código:

- `references/architectures.md` — como decidir a divisão em crates
  (workspace clean-arch vs. alternativas simples para protótipos).
- `references/patterns.md` — as convenções concretas (model, repository,
  use case, handler, erros, autorização JWT, testes) extraídas dos serviços
  reais do usuário. É o arquivo mais importante — a maior parte do valor
  desta skill está em replicar essas convenções corretamente.

## 1. Entrevista

Antes de gerar qualquer arquivo, confirme com o usuário (pode usar
AskUserQuestion se disponível; se as respostas já estiverem claras na
conversa, não repita a pergunta):

1. **Nome do serviço** — usado nos nomes das crates (`<nome>-core`,
   `<nome>-api`, `<nome>-worker`), no `application_name` do `AppContext`, e
   no diretório do projeto.
2. **Arquitetura** — leia `references/architectures.md`. Recomende a opção
   1 (clean architecture derust / workspace com `crates/core` + `crates/api`)
   como default; só use as alternativas simples se o usuário pedir algo
   mais leve explicitamente ou o serviço for claramente um protótipo
   descartável.
3. **Este serviço precisa de `crates/worker`?** — só se ele for consumir
   eventos de outros serviços via SQS (padrão descrito em
   `references/patterns.md`, seção "Worker/consumer"). A maioria dos
   serviços novos não precisa disso no dia 1; se a resposta for "talvez no
   futuro", não crie a crate agora, mas documente o padrão no `CLAUDE.md`
   (o template já tem essa seção).
4. **Features do derust necessárias** — mapeie para as features do crate:
   - Banco de dados Postgres → feature `postgres` (praticamente sempre sim,
     dado o padrão de repository)
   - Padrão outbox (eventos transacionais) → feature `outbox` (exige
     `postgres`; copie `assets/outbox-migration.sql` como
     `database/migrations/001_outbox_pattern_table.sql`)
   - AWS (SQS/SNS/Secrets Manager) → feature `aws`
   - Config vinda do AWS Secrets Manager → feature `env_from_secrets_manager`
     (padrão real, mas não gerado como código por esta skill — documente no
     `CLAUDE.md` se o usuário quiser usar; ver `references/patterns.md`)
   - Métricas → `statsd` ou `prometheus` (mutuamente exclusivas, ou
     nenhuma; `prometheus` é o que aparece nos serviços de referência)
   - Feature flags → feature `growthbook`
   - Cliente HTTP de saída (chamar outros serviços) → feature `http_client`

   `http_server` (que já traz `env` e `tracex`) é sempre a base, não
   pergunte sobre ela.
5. **Autorização** — este serviço só **valida** tokens JWT emitidos por
   outro serviço (o caso comum), ou ele também **emite** tokens (só se for
   o próprio serviço de identidade/auth do usuário)? Isso muda qual
   variante do `jwt_service` gerar — ver `references/patterns.md`, seção
   "Autorização das APIs". Se o serviço não precisa de autenticação
   nenhuma, pule essa parte (nem toda rota precisa ser protegida — modele
   como o usuário pedir).
6. **Estilo de `rustfmt`** — usar `assets/rustfmt.toml` (`max_width = 160`,
   `fn_params_layout = "Vertical"`) ou manter o default do `cargo fmt`? Não
   é um padrão 100% consolidado entre os serviços do usuário, então vale
   perguntar em vez de assumir.
7. **Diretório de destino** — onde criar o projeto. Se o diretório já
   existir e já tiver conteúdo (código, `CLAUDE.md`, docs de feature,
   etc.), pare e confirme com o usuário: ele quer só adicionar a estrutura
   de scaffold que ainda falta (ex.: começou a escrever um `CLAUDE.md` com
   os requisitos mas ainda não gerou o projeto Rust), ou é outra coisa? Não
   assuma que documentação de feature ali significa "implemente isso
   agora" — ver "Limite de escopo" acima.

Não avance para a geração de arquivos com premissas assumidas em silêncio.

## 2. Criar o workspace e resolver dependências

Use `cargo` diretamente para resolver as versões mais recentes — não copie
versões fixas de exemplos antigos, elas ficam desatualizadas rápido.

```bash
mkdir -p <projeto>/crates
cd <projeto>

# workspace root: crie manualmente o Cargo.toml com [workspace],
# members = ["crates/*"], e [workspace.package] (version, edition = "2024",
# authors). [workspace.dependencies] vem depois, quando as versões forem
# resolvidas pelo cargo add abaixo.

cargo new --lib crates/core
cargo new --lib crates/api
# crates/worker (só se decidido na entrevista):
cargo new --lib crates/worker
```

O binário de `api` (e de `worker`, se existir) não fica em `src/main.rs`
padrão — segue o padrão real: `crates/api/src/bin/api/main.rs` com um
`[[bin]]` explícito no `Cargo.toml` da crate (`name = "<nome-do-servico>"`,
`path = "src/bin/api/main.rs"`). Crie o diretório e o arquivo manualmente,
adicione o `[[bin]]`, e delete o `src/lib.rs` vazio only se `api` realmente
não expuser nada como lib (normalmente expõe `routes.rs` e `error.rs`, então
mantenha o `lib.rs` com os `pub mod`).

Resolva as dependências com `cargo add` a partir de cada crate (isso grava
a versão mais nova compatível — não sobrescreva à mão depois):

```bash
# crates/core
cd crates/core
cargo add derust --features <features-escolhidas>
cargo add serde --features derive
cargo add serde_json
cargo add uuid --features v7,serde
cargo add chrono --features serde
cargo add regex
# se postgres:
cargo add sqlx --features chrono,uuid,postgres,runtime-tokio
# se autorização (validar e/ou emitir JWT):
cargo add jsonwebtoken --features rust_crypto

cd ../api
cargo add axum --features macros,tokio
cargo add tokio --features full
cargo add tower-http --features cors
cargo add derust --features <features-escolhidas>
cargo add serde --features derive
cargo add serde_json
cargo add uuid --features v7,serde
cargo add validator --features derive
# se autorização:
cargo add protect-axum
cargo add --path ../core   # dependência interna para <nome>-core

# dev-dependencies de crates/api (testes de integração):
cargo add --dev reqwest --features json
cargo add --dev tokio
cargo add --dev serde_json
cargo add --dev test-context
cargo add --dev jsonpath_lib
cargo add --dev sqlx
# se autorização:
cargo add --dev jsonwebtoken
# start_test como dev-dependency separado, para não habilitar em produção:
cargo add --dev derust --features start_test
```

Depois de resolvido, considere consolidar as dependências repetidas entre
`core` e `api` em `[workspace.dependencies]` no `Cargo.toml` raiz (como nos
serviços de referência) — não é obrigatório, mas evita divergência de
versão entre as crates ao longo do tempo. Se fizer isso, troque cada
dependência nos `Cargo.toml` das crates para `<nome> = { workspace = true }`.

## 3. Gerar o wiring seguindo `references/patterns.md`

Lembre-se do "Limite de escopo" acima: nada de model, repository, usecase
ou handler de negócio aqui — só a fundação que todo serviço precisa,
independente de qual feature for implementada primeiro. Para cada bloco
abaixo, o arquivo correspondente em `references/patterns.md` tem o template
exato — siga-o à risca, é código mecânico e já testado em produção, não há
motivo para reinventar a forma:

- `crates/core/src/{config.rs, state.rs, app_context.rs}` — cadeia
  Config → State → AppContext.
- `crates/core/src/error.rs` — copie **verbatim** de `assets/core-error.rs`.
- `crates/api/src/error.rs` — copie **verbatim** de `assets/api-error.rs`
  (requer a dependência `validator`).
- `crates/core/src/lib.rs` — declara só `pub mod config;`, `pub mod
  state;`, `pub mod app_context;`, `pub mod error;`. **Não** declare
  `mod model;`/`mod repository;`/`mod usecase;` ainda — esses módulos só
  passam a existir quando a primeira feature real for implementada (fora
  desta skill). Deixe isso documentado no `CLAUDE.md` (seção "Padrão de
  código para novas features" do template) em vez de criar pastas vazias.
- `crates/api/src/lib.rs` — declara só `pub mod error;`, `pub mod routes;`.
  Mesma lógica: `mod handlers;` só quando a primeira feature existir.
- `crates/api/src/routes.rs` — monta o `Router` só com o que já existe
  (CORS layer, e o split público/protegido com `GrantsLayer`/
  `AuthoritiesExtractor` se autorização foi pedida — mesmo sem nenhuma
  rota protegida ainda, essa camada pode ficar montada em cima de um
  `Router::new()` vazio, é válida e prova que a autorização compila). Não
  invente uma rota só para ter algo dentro do layer.
- `crates/api/src/bin/api/main.rs` — `tracex::init()`,
  `Environment::detect()`, `AppState::new(...)`, `PostgresDatabase` (se
  `postgres`), `create_app_context(...)`, `Routes::routes(...)`,
  `start_only_api(...)` (ou `start(...)` se houver `crates/worker`/outbox
  processor rodando no mesmo binário — confirme com `cargo doc -p derust`
  qual função usar para a combinação de features escolhida).
- Se autorização foi pedida: struct de claims + `AuthoritiesClaims` (e, só
  se o serviço **emite** tokens, `issue_*_token_pair`) — seção
  "Autorização das APIs" de `references/patterns.md`. Isso é wiring de
  infraestrutura (decodificar/emitir token), não uma feature de negócio,
  então gera normalmente mesmo sem nenhuma rota protegida ainda.
- Se `crates/worker` foi decidido: monte só `sqs_consumers.rs` (pode
  retornar uma lista vazia de consumers por enquanto) e
  `bin/worker/main.rs` — o primeiro consumer real vem junto com a
  primeira feature que precisar dele. Documente o padrão de
  `consumer/<evento>_consumer.rs` no `CLAUDE.md` em vez de criar um agora.
- Testes: `crates/api/tests/common/{setup.rs, assertions.rs}` +
  (se autorização) `token_factory.rs`, e **um** teste de integração que só
  bate em `GET /health` (a rota automática do derust) para provar que o
  servidor sobe, conecta no banco (se `postgres`) e decodifica a chave JWT
  (se autorização) de ponta a ponta — isso não é uma feature de negócio,
  é um smoke test do próprio scaffold. Copie `assets/api-assertions.rs`
  verbatim para `assertions.rs` (é 100% genérico); `setup.rs` precisa ser
  escrito à mão porque referencia tipos específicos do projeto (`AppState`,
  `AppConfig`, `Routes`), mas siga o template da seção "Testes" de
  `references/patterns.md`.
- Regra de fronteira: quando `repository` existir (na primeira feature),
  deve ser `pub(crate)` em `core/src/lib.rs` (não `pub`) — handlers não
  podem importar repositories diretamente. Documente essa regra no
  `CLAUDE.md` desde já, mesmo sem nenhum repository ainda.

Nunca declare `GET /health` ou `GET /metrics` manualmente — são automáticos
do derust.

## 4. Copiar boilerplate de projeto

Copie de `assets/` para a raiz do novo projeto, substituindo os
placeholders (`{{API_BIN}}`, `{{WORKER_BIN}}`, `{{RUST_CHANNEL}}`,
`{{CARGO_NEXTEST_VERSION}}`, `{{CARGO_WATCH_VERSION}}`) pelos valores reais
— para as versões de toolchain/ferramentas, use as mais recentes estáveis
disponíveis no momento do scaffold (não hardcode as que aparecem nos
serviços de referência, ficam desatualizadas):

- `assets/Taskfile.yml` → `Taskfile.yml` (remova a task `run:worker` se não
  houver `crates/worker`)
- `assets/rust-toolchain` → `rust-toolchain`
- `assets/rust_cleaner.sh` → `rust_cleaner.sh`
- `assets/docker-compose.yml` → `docker-compose.yml`
- `assets/gitignore` → `.gitignore` (funda com o que o `cargo new` já criou)
- `assets/ci.yml` → `.github/workflows/ci.yml`
- `assets/rustfmt.toml` → `rustfmt.toml` **só se** o usuário escolheu esse
  estilo na entrevista (passo 6) — senão não copie, deixe o default do
  `cargo fmt`.
- `assets/CLAUDE.md.template` → `CLAUDE.md`, preenchendo todas as seções
  marcadas com comentário `<!-- Preencher ... -->` com as escolhas reais da
  entrevista (arquitetura, worker sim/não, autorização sim/não/emite,
  features do derust ativas). Isso é obrigatório mesmo para decisões que
  não viraram código nesta rodada (ex.: "AWS Secrets Manager" ou "worker" se
  o usuário disse "talvez no futuro") — o objetivo é que quem abrir o
  projeto depois (humano ou Claude) saiba qual convenção seguir sem
  precisar perguntar de novo. O template já inclui uma seção "Padrão de
  código para novas features" com os esqueletos de model/repository/
  usecase/handler — é essa seção que substitui o código de exemplo que
  esta skill não gera mais; não a remova nem a resuma. **Se já existir um
  `CLAUDE.md` no destino**, não sobrescreva sem mais — funda o conteúdo do
  template (comandos, arquitetura, convenções) com o que já estava escrito
  lá (ex.: descrição do produto, lista de features desejadas), preservando
  as duas partes. Preservar essas seções pré-existentes não significa
  implementá-las agora.
- Se `outbox` está ativo: `assets/outbox-migration.sql` →
  `database/migrations/001_outbox_pattern_table.sql`.

## 5. Sanity check

Antes de entregar, rode (via bash, no diretório do projeto):

```bash
task setup   # se cargo-nextest/cargo-watch ainda não estiverem instalados
task lint
task test    # sobe o docker-compose (Postgres) via task, se houver
task build
```

Corrija qualquer erro de compilação, `clippy` ou teste antes de considerar o
scaffold pronto — nunca entregue um projeto que não compila. Se `task` não
estiver disponível no ambiente, rode os comandos `cargo`/`docker-compose`
equivalentes diretamente (ver `assets/Taskfile.yml` para o mapeamento).

## 6. Git

Se o diretório do projeto ainda não é um repositório git e o usuário não
disse o contrário, rode `git init`, `git add -A` e um commit inicial (ex.:
`chore: scaffold inicial do projeto com derust`). Não faça push nem crie
remoto sem o usuário pedir explicitamente.

## 7. Entrega

Resuma para o usuário, em poucas linhas: nome do serviço, caminho, crates
geradas, features do derust habilitadas, se tem autorização (e se
valida/emite), se tem worker, e os comandos (`task run`, `task test`) para
continuar. Aponte explicitamente o que ficou só documentado no `CLAUDE.md`
(não gerado como código) para o usuário saber que precisa implementar na
hora que for usar. Se o diretório de destino já tinha documentação de
features reais (ver "Limite de escopo"), avise que você viu essa
documentação, não implementou nada a partir dela, e pergunte se o usuário
quer seguir para implementação agora (em outra tarefa/skill) ou depois. Não
repita o conteúdo dos arquivos gerados no chat — o usuário pode abri-los
diretamente.
