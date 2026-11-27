# Receitas na DSL

Blocos e porquês de cada receita: `ui-screen-craft/references/screen-recipes.md`. Aqui, a montagem com o kit. Código completo, compilado e validado: `assets/example_screens.rs` (função entre parênteses).

## 1. Lista com abas de visão, status mapeado e 4 estados (`list_screen`)

```rust
let list = AsyncKeys::new("bookings");                       // bookingsItems/Loading/Failed
let url = Expr::text(format!("{base}/bookings?status=")) + StatePath::key("view");
let load = list.load(url.clone(), "items");
let refresh = list.refresh(url, "items");                    // ao voltar do detalhe
Screen::new("Minhas reservas")
    .state(list.declare(StateBlock::new().with("view", "upcoming")))
    .on_init([load.clone()])
    .children([
        filter_chips("view", &[("upcoming", "Próximas"), ("past", "Anteriores")], Some(load.clone())),
        list.states(
            skeleton_cards(3),
            state_view(StateKind::Error, "Não foi possível carregar", Some(".."), Some(("Tentar de novo", load.clone()))),
            empty_por_aba,   // um state_view por aba, visible pela chave "view"
            Widget::from(list_view().shrink_wrap(true).physics(ScrollPhysics::Never)
                .template(ItemTemplate::new(list.items_path()).item_as("booking"), |vars| item(&vars))),
        ),
    ])
```
Item = `app_card` tocável (`navigate()..params(id).on_result(refresh).on_cancel(refresh)`): linha 1 `icon_avatar` · título (`txt` TitleSmall, 2 linhas) + "com …" `muted` · `status_chip_for(vars.item_field("status"), BOOKING_STATUSES)`; linha 2 `meta_row` à esquerda · `money` à direita. Texto do servidor já formatado (`vars.item_field("price")`). O "?" do status fica no detalhe (dois alvos num cartão tocável confundem).

## 2. Detalhe com ação destrutiva (`detail_screen`)

Cabeçalho (`avatar` 56 + `txt` TitleLarge + `status_chip` + `status_help`) → `section(section_header(..), [app_card(meta_rows)])` → `summary_block`. `Screen::bottom_bar(bottom_action_bar(primária, Some(Outline "Cancelar" → confirm_destructive(..)), None))`. A requisição de cancelar faz `feedback(Success, "Agendamento cancelado")` + `pop`.

## 3. Formulário com envio e erro por campo (`signup_screen`)

```rust
// estado: um valor e um "<campo>Error" por campo, mais submitting, formError e showPassword
let is_422 = Expr::from(StatePath::response().field("statusCode")).eq_(422);
let submit = NetworkRequest::new(format!("{base}/signup")).method(Method::Post).request_key("signup")
    .body(Data::object(fields.map(|f| (f, Data::from(StatePath::key(f))))))
    .on_start(/* submitting = true; limpa erros */)
    .on_success(/* feedback(Success, "Conta criada") + navigate PushReplacementNamed */)
    .on_error(/* 422: <campo>Error = response.body.errors.<campo> + formError "Revise os campos destacados."
                 senão: formError "Não foi possível criar a conta. Confira a conexão…" (cada um com .condition) */)
    .on_finally(Action::from(set_state("submitting", false)));
Screen::new("Criar conta").state(state).children([
    muted(apoio), banner(Tone::Error, StatePath::key("formError"), None) /* visible se não vazio */,
    column().spacing(space::LG).children([field("name", "Nome completo").icon("person_outline").error_key("nameError").into(), ..,
        field("password", "Senha").reveal_toggle("showPassword").help("Mínimo de 8 caracteres").error_key("passwordError").into()]),
    form_actions(app_button("Criar conta", submit).loading("submitting", "Criando conta…").enabled_when(obrigatórios),
                 Some(app_button("Já tenho conta", ..).variant(Variant::Ghost).into())),
])
```
Até 5 campos: sem `group_label`. Mais de 5, ou grupos de sentido distinto: `section(group_label(..), [..])`. Botão no corpo (a barra fixa fica atrás do teclado).
Editando: `skeleton_form(n)` enquanto carrega (via `AsyncKeys` ou `remote_section`).

## 4. Etapa de fluxo (`step_screen`)

`step_progress(1, 3, "Serviço")` → pergunta (`txt` HeadlineSmall + `muted`) → opções `app_card(..).selected(Expr::from(StatePath::key("choice")).eq_(Expr::text(id))).on_tap(set_state("choice", id))` com ícone `check_circle` `visible(selecionado)` → `bottom_action_bar(app_button("Continuar", navigate com params).enabled_when(escolheu))`.

## 5. Resumo / confirmação (`summary_screen`)

`app_card` por item com "Alterar" (`text_button`) e `meta_row`s → `summary_block(rows, Some(("Total", ..)))` → `banner(Tone::Info, regra)` → `bottom_action_bar(app_button("Confirmar agendamento", req).loading(..), None, Some(legenda))`. Erro de negócio vira `feedback(Error, "Esse horário acabou de ser ocupado. Escolha outro.")`.

