---
name: derust-sdui-layout
description: Use when criar, refatorar ou revisar telas/layout de um app Flutter servido por SDUI com a DSL Rust do derust (derust::sduix::stacx::v1, feature sdui_stac_1, Stac) — telas em um BFF, componentes reutilizáveis, tema, paleta de cores, cor da marca por tenant/white-label, fontes, listas, formulários, tela de login/acesso, painel admin em tela larga (menu lateral, tabela), estados de loading/vazio/erro, tokens de design, "montar tela", "layout SDUI", "design system", "deixar mais bonito/moderno", widgets Stac em Rust.
---

# derust SDUI layout

## Visão geral

O Flutter só renderiza. A tela é **descrita em Rust** no BFF com a DSL tipada do derust (`derust::sduix::stacx::v1::prelude::*`), validada, serializada (`SduiResponse`) e interpretada pelo Stac (fork `deroldo/derust-stac` para o vocabulário reativo).

**REQUIRED SUB-SKILL:** `ui-screen-craft` define o quê e o porquê (as 18 regras, tokens, componentes, receitas, textos, checklist). Esta skill é o como na DSL. Carregue as duas.

Princípio: a tela só compõe o kit (`assets/design_kit.rs`); o kit só usa tokens; o tema (`app_theme`) estiliza os widgets nativos. Telas usam **nomes de cor do tema** (`"primary"`, `"onSurfaceVariant"`, `"primary@12"` com opacidade), resolvidos no cliente; hex só existe na `Palette`.

## Procedimento

1. **Inspecionar.** `Cargo.toml` do BFF (feature `sdui_stac_1`), módulo de UI, se já há kit/tokens/tema, como as rotas devolvem `SduiResponse`. Reuse; se não houver nada, copie `assets/design_kit.rs` para `src/ui/kit.rs`.
2. **Identidade.** Com marca: `Palette::LIGHT.with_brand("#hex").tinted(1.0)` (contraste garantido por conta, neutros tingidos) e `app_theme_with(&p, &Fonts::pair(título, corpo))`; por tenant, a mesma chamada em runtime com o hex do tenant. Sem marca: `Palette::LIGHT` (padrão) ou `DARK`, e diga que é o fallback. `tokens::ACTIVE` define só os tons de status e o brilho. Detalhes em `references/design-system.md`.
3. **Shell.** Um por tela, escolhido pelo canal: `Screen` (estreita, app), `WideScreen` (larga: web, desktop, tablet deitado), `AuthScreen` (acesso).
4. **Brief da tela** (5 linhas, antes de compor; ver `ui-screen-craft`): tarefa, **uma** ação primária, dados reais do contrato, regiões assíncronas com 4 estados cada, escritas e o feedback de cada uma.
5. **Receita.** Escolha em `references/screen-patterns.md`; o código pronto de cada uma está em `assets/example_screens.rs`.
6. **Compor só com o kit** (tabela abaixo). Faltou um componente? Crie no kit seguindo `ui-screen-craft/references/components.md`, nunca dentro da tela.
7. **Estado e ações** pelas regras de `references/dsl-cheatsheet.md`: toda chave no `StateBlock` da tela (`Screen::state`), `loading` encerrado no `on_finally`, `bind` só em widgets que suportam.
8. **Verificar.** `cargo fmt`, `cargo clippy -- -D warnings`, `cargo test` com o teste de `references/screen-patterns.md` (`validate()` **e** `check_screen` sem erros nem avisos). Handler usa `SduiResponse::try_new`. Rode o checklist de `ui-screen-craft`. Sem emulador, diga que a checagem visual não foi feita.

## Kit (`assets/design_kit.rs`)

