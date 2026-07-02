# Padrões de código (clean architecture derust)

Este arquivo descreve, com o nível de detalhe necessário para gerar código,
convenções de clean architecture com use cases já validadas em serviços Rust
reais em produção. Use-o quando a arquitetura escolhida na entrevista for
**"Clean architecture derust"** (ver `references/architectures.md`).

Este arquivo é **autossuficiente** — tem todos os templates de código
necessários. Não é preciso (nem é para) procurar outros projetos Rust no
disco para gerar o scaffold; isso quebraria a skill em qualquer máquina que
não tenha esses outros projetos.

Estas convenções nasceram de atrito real de produção — a regra geral é:
**se um padrão aqui é puramente mecânico (sempre a mesma forma,
independente do domínio), gere-o como código de fato**. Se depende de
decisão de negócio específica do serviço (nomes de entidade, regras de
validação, quais eventos existem), gere só o esqueleto e deixe o resto para
quem for implementar a feature — mas documente a convenção no `CLAUDE.md` do
projeto de qualquer forma, mesmo quando não há código para gerar ainda
(ex.: um serviço que não emite eventos no dia 1, mas deve saber como
adicionar um worker/consumer se precisar no futuro).

**Índice:** Config → State → AppContext · Modelos e convenção de ID · Enums
Postgres · Formatação SQL · Repository · Use case · Handler · Regra de
fronteira entre camadas · Erros · Autorização das APIs (JWT) ·
Worker/consumer (opcional) · Testes · Checklist de fim de implementação.

## Config → State → AppContext

Três arquivos em `crates/core/src/`, sempre nessa cadeia:

**`config.rs`** — um `AppConfig` com `#[derive(Clone, Deserialize)]`,
deserializado de env vars via `derust::envx::load_app_config`. Sub-configs
(ex.: `DatabaseConfig` do próprio derust, ou structs de config de features
específicas) são campos aninhados — o `envx` usa `__` como separador
(`EVENT_CONFIG__TENANT_CREATED_SNS` → `event_config.tenant_created_sns`).

```rust
use derust::databasex::DatabaseConfig;
use serde::Deserialize;

#[derive(Clone, Deserialize)]
pub struct AppConfig {
    pub port: Option<u16>,
    pub database: DatabaseConfig,
    // demais sub-configs específicas do serviço
}
```

**`state.rs`** — `AppState` (o `S` de `AppContext<S>`). Guarda o `AppConfig`
mais qualquer recurso derivado dele que valha a pena computar uma vez só
(chaves de decodificação JWT, clients, etc.). Tem um `async fn new(env,
secrets_manager_ids)` que chama `load_app_config` e monta os recursos
derivados.

```rust
use crate::config::AppConfig;
use derust::envx::{Environment, load_app_config};

#[derive(Clone)]
pub struct AppState {
    pub app_config: AppConfig,
    // ex.: pub some_decoding_key: DecodingKey,
}

impl AppState {
    pub async fn new(env: Environment, secrets_manager_ids: &[&str]) -> Result<Self, Box<dyn std::error::Error>> {
        let app_config = load_app_config::<AppConfig>(env, None, secrets_manager_ids.to_vec()).await?;
        Ok(Self { app_config /* , recursos derivados */ })
    }
}
```

**`app_context.rs`** — uma função `create_app_context` que monta o
`derust::httpx::AppContext<AppState>`. Se a feature `prometheus` estiver
ativa, configure `denied_metric_tags_by_regex: vec![Regex::new(".+_id$")?]`
para não estourar cardinalidade de métricas com IDs.

```rust
use crate::state::AppState;
use derust::databasex::PostgresDatabase;
use derust::envx::Environment;
use derust::metricx::PrometheusConfig;
use regex::Regex;
use std::error::Error;

pub async fn create_app_context(
    env: Environment,
    app_state: &AppState,
    database: PostgresDatabase,
) -> Result<derust::httpx::AppContext<AppState>, Box<dyn Error>> {
    let application_name = "<nome-do-servico>";

    let prometheus_config = PrometheusConfig {
        denied_metric_tags: vec![],
        denied_metric_tags_by_regex: vec![Regex::new(".+_id$")?],
    };

    derust::httpx::AppContext::new(application_name, env, database.clone(), prometheus_config.clone(), app_state.clone())
}
```

