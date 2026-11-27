# Tradução: `ui-screen-craft` → derust/Stac

| Conceito agnóstico | Na DSL derust (kit) | Limite do Stac v1 e substituto |
|---|---|---|
| Arquivo de tokens | `tokens::{space, radius, size, color, Palette, Hex, Fonts}` | — |
| Cor de ação derivada da marca (também por tenant) | `Palette::LIGHT.with_brand(hex)` | Calculada no BFF; o tema derivado precisa chegar ao app (ver "Tema que estiliza nativos") |
| Neutros tingidos | `.tinted(1.0)` | — |
| Par de fontes título/corpo | `app_theme_with(&p, &Fonts::pair(t, c))` | `fontFamily` é repassado cru ao Flutter: a família tem de estar empacotada no app |
| Raio por papel | `radius::{CONTROL, CARD, PANEL, PILL}` | — |
| Tema que estiliza nativos | `app_theme(&Palette)`: `ColorScheme` M3 completo, `TextTheme`, app bar, card, chip, input, botões filled/elevated/outlined/text, snack bar, dialog, bottom sheet, divider | O tema chega ao app pelo mecanismo do Stac (rede/JSON); confira `derust-stac/docs/concepts/theming.mdx`. No tema use hex (nome de tema dentro do tema não resolve) |
| Cor por papel | Nome do tema: `Color::new("primary")`, setters de string recebem `"onSurfaceVariant"` | Status (`success/warning/info`) não existem no `ColorScheme` → hex de `tokens::ACTIVE` via `Tone`. App com claro/escuro no cliente: o BFF precisa saber o brilho para usar `Palette::DARK` |
| Tinta | `Tone::X.tint(0.12)` → `"primary@12"` | Opacidade inteira em % |
| Peso faz hierarquia | `ThemeTextStyle::new(role).font_weight(..).color(..)` (`txt`, `muted`, `money`) | — |
| Shell de tela | `Screen` (scaffold + app bar + safe area + scroll + padding + `align` topo + `container` máx. 560 + coluna `Stretch` spacing 24) | — |
| Shell lateral (tela larga) | `WideScreen`: `row` [menu `container` 264 em `inverseSurface` · `expanded` com scroll, `page_header` e largura máx.] | Sem breakpoint nem `LayoutBuilder`: o BFF escolhe o shell pelo canal. Em tela estreita o menu não vira drawer sozinho |
| Painel de acesso | `AuthScreen`: `scaffold` sem app bar, `container` com `BoxDecoration.gradient` (tinta), painel central | Nomes do tema resolvem dentro do gradiente |
| Navegação inferior flutuante | `floating_nav(&tabs, atual)` em `Screen::bottom_bar` | Aba atual decidida pelo BFF por tela; sem transição entre abas |
| Âncora invertida / cartão herói | `hero_card(..)` (`inverseSurface`, `onInverseSurface`, `inversePrimary`) | — |
| Eyebrow, indicador, grade | `eyebrow`, `stat_card`, `metric_card`, `stat_grid(colunas, ..)` | Colunas fixas por resposta (sem breakpoint) |
| Tabela admin | `data_table(colunas, linhas)`: `row` + `expanded().flex(n)` por coluna, `divider` entre linhas, `ink_well` na linha | Montada no BFF (linhas não são template): use `remote_section` para os 4 estados. Sem rolagem horizontal nem coluna fixa. O widget `table()` do Stac só tem borda uniforme e não aceita toque por linha |
| Abas de visão sublinhadas | `view_tabs(key, opts, on_change)` | Troca direta, sem animação do indicador |
| Painel lateral (detalhe/edição) | — | `scaffold.end_drawer` existe, mas não há ação para abri-lo: navegue para uma tela de detalhe/edição com `WideScreen::max_width(size::MAX_READ)` |
| Barra de ação fixa | `Screen::bottom_bar(bottom_action_bar(..))` → `scaffold.bottomNavigationBar` | Não sobe com o teclado (só o corpo redimensiona): em formulário, botão no corpo com `form_actions` |
| 32 antes do envio | `form_actions(primária, secundária)` (24 do `Screen` + 8) | — |
| Status por valor do contrato | `status_chip_for(expr, &[StatusCase])`: um chip por caso, só o que casa fica visível | Sem `switch` de widget: casos com `visible`; valor desconhecido não mostra nada |
| Puxar para atualizar | — | `refresh_indicator` não dispara dentro do scroll do `Screen` nem em lista curta: o retry fica no estado de erro |
| Atualizar ao voltar | `navigate()..on_result(a).on_cancel(a)` com `AsyncKeys::refresh` | — |
| Mostrar/ocultar senha | `field(..).reveal_toggle("showPassword")` (`obscure_text` reativo + `suffix_icon`) | — |
| 422 ≠ falha de rede | `on_error` com ações `.condition(Expr::from(StatePath::response().field("statusCode")).eq_(422))` | `response` = `{body, statusCode, headers}`; `statusCode` nulo em falha de rede. `results` é legado: não misture |
| Região assíncrona (dados no cliente) | `AsyncKeys` = `loading/failed/items` + `NetworkRequest` (on_start/success/error/finally) + 4 blocos `visible` exclusivos | Identidade de item = índice; sem edição in-place de item |
| Região assíncrona (renderizada no servidor) | `remote_section(request, skeleton, msg)` → `network_widget` com `loading_widget`/`error_widget`; endpoint do BFF devolve o widget da seção | Sem retry nativo no erro: oriente puxar para atualizar ou reabrir a tela |
| Lista por template | `list_view().shrink_wrap(true).physics(ScrollPhysics::Never).template(ItemTemplate::new(path).item_as("x"), \|vars\| ..)` dentro do `Screen` | `separator` não vê `item`; use padding no item. `dynamic_view` usa placeholders sem tipo: evite |
| Skeleton com shimmer | `skeleton_*` estático em `primary@8` | Sem animação: estático |
| Seleção animada | `app_card(..).selected(expr)`: borda `Expr::cond` 1→2 `primary` + ícone `visible(expr)` | Troca sem transição |
| Botão dono do loading | `.loading(key, "Salvando…")`: `enabled(!key)`, spinner `visible(key)`, rótulo `Expr::cond` | `on_finally` sempre desliga |
| Desabilitado até válido | `.enabled_when(expr)` com `Expr::length/trim/eq_/and` | Validação local é ajuda; a final é do servidor |
| Erro por campo (422) | `field(..).error_key("xError")` + `on_error` grava `response.body.errors.x` | Se o campo não vier no corpo, a chave fica nula/vazia e o erro some (comportamento desejado) |
| Toast tipado | `feedback(tone, msg)` → `snack_bar` flutuante com ícone, fundo do tom | — |
| Confirmação destrutiva | `confirm_destructive(..)` → `dialog` + `alert_dialog`; confirmar = `MultiAction[pop, ação]` | — |
| Diálogo de ajuda do status | `status_help(..)` → `info_dialog` | — |
| Bottom sheet | `sheet(título, [..])` → `modal_bottom_sheet` com alça do tema, `use_root_navigator` | — |
| Navegação com dados | `navigate().route_name(..).params(BTreeMap)` (lido como `params.*`) | `result` só com pop/pushReplacement |
| Carregar ao abrir | `Screen::on_init([acao])` | — |
| Validação | `widget.validate()` + `check_screen(&json)`; `SduiResponse::try_new` roda as duas | Infinito, chave não declarada, `bind` errado, `response` fora do callback são recusados |

