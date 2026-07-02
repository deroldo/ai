# Arquiteturas para projetos derust

O `derust` (github.com/deroldo/derust) só decide o "boot" do servidor
Axum/Tokio (`AppContext`, `start()`, middlewares, health-check, métricas).
Ele não impõe como o código de negócio deve ser organizado dentro de `src/`
— isso fica a critério de cada projeto.

Sempre pergunte ao usuário qual estilo prefere antes de gerar a estrutura.
Se ele não souber ou pedir uma recomendação, sugira a opção 1 — é um padrão
já validado em produção. Todo o detalhe necessário para gerá-lo já está
nesta skill (não é preciso ir procurar outros repositórios no disco).

## 1. Clean architecture derust — recomendado

Workspace Cargo com duas ou três crates. Os detalhes de código (repository,
usecase, handler, erros, autorização, testes) estão em
`references/patterns.md` — leia esse arquivo antes de gerar código nesta
opção; ele já tem tudo o que é preciso.

```
<projeto>/
├── Cargo.toml              # [workspace], members = ["crates/*"]
├── crates/
│   ├── core/                # domínio: config, state, app_context, models,
│   │   └── src/               repositories, services, use cases, error.rs
│   ├── api/                  # camada HTTP: handlers, routes, bin/api/main.rs
│   │   ├── src/
│   │   └── tests/             # testes de integração (TestContext + nextest)
│   └── worker/               # OPCIONAL — só se o serviço consome eventos
│       ├── src/                 via SQS (consumers + bin/worker/main.rs)
│       └── tests/
└── database/migrations/     # SQL numerado (001_..., 002_...)
```

**Quando usar:** é o padrão default para qualquer serviço HTTP novo desse
ecossistema — mantém consistência entre serviços, facilita revisar PRs (todo
serviço tem a mesma forma) e já resolve de fábrica separação de camadas,
testabilidade e autorização.

**Regra de fronteira:** `crates/api` só fala com `crates/core` através de
use cases — nunca chama repository ou service diretamente. Ver
`references/patterns.md`.

## 2. Alternativas mais simples (para protótipos / serviços minúsculos)

Para um serviço muito pequeno (1-2 endpoints, sem expectativa de crescer),
o overhead de duas crates pode não compensar. Ofereça essas alternativas
apenas se o usuário deixar claro que quer algo mais simples que o padrão 1,
ou se for explicitamente um protótipo descartável — não é o caminho default.

### 2a. Por camada técnica (crate única)

```
src/
├── main.rs
├── state.rs
├── errors.rs
├── handlers/<recurso>.rs
├── services/<recurso>.rs
└── repositories/<recurso>.rs   # só se usar postgres
```

### 2b. Por feature / vertical slice (crate única)

```
src/
├── main.rs
├── state.rs
├── shared/{errors.rs, middleware.rs}
└── <feature>/{mod.rs, handler.rs, service.rs, repository.rs, model.rs}
```

Cada `<feature>/mod.rs` expõe `pub fn router() -> Router<AppContext<AppState>>`,
e `main.rs` faz `.nest("/<feature>", feature::router())`.

Se o usuário optar por 2a ou 2b, ainda vale reaproveitar de
`references/patterns.md` as convenções que não dependem de crates
separadas: convenção de model (id/external_id/timestamps), formatação de
SQL, erros (`CustomError`/`CustomValidationErrors`), padrão de autorização
JWT e regras de teste — só a divisão física em `crates/core` + `crates/api`
que muda.

## Wiring comum a qualquer arquitetura

Independente do estilo escolhido, o `main.rs`/`bin/api/main.rs` sempre segue
o mesmo formato determinado pelo derust: `tracex::init()` para
logging/trace, `Environment::detect()`, `AppState::new(...)` /
`AppContext::new(...)` (parâmetros extras dependem das features
habilitadas), montagem do `Router`, e `start(...)` ou `start_only_api(...)`.
As rotas de health-check (`GET /health`) e métricas (`GET /metrics`, se
`prometheus`) são automáticas — nunca as declare manualmente.