(Se `prometheus` não estiver habilitado, remova o parâmetro
`prometheus_config` — a assinatura de `AppContext::new` muda com as features
ativas. Confira com `cargo doc -p derust` se tiver dúvida.)

## Modelos e convenção de ID

Toda tabela/model segue: chave primária interna `bigserial` (`id: i64`,
nunca exposta na API) + `external_id: uuid` (gerado com `Uuid::now_v7()`,
esse sim exposto na API e usado em filtros/joins entre serviços) +
`created_at`/`updated_at` (`timestamptz`, default `now()`).

```sql
create table <entidades>
(
    id          bigserial   primary key,
    external_id uuid        not null,
    -- colunas de domínio
    created_at  timestamptz not null default now(),
    updated_at  timestamptz not null default now()
);

create unique index unq_<entidades>_by_external_id on <entidades> (external_id);
```

```rust
use chrono::{DateTime, Utc};
use sqlx::FromRow;
use uuid::Uuid;

#[derive(Clone, FromRow)]
pub struct <Entidade> {
    pub id: i64,
    pub external_id: Uuid,
    // colunas de domínio
    pub created_at: DateTime<Utc>,
    pub updated_at: DateTime<Utc>,
}
```

Migrações ficam em `database/migrations/`, numeradas
(`001_outbox_pattern_table.sql`, `002_<entidade>.sql`, ...) e montadas no
Postgres local via `docker-entrypoint-initdb.d` (ver `docker-compose.yml`).

### Enums mapeados para tipos Postgres

`#[serde(rename_all = ...)]` e `#[sqlx(rename_all = ...)]` sempre em
`SCREAMING_SNAKE_CASE`, independente da casing usada no banco — confira o
nome do tipo e os valores na migração antes de escrever o mapeamento:

```rust
#[derive(Serialize, Deserialize, sqlx::Type)]
#[serde(rename_all = "SCREAMING_SNAKE_CASE")]
#[sqlx(type_name = "<nome_do_tipo_no_banco>", rename_all = "SCREAMING_SNAKE_CASE")]
pub enum <Enum> { VarianteA, VarianteB }
```

### Formatação de queries SQL

Raw strings `r#"..."#`, uma cláusula por linha indentada, `.bind()`
encadeado após o `)` de fechamento:

```rust
let query = sqlx::query_as(
    r#"
    select *
    from <tabela>
    where external_id = $1
    "#,
)
.bind(external_id);
```

## Repository

Struct unitário (`pub struct XxxRepository;`) com métodos estáticos
`pub async fn`. Toda query passa por `derust::databasex::Repository`
(`.fetch_one` / `.fetch_optional` / `.fetch_all`), nunca por `sqlx::PgPool`
diretamente.

Assinatura padrão de todo método: `context: &AppContext<AppState>` primeiro,
depois `mut transaction: Option<&mut PostgresTransaction<'_, AppState>>`
(mesmo em métodos que sempre exigem transação — o chamador decide, o
repository não cria uma transação implícita), depois os parâmetros de
domínio, e `tags: &HttpTags` sempre por último.

```rust
use derust::databasex::{PostgresTransaction, Repository};
use derust::httpx::{AppContext, HttpError, HttpTags};

pub struct XxxRepository;

impl XxxRepository {
    pub async fn find_by_external_id(
        context: &AppContext<AppState>,
        mut transaction: Option<&mut PostgresTransaction<'_, AppState>>,
        external_id: Uuid,
        tags: &HttpTags,
    ) -> Result<Option<Xxx>, HttpError> {
        let query = sqlx::query_as("select * from xxx where external_id = $1").bind(external_id);
        transaction.fetch_optional(context, "xxx_find_by_external_id", query, tags).await
    }
}
```