## 6/7. Homes com seções independentes (`ops_home_screen`)

Saudação (`txt` TitleLarge + `muted` contexto) → `section(section_header("Hoje", None), [remote_section(GET /sections/today-metrics, skeleton_cards(1), "Não foi possível carregar os números de hoje.")])` → atalhos (`row` de `expanded(quick_action(..))`) → fila do dia (`remote_section` + `skeleton_tiles(4)`). Cada seção é um endpoint do BFF que devolve só o widget dela (`today_metrics_section`); uma falha não apaga a tela.

## 8. Perfil / configurações (`profile_screen`)

Cartão de cabeçalho tocável (`avatar` + nome + apoio + chevron) → `grouped_list("Conta", [list_item(..).leading(icon_avatar(..)).on_tap(..)])` → `grouped_list("Sessão", [list_item("Sair").destructive().on_tap(confirm_destructive(..))])`. `grouped_list` devolve `Option`: grupo vazio some (use `children.extend(..)`).

## 6b. Home de consumo com âncora e navegação flutuante (`consumer_home_screen`)

`Screen::bottom_bar(floating_nav(&tabs, 0))` → `hero_card("…").eyebrow(..).body(..).action(..)` só quando há algo que pede atenção agora (senão a tela começa na primeira seção) → `section(section_header(..), [remote_section(..)])` por bloco. A aba atual é o índice passado por cada tela; todas as telas de raiz usam o mesmo `&tabs`.

## 9. Acesso (`login_screen`)

```rust
AuthScreen::new("Entrar").badge("Painel").subtitle("Use o e-mail e a senha da sua conta.")
    .logo(url_absoluta, "Nome da marca").footer("Acesso restrito a pessoas autorizadas.")
    .state(state)
    .children([
        banner(Tone::Error, StatePath::key("formError"), None) /* visible se não vazio */,
        field("email", "E-mail").icon("mail_outline").keyboard(TextInputType::EmailAddress).into(),
        field("password", "Senha").icon("lock_outline").reveal_toggle("showPassword").into(),
        form_actions(app_button("Entrar", submit).loading("submitting", "Entrando…").enabled_when(preenchido),
                     Some(app_button("Esqueci minha senha", ..).variant(Variant::Ghost).into())),
    ])
```
401 → "E-mail ou senha incorretos." (sem dizer qual); rede/outro → mensagem com o que fazer. Mesmo shell para recuperar senha, convite e escolha de contexto. Nunca `Screen` com app bar para acesso.

## 10. Listagem em tela larga (`admin_list_screen`)

```rust
WideScreen::new("Reservas").brand("Painel").nav(grupos).current("bookings")
    .account("Nome", Some("Contexto")).account_actions([side_action("logout", "Sair", sair)])
    .description("…").actions([app_button("Nova reserva", novo).icon("add").compact().into()])
    .state(StateBlock::new().with("query", "").with("view", "upcoming"))
    .children([
        remote_section(GET /sections/…-stats, skeleton_cards(1), msg),      // stat_grid(4, [stat_card(..)])
        view_tabs("view", &[("upcoming", "Próximas"), ("past", "Anteriores")], Some(recarregar)),
        filter_bar(Some(field("query", "Buscar …").icon("search").into()), vec![], vec![icon_action("refresh", ..)]),
        remote_section(GET /sections/…-table?view=…, skeleton_tiles(5), msg), // data_table(..) ou state_view(Empty)
    ])
```
Os grupos do menu vêm de uma função só do BFF (filtrada pelo perfil); a tela informa apenas `current`. A primária da página fica em `actions`, `compact()`. A seção da tabela devolve `data_table` ou, sem linhas, o `state_view` no lugar (nunca tabela vazia com cabeçalho). Primeira coluna `identity_cell`; número e dinheiro em `TableColumn::new(..).end()`; linha inteira tocável abre o detalhe em outra tela (`WideScreen::max_width(size::MAX_READ)` para formulário/leitura). Não use `hero_card` aqui: o menu já é a âncora.

## Teste obrigatório de toda tela

```rust
use derust::sduix::stacx::v1::prelude::*;
use derust::sduix::stacx::v1::state::check_screen;

fn assert_valid(name: &str, w: &Widget) {
    let issues = w.validate();
    assert!(issues.is_empty(), "{name} typed: {issues:?}");
    let report = check_screen(&serde_json::to_value(w).expect("serializes"));
    assert!(report.errors.is_empty(), "{name} errors: {:?}", report.errors);
    assert!(report.warnings.is_empty(), "{name} warnings: {:?}", report.warnings);
}
```
Teste também cada componente novo isolado, `serde_json::to_value(app_theme(&p))` para as duas paletas e o contrato de contraste da paleta derivada (`design-system.md`).