| Precisa de | Use |
|---|---|
| Tela estreita | `Screen::new(t).state(..).on_init([..]).actions([..]).bottom_bar(..).children([..])` |
| Tela larga | `WideScreen::new(t).brand(..).logo(url, nome).nav(vec![NavGroup::new(Some("Grupo"), vec![NavEntry::new(key, icon, l, a).count(n)])]).current(key).account(nome, apoio).account_actions([side_action(..)]).description(..).actions([..]).max_width(size::MAX_READ).children([..])`; `page_header(t, desc, actions)` avulso |
| Tela de acesso | `AuthScreen::new(t).badge(..).subtitle(..).logo(url, nome).footer(..).state(..).children([..])` |
| Navegação inferior | `floating_nav(&[NavTab::new(icon, icon_cheio, l, a)], atual)` em `Screen::bottom_bar` |
| Seção / cabeçalho | `section(header, [..])`, `section_header(t, Some(("Ver tudo", a)))`, `group_label(t)` |
| Texto | `txt(d, role)`, `muted(d, role)` (apoio), `money(d, role)` (w800), `eyebrow(l)` (caixa alta 11) |
| Botão | `app_button(l, a).variant(Primary\|Secondary\|Outline\|Ghost\|Danger).size(..).icon(..).compact().loading("submitting", "Salvando…").enabled_when(expr)` |
| Ícone-ação / atalho | `icon_action(icon, tooltip, a)`, `quick_action(icon, l, a)` |
| Cartão | `app_card(w).on_tap(a).selected(expr).tone(t).flat().padding(p)` |
| Item / grupo | `list_item(t).subtitle(..).leading(..).trailing(..).on_tap(a).destructive()`, `grouped_list(label, items) -> Option<Widget>` |
| Cor por tinta | `Tone::{Primary,Secondary,Success,Warning,Info,Error,Neutral}` → `.tint(0.12)`, `.fg()`, `.name()`; `icon_avatar(icon, tone)` |
| Metadado / pessoa | `meta_row(icon, d)`, `avatar(nome, url, diâmetro)` (tom estável por nome), `identity_cell(nome, apoio)`, `field_pair(l, v)`, `field_grid(colunas, pares)` |
| Status | `status_chip(l, tone, icon)`; valor cru do contrato → `status_chip_for(vars.item_field("status"), &[StatusCase{..}])`; `status_help(status, significado, próximo passo)` no detalhe (não dentro de cartão tocável) |
| Informação | `banner(tone, msg, title)`, `summary_block(rows, total)` |
| Indicador | `stat_card(l, valor, icon)`, `metric_card(l, valor, icon, delta)`, `stat_grid(colunas, cards)` |
| Âncora da vista | `hero_card(t).eyebrow(..).body(..).action(l, a)` (superfície invertida; no máx. uma por vista) |
| Tabela | `data_table(&[TableColumn::new(l, flex).end()], vec![TableLine::new(células).on_tap(a)])`, `filter_bar(busca, filtros, ações)`, `view_tabs(key, opts, on_change)` |
| Entrada | `field(key, label).icon(..).keyboard(..).help(..).optional().reveal_toggle("showX").error_key("xError")` (`obscure()` sem botão), `filter_chips(key, opts, on_change)`, `step_progress(n, total, label)` |
| Envio de formulário | `form_actions(app_button(..).loading(..), Some(secundária))`: dá os 32 antes do botão |
| Barra fixa | `bottom_action_bar(primary, secondary, caption)` |
| Estados | `state_view(StateKind::{Empty,EmptyFiltered,Error,Offline}, ..)`, `compact_state(..)`, `skeleton_tiles/cards/form/detail` |
| Região assíncrona | `AsyncKeys::new("x")` → `.declare(state)`, `.load(url, "items")`, `.refresh(url, "items")` (sem skeleton, mantém a lista se falhar), `.states(skeleton, erro, vazio, conteúdo)`; ou `remote_section(request, skeleton, msg)` |
| Feedback | `feedback(tone, "Perfil salvo")`, `confirm_destructive(título, consequência, verbo, a)`, `info_dialog(..)`, `sheet(título, [..])` |
| Tema | `app_theme(&p)`, `app_theme_with(&p, &Fonts::pair(..))`; `Palette::with_brand`, `.tinted`; `Hex::parse/contrast/mix` |

## Regras específicas da DSL

- Um shell por tela (`Screen`, `WideScreen` ou `AuthScreen`); nunca `scaffold()` à mão. Largura máx. (560 / 1200 / 440) e gutter já vêm dele. O Stac v1 não tem breakpoint: o BFF escolhe o shell e o número de colunas pelo canal, nunca tenta adaptar no cliente.
- Raio pelo papel: `radius::CONTROL`, `CARD`, `PANEL`, `PILL`. A escala crua (`MD`, `LG`) é só do kit.
- Superfície invertida (`inverseSurface` + `onInverseSurface` + `inversePrimary`) é a âncora: no máx. uma por vista. `WideScreen` já gasta a dele no menu lateral (não some `hero_card`). Em `Screen`, `floating_nav` é parte do shell e convive com um `hero_card`; dois heróis, nunca.
- Cor na tela: nome do tema ou `Tone`; nada de `Color::hex` fora de `tokens`. Hex de status só via `Tone` (não existem no `ColorScheme`). A paleta guarda `Hex` (tipado); `.css()` só dentro do tema.
- Gradiente só como véu de tinta no fundo (`AuthScreen`); nunca em botão, cartão ou texto.
- Fonte de título só chega pelos papéis `Display*`, `Headline*` e `TitleLarge` do tema; não passe `font_family` na tela. A família precisa estar empacotada no app.
- Tipografia: `txt/muted/money/eyebrow` (`ThemeTextStyle` + override de cor/peso); `CustomTextStyle` com tamanho só no kit. Salto de escala só no par eyebrow → número/título (`stat_card`, `hero_card`, `page_header`).
- Espaço: `space::*` e `.spacing(..)` em `column/row/wrap`; nada de `sized_box` de gap na tela.
- Largura total: pai `column` com `CrossAxisAlignment::Stretch` ou `expanded()` na `row`. **Nunca `f64::INFINITY`**: não é JSON e o `validate()` recusa.
- 4 estados por região: `AsyncKeys::states` (dados no cliente) ou `remote_section` (BFF devolve o widget da seção). Erro nunca cai no vazio: as condições são mutuamente exclusivas.
- Envio: `app_button(..).loading(key, gerúndio)` + `on_start` liga, `on_finally` desliga; sucesso → `feedback(Success, particípio)`. Em `on_error`, `response.statusCode` separa os casos com `.condition(..)`: 422 → `<campo>Error` por campo; nulo (rede) ou outro → mensagem geral no banner.
- Formulário com teclado: botão de envio **no corpo** via `form_actions`, não na `bottom_action_bar` (a barra fixa fica atrás do teclado). Barra fixa é para detalhe, etapa e resumo.
- Voltar de uma tela que pode mudar o item: `navigate().on_result(refresh).on_cancel(refresh)` com `AsyncKeys::refresh`. Puxar para atualizar não funciona dentro do `Screen` (scroll da tela); o retry fica nos estados de erro.
- Abas de visão (Próximas/Anteriores) não são filtro: um vazio por aba (`visible` pela chave da aba), sem "Limpar filtro".
- Destrutivo: `confirm_destructive` (fecha o diálogo e executa).
- Animação não existe no Stac v1: troca de estado é direta, skeleton é estático; o feedback textual compensa.
- Regra de negócio (preço, disponibilidade, validação final) vem do servidor; texto formatado (moeda, data) de preferência já vem pronto.