O segundo argumento de `.fetch_*` é sempre uma string curta identificando a
query (usada em métricas/tracing) — siga o padrão `<tabela>_<operação>`.

`repository` deve ser `pub(crate)` dentro de `core` (não `pub`) — ver a
seção "Regra de fronteira entre camadas" abaixo.

## Use case

Um arquivo por use case em `crates/core/src/usecase/<nome_do_usecase>.rs`,
sempre com essa forma:

1. `XxxInput` (o que o use case recebe — já validado/traduzido, nunca o
   `RequestBody` bruto da API)
2. `XxxOutput` (o que ele devolve)
3. `fn validate(input: &XxxInput, tags: &HttpTags) -> Result<(), HttpError>`
   — **sempre existe**, mesmo que seja só `Ok(())`. É onde entram regras de
   negócio que não dá para expressar como validação de campo isolado (ex.:
   "no máximo um telefone pode ser marcado como principal").
4. `pub async fn execute(context: &AppContext<AppState>, input: XxxInput, tags: &HttpTags) -> Result<XxxOutput, HttpError>`
   — chama `validate`, depois orquestra repositories/services, dentro de uma
   transação quando há mais de uma escrita.
5. `#[cfg(test)] mod tests` — unit tests direto contra `validate` (sem DB,
   sem HTTP). Se o use case for pura orquestração sem lógica testável
   isoladamente, ainda assim mantenha `validate` (retornando `Ok(())`) e um
   teste trivial que comprova que compila — não pule esse passo.

```rust
pub struct XxxInput { /* campos já traduzidos do domínio */ }
pub struct XxxOutput { /* o que a API precisa devolver */ }

fn validate(input: &XxxInput, tags: &HttpTags) -> Result<(), HttpError> {
    Ok(())
}

pub async fn execute(
    context: &AppContext<AppState>,
    input: XxxInput,
    tags: &HttpTags,
) -> Result<XxxOutput, HttpError> {
    validate(&input, tags)?;

    let mut trx = context.database().begin_transaction(context, "xxx_usecase", tags).await?;
    // ... chamadas a XxxRepository::... (Some(&mut trx)) ...
    trx.commit_transaction(tags).await?;

    Ok(XxxOutput { /* ... */ })
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn validate_succeeds_with_valid_input() {
        assert!(validate(&/* input válido */, &HttpTags::default()).is_ok());
    }
}
```

Efeitos colaterais assíncronos ligados a uma escrita (publicar evento,
chamar webhook) usam `derust::outboxx` **dentro da mesma transação**, nunca
uma chamada HTTP direta após o commit:

```rust
outboxx::send_to_sns(context, &mut trx.transaction, *external_id, topic_arn, None, &payload, tags).await?;
// ou send_to_http, dependendo do destino
```

## Handler (crates/api)

Um arquivo por endpoint em `crates/api/src/handlers/<nome_do_endpoint>.rs`:

```rust
use crate::error::CustomValidationErrors;
use axum::extract::State;
use derust::StatusCode;
use derust::httpx::{AppContext, HttpError, HttpTags, JsonRequest, JsonResponse};
use serde::{Deserialize, Serialize};
use validator::Validate;
use <crate>_core::state::AppState;
use <crate>_core::usecase::<nome_do_usecase>::{XxxInput, execute};

#[derive(Deserialize, Validate)]
pub struct RequestBody {
    #[validate(length(min = 1, max = 255))]
    pub campo: String,
}

#[derive(Serialize)]
pub struct ResponseBody {
    pub id: Uuid,
}

pub async fn handler(
    State(context): State<AppContext<AppState>>,
    JsonRequest(body): JsonRequest<RequestBody>,
) -> Result<JsonResponse<ResponseBody>, HttpError> {
    let tags = HttpTags::default();

    if let Err(errors) = body.validate() {
        return Err(errors.to_http_error(&tags));
    }

    let output = execute(&context, XxxInput { /* body.campo, ... */ }, &tags).await?;

    Ok(JsonResponse::new(StatusCode::CREATED, ResponseBody { id: output.external_id }, tags))
}
```