## Lacunas conhecidas da biblioteca

O que o kit contorna hoje e só se resolve no derust-stac (parser no app) + derust (DSL). Ao encontrar uma nova, registre aqui com o substituto; não contorne com JSON cru nem `CustomWidget` sem combinar.

| Lacuna | Substituto no kit | O que resolveria |
|---|---|---|
| Layout responsivo (breakpoint, `LayoutBuilder`, largura da tela em `Expr`) | Shell e número de colunas escolhidos pelo BFF por canal | Widget condicional por largura, ou largura disponível no estado |
| Abrir drawer / painel lateral por ação | Navegar para tela de detalhe | Ação `openDrawer`/`openEndDrawer` ou overlay lateral |
| Animação implícita (seleção, troca de estado, indicador de aba) | Troca direta + feedback textual | Parsers `Animated*` com duração do token de movimento |
| Shimmer no skeleton | Skeleton estático em tinta | Widget de shimmer |
| Tema de ícone herdado (ícone claro dentro de superfície invertida) | Cor explícita por ícone (`side_action`) | `IconTheme`/`DefaultTextStyle` como widget |
| Hover e foco visível controlados pela tela (web) | Padrão do Material | `hover_color`/foco por token no tema |
| Tabela com rolagem horizontal, coluna fixa e toque por linha | `data_table` em `row`/`expanded` | `DataTable` do Material como widget |