## Erros comuns

| Erro | Correção |
|---|---|
| Hex, número ou `CustomTextStyle` solto na tela | Token, `Tone`, `txt/muted/money` |
| `scaffold()` repetido | `Screen`, `WideScreen` ou `AuthScreen` |
| `Palette` com hex escolhido a olho para a marca | `Palette::LIGHT.with_brand(hex).tinted(1.0)` |
| `radius::MD` em cartão ou painel | `radius::CARD` / `radius::PANEL` |
| `hero_card` dentro de `WideScreen`, ou dois heróis na mesma vista | Uma âncora invertida por vista |
| Lista de registros em tela larga com um cartão por linha | `data_table` (um cartão, linhas com divisor) |
| `icon_action` no rodapé do menu lateral (ícone escuro sobre escuro) | `side_action` |
| Login dentro do `Screen` com app bar | `AuthScreen` |
| `f64::INFINITY` para largura total | `Stretch` no pai ou `expanded()` |
| Spinner de tela cheia, ou `visible` que deixa erro e vazio aparecerem juntos | `AsyncKeys::states` com skeleton no formato |
| Dois botões `Primary` na mesma vista | Primária + `Outline`/`Ghost` |
| `bind` em widget sem suporte (`radio`, `card`) | Só checkBox, switch, slider, radioGroup, textField, textFormField, dropdownMenu |
| Escrever em chave não declarada | Declarar em `Screen::state` (o `check_screen` acusa) |
| Testar só `validate()` | `validate()` + `check_screen` (erros e avisos) |
| `StatePath::key(&String)` | `StatePath::key(s.as_str())` |
| `icon().color(Color)` | `icon().color(tone.name())` ou nome do tema (o setter pede string) |
| Status mostrado com o rótulo cru do servidor em tom neutro | `status_chip_for` com o mapa valor → texto + tom + ícone |
| Mesma mensagem para 422 e falha de rede | `.condition(response.statusCode == 422)` |
| `Navigate` como nome de tipo | `NavigateAction` (atalho `navigate()`) |
| Editar arquivo `// @generated` do derust | Nunca; compor por fora |
| Vocabulário reativo com Stac oficial | Exige o fork `deroldo/derust-stac` |

## Referências

- `ui-screen-craft` (skill): regras, tokens, componentes, receitas, textos, checklist.
- `references/translation.md`: conceito agnóstico → DSL derust, com os limites do Stac, o substituto e as lacunas conhecidas da biblioteca.
- `references/screen-patterns.md`: receitas na DSL + teste de validação.
- `references/dsl-cheatsheet.md`: API da DSL verificada, estado reativo, ações, listas, validação.
- `references/design-system.md`: tokens como módulo Rust e tema.
- `assets/design_kit.rs`: kit compilado e validado (tokens, `Palette` clara/escura, `app_theme`, componentes).
- `assets/example_screens.rs`: lista, formulário, etapa, resumo, detalhe, perfil, home operacional, home de consumo (herói + navegação flutuante), acesso, listagem em tela larga (menu lateral + indicadores + tabela).
- `assets/harness/`: projeto Cargo que compila o kit e os exemplos e roda os testes (validação, contraste da paleta derivada). Ao mudar o kit desta skill, rode `cargo test` e `cargo clippy --all-targets -- -D warnings` nele.