Regras fixas: sempre `JsonRequest`/`JsonResponse` de `derust::httpx` (nunca
`axum::extract::Json`), sempre `Validate` + `body.validate()` antes de
chamar o use case, sempre `State(context)` mesmo quando não usado
(`State(_context)`).

## Regra de fronteira entre camadas

`crates/api` só pode falar com `crates/core` através de **use cases**.
Chamar repository ou service diretamente de um handler é proibido — é por
isso que `repository` é `pub(crate)` dentro de `core`. Handlers podem
importar tipos de claims de `core::service::jwt_service` (para tipar
`Extension<Claims>`), mas nunca chamar métodos de decode/encode diretamente.

## Erros

Dois traits idênticos em todo serviço (copie os arquivos de `assets/`, não
reescreva):

- `crates/core/src/error.rs` — trait `CustomError` com `business`,
  `business_data`, `status`, `unexpected`, todos construindo `HttpError`.
- `crates/api/src/error.rs` — trait `CustomValidationErrors` que converte
  `validator::ValidationErrors` em um `HttpError` 400 com corpo
  `{"message", "details", "fields"}`, extraindo recursivamente os códigos de
  erro de cada campo (inclusive campos aninhados/listas via `#[validate(nested)]`).

## Autorização das APIs (JWT)

Autenticação/autorização é sempre JWT assinado com `ES256` via
`protect-axum` + `jsonwebtoken` (nunca HS256 — chave assimétrica para poder
distribuir a chave pública entre serviços sem compartilhar segredo de
assinatura).

**Serviço que só valida token** (a maioria — recebe token emitido por outro
serviço, ex. um serviço de identidade/auth dedicado): guarda só a
`DecodingKey` no `AppState`,
implementa `AuthoritiesClaims` para o struct de claims do "contexto" (ex.
`establishment`, `customer`) mapeando `role`/flags para uma lista de roles:

```rust
use derust::httpx::protect_endpoints_core::AuthoritiesClaims;

#[derive(Serialize, Deserialize, Clone)]
pub struct XxxAccessClaims {
    pub sub: Uuid,
    pub aud: String,
    pub role: Option<String>,
    pub tenant_id: Option<Uuid>,
    pub iat: i64,
    pub exp: i64,
    pub jti: Uuid,
}

impl AuthoritiesClaims for XxxAccessClaims {
    fn roles(&self) -> Vec<String> {
        // mapeia os campos das claims para os nomes de role usados em #[protect_axum::protect]
    }
}
```

**Serviço que emite token** (só o serviço "dono" da identidade): além do
decode, tem `issue_xxx_token_pair` gerando
access+refresh token com `EncodingKey`, `jti: Uuid::now_v7()` por token,
`exp` calculado a partir de um TTL configurável. Refresh tokens têm um
campo `token_type: "refresh"` que é conferido no decode para impedir usar
um refresh token como access token (e vice-versa). Só gere esse código se o
serviço realmente for responsável por emitir credenciais — a maioria dos
serviços novos **não** é, e deve só decodificar tokens emitidos pelo
serviço de identidade.

**Router (`routes.rs`)**: rotas públicas e protegidas em `Router`s
separados, mesclados no final. As protegidas levam duas layers, nessa
ordem: `GrantsLayer::with_extractor(AuthoritiesExtractor::<Claims>::grants_extractor)`
por cima, `AuthoritiesExtractor::<Claims>::new(decoding_key, validation)` por
baixo. `Validation::new(Algorithm::ES256)` com `set_audience(&["<contexto>"])`
para impedir usar um token de outro contexto/serviço no lugar errado. Use
`#[protect_axum::protect(any("ROLE"))]` no handler quando o endpoint exigir
uma role específica além de "autenticado".

```rust
let public_routes = Router::new().route("/xxx/{id}", get(get_xxx::handler));

let protected_routes: Router<AppContext<AppState>> = Router::new()
    .route("/xxx", post(create_xxx::handler))
    .layer(GrantsLayer::with_extractor(AuthoritiesExtractor::<XxxAccessClaims>::grants_extractor))
    .layer(AuthoritiesExtractor::<XxxAccessClaims>::new(decoding_key, validation));

Router::new()
    .merge(public_routes)
    .merge(protected_routes)
    .layer(CorsLayer::new().allow_origin(Any).allow_methods(Any).allow_headers(Any))
```

## Worker/consumer (opcional — `crates/worker`)

Só crie essa crate se o serviço precisar reagir a eventos de outros
serviços via SQS. Um arquivo por evento em
`crates/worker/src/consumer/<evento>_consumer.rs`: desserializa o payload,
chama o use case correspondente em `core` (o consumer é uma camada tão fina
quanto o handler HTTP — nunca contém lógica de negócio):

```rust
pub async fn handle(context: AppContext<AppState>, message: Message) -> Result<(), HttpError> {
    let tags = HttpTags::default();
    let event: XxxEvent = serde_json::from_str(message.body().unwrap_or_default())
        .map_err(|e| HttpError::without_body(StatusCode::BAD_REQUEST, e.to_string(), tags.clone()))?;
    xxx_usecase::execute(&context, XxxInput { /* ... */ }, &tags).await
}
```

O binário do worker (`crates/worker/src/bin/worker/main.rs`) usa
`derust::httpx::start(...)` (não `start_only_api`) passando
`OutboxProcessorResources` e a lista de consumers SQS montada em
`sqs_consumers.rs` — isso liga o processador do outbox e os consumers no
mesmo processo.

## Testes

- **`crates/core`**: testes unitários dentro do próprio arquivo
  (`#[cfg(test)] mod tests`), só lógica pura — sem DB, sem HTTP, sem
  runtime async. Cobrem no mínimo a função `validate` de cada use case.
- **`crates/api`** e **`crates/worker`**: testes de integração em
  `crates/api/tests/<nome>_test.rs`, rodando com `cargo nextest run` (cada
  teste em processo próprio — evita conflito de registrador global do
  Prometheus).

Estrutura de `crates/api/tests/`:

```
tests/
├── common/
│   ├── mod.rs
│   ├── setup.rs           — TestContext (AsyncTestContext), sobe servidor real em porta aleatória
│   ├── assertions.rs      — helpers JSONPath (copie de assets/, é genérico)
│   ├── token_factory.rs   — emite tokens de teste (só se o serviço valida JWT)
│   └── <dominio>_fixture.rs — inserts diretos no banco para preparar estado
└── <endpoint>_test.rs
```

`TestContext` monta `AppState` diretamente em código (sem `.env.test`),
sobe o servidor com `derust::httpx::start_test` + `TcpListener::bind("127.0.0.1:0")`,
guarda o `JoinHandle` e faz `.abort()` no `Drop`.

Regras de asserção (sempre seguir):
- Comparar valores esperados de verdade (`json_path_assert_eq`), não só
  presença/tipo — só use `json_path_is_string`/`is_number` para campos
  genuinamente imprevisíveis (token gerado, timestamp).
- Nunca depender de ordem de array em JSON — use filtro JSONPath
  (`$.items[?(@.field == 'valor')]`) para achar o item certo.
- Sempre incluir o corpo da resposta na mensagem de falha do `assert_eq!`.
- Usar fixtures (inserts diretos via sqlx) para preparar estado, nunca
  chamar a API duas vezes só para montar uma precondição.

## Checklist de fim de implementação

Depois de qualquer mudança, nessa ordem, e sem reportar a tarefa como
concluída até as três passarem:

1. `cargo nextest run` — todos os testes passam
2. `cargo clippy -- -D warnings` — zero warnings
3. `cargo fmt --all -- --check` — sem problemas de formatação
