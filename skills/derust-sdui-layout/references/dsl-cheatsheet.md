# Cheatsheet da DSL derust (sdui_stac_1)

Fonte: `derust/crates/derust/src/sduix/stacx/README.md` e `v1/dsl.rs`. Stac 1.6.0; vocabulário reativo só no fork `deroldo/derust-stac` (branch `estado_compartilhado_reativo`).

```toml
derust = { version = "0.7", features = ["sdui_stac_1"] }   # + http_server (padrão) para SduiResponse
```
```rust
use derust::sduix::stacx::v1::prelude::*;
use derust::httpx::sdui::SduiResponse;
```

## Convenções

- Um struct por componente, `Tipo::new(obrigatórios)` e setters encadeados; atalhos em minúsculas: `column()`, `text("..")`, `navigate()`.
- `Widget` e `Action` são enums. Em `children([...])` use `Widget::from(x)`; setters de filho único (`.child(..)`, `.on_pressed(..)`) aceitam o struct direto.
- Propriedades folha aceitam valor, `StatePath`, `Expr` ou `Binding`. Strings aceitam literal ou `StateRef::new("user.name")` (vira `{{user.name}}`).
- Opcionais não setados saem omitidos do JSON; o Stac aplica o default.
- Cor: string do Stac. **Prefira nome do tema** (`Color::new("primary")`, `"onSurfaceVariant"`, `"surfaceContainerHigh"`: todos os papéis do `ColorScheme` M3), que o cliente resolve (claro/escuro automático); hex `Color::hex("#RRGGBB")` só em tokens/tema. `.with_opacity(0.12)` vira `"primary@12"`. Alguns setters pedem `Color`, outros `impl Into<Dyn<String>>` (ex.: `icon().color("primary")`, temas): passe a string. Ícones são strings (nomes Material).
- Gradiente: `BoxDecoration::new().gradient(Gradient::new().gradient_type(GradientType::Linear).begin(Alignment::TopLeft).end(Alignment::BottomRight).colors(vec![..]))`; as cores aceitam nome do tema com opacidade. Papéis invertidos resolvem por nome: `"inverseSurface"`, `"onInverseSurface"`, `"inversePrimary"`, `"shadow"`.
- Família de fonte: `.font_family("..")` em `Theme`, `CustomTextStyle` e `ThemeTextStyle`; o Flutter recebe o nome cru (fonte empacotada no app).
- Números precisam ser finitos: `f64::INFINITY` falha no `validate()` ("not finite"). Largura total = pai `Stretch` ou `expanded()`.
- Chaves de estado: `StatePath::key(&str)`; de um `String`, use `.as_str()`.
- Enums mantêm os nomes do Dart: `Method::Get`, `NavigationStyle::Push`, `CrossAxisAlignment::Stretch`, `MainAxisAlignment::SpaceBetween`, `FontWeight::W700`, `Brightness::Dark`.

## Layout e estrutura

`scaffold().app_bar(app_bar().title(text("..")))`.`body(..)`, `safe_area()`, `single_child_scroll_view()`, `padding().padding(EdgeInsets::all(16))` (também `only`, `symmetric(vertical, horizontal)`), `column()/row()` com `.spacing(..)`, `.main_axis_alignment`, `.cross_axis_alignment`, `expanded()`, `flexible()`, `spacer()`, `sized_box().height(..)`, `wrap().spacing().run_spacing()`, `stack()/positioned()`, `container()` (`.padding .color .decoration(BoxDecoration)`), `card()` (`.elevation .shape .margin .color`), `divider()`, `aspect_ratio(x)`, `center()`, `align()`, `grid_view()` (`.cross_axis_count .main_axis_spacing .child_aspect_ratio`), `list_view()`, `page_view()`, `carousel_view()`, `custom_scroll_view()` + `sliver_*`, `tab_bar/tab_bar_view/default_tab_controller`, `navigation_bar(..)`/`bottom_navigation_bar(..)`, `drawer()`, `refresh_indicator()`.

Largura máx.: `container().constraints(BoxConstraints::new().max_width(560.0))` dentro de `align().alignment(AlignmentDirectional::TopCenter)`. Barra fixa: `scaffold().bottom_navigation_bar(widget)`. Recorte arredondado: `clip_r_rect().border_radius(..)`. Toque com ripple: `ink_well().border_radius(..).on_tap(..)`. Lista dentro do scroll da tela: `list_view().shrink_wrap(true).physics(ScrollPhysics::Never)`.

Seção carregada pelo servidor: `network_widget(NetworkRequest).loading_widget(..).error_widget(..)`: o endpoint devolve o JSON do widget. `dynamic_view` existe mas usa placeholders `{{campo}}` sem tipo: evite. Carregar ao abrir: `.on_init(vec![Action..])` em qualquer widget (no `Screen` do kit, `.on_init([..])`).

Conteúdo: `text(..)` (`.style .text_align .max_lines .overflow`), `icon("name")` (`.semantic_label(..)`), `icon_button().tooltip(..)`, `image(src)`, `circle_avatar()`, `chip(label)`, `badge()`, `list_tile()`, `circular_progress_indicator()`, `linear_progress_indicator()`.

Ação/entrada: `elevated_button() / filled_button() / outlined_button() / text_button() / icon_button() / floating_action_button()` (`.on_pressed .child .style(ButtonStyle)`), `text_field() / text_form_field()` (`.decoration(InputDecoration::new().label_text(..)) .bind(..)`), `check_box()`, `switch()`, `slider(v)`, `radio_group()`, `dropdown_menu()`, `form()`, `gesture_detector()`, `ink_well()`.

Estilo: `ThemeTextStyle::new(MaterialTextStyle::TitleMedium)` (herda do tema: Display/Headline/Title/Body/Label × Large/Medium/Small; aceita `.color(..)`, `.font_weight(..)`, `.font_size(..)` como override sem perder o tema), `BoxShadow::new().color(..).blur_radius(..).offset(Offset::new(0.0, 8.0))`, `CustomTextStyle::new().font_size(..).font_weight(..).color(..).height(..)`, `BoxDecoration::new().color().border().border_radius().box_shadow().gradient()`, `BorderRadius::new().top_left(v).top_right(v).bottom_left(v).bottom_right(v)`, `Border::new().color().width()`, `RoundedRectangleBorder::new().border_radius(..)` (vira `ShapeBorder` via `.into()`), `ButtonStyle::new().background_color().foreground_color().padding().minimum_size().shape()`.

## Tema

`Theme::new().use_material3(true).scaffold_background_color(..).color_scheme(ColorScheme::new(brightness, primary, on_primary, secondary, on_secondary, error, on_error, surface, on_surface))` mais os `*_theme` de componentes (`CardThemeData`, `InputDecorationTheme`, `AppBarTheme`, `TextTheme::new().title_medium(..)`, ...). Como o tema chega ao cliente (Stac Cloud, rede ou JSON) é decisão do app; confira `docs/concepts/theming.mdx` do derust-stac. Centralize o tema em uma função (`app_theme()` em `assets/design_kit.rs`).

## Estado reativo (fork)

- `StateBlock::new().with("key", valor)` no widget raiz da tela (`.state(..)`); `GlobalStateBlock::new().with("cep", GlobalEntry::declared("").persist(true))` para global/persistido (`secure` também).
- Ler: `StatePath::key("k")`, `StatePath::global("k")`, `StatePath::params()`, `StatePath::response().field("body")`. Visibilidade/habilitação: `.visible(path)`, `.enabled(!Expr::from(path))`.
- `Expr`: literais, `.field`, `[i]`, operadores (`+` concatena texto, `.lt(3)`), `Expr::cond(..)`, `Expr::length/trim/contains`.
- Escrever: `set_state("k", v).and("k2", v2)`, `increment_state`, `decrement_state`, `toggle_state`, `reset_state`, `append_state`, `remove_from_state_at/value`, `toggle_item`, `cancel_request`. Toda ação aceita `condition`.
- `bind("k")` / `bind("global.k")` só em checkBox, switch, slider, radioGroup, textField, textFormField, dropdownMenu; nunca junto da propriedade de valor que ele substitui.
- Chaves reservadas: `global params result response event`.
- Lista: `list_view().template(ItemTemplate::new(items).item_as("todo").index_as("i"), |vars| widget)`; `vars.item()`, `vars.index()` são somente leitura. Estado por item = lista de ids em chave de tela + `contains(selected, item.id)` + `toggle_item`.

## Ações e rede

```rust
let search = NetworkRequest::new(Expr::text(format!("{base}/cep/")) + StatePath::global("cep"))
    .method(Method::Get)
    .request_key("cep")
    .on_start(Action::from(set_state("loading", true)))
    .on_success(vec![Action::from(set_state("street", StatePath::response().field("body").field("street")))])
    .on_error(Action::from(set_state("notFound", true)))
    .on_finally(Action::from(set_state("loading", false)));   // loading sempre encerra aqui
```
- `response` só existe em `on_success/on_error/on_finally` e tem `{body, statusCode, headers}`; `on_success` roda em 2xx, `on_error` no resto, e `statusCode` é nulo em falha de rede. Ramifique com `.condition(Expr::from(StatePath::response().field("statusCode")).eq_(422))`. Não misture com `results` (legado).
- Tipos: `NetworkRequest`, `NavigateAction` (atalho `navigate()`), `MultiAction::new().sync(true).actions(vec![..])`. `navigate()` aceita `.on_result(a)` (destino deu pop com `result`) e `.on_cancel(a)` (voltou sem resultado): use para recarregar a lista ao voltar.
- `navigate().route_name("/x")`, `.navigation_style(NavigationStyle::Push|PushNamed|Pop|PushReplacement|...)`, `.params(BTreeMap<String, Data>)` (lido como `params.*`), `.request(..)`, `.widget_json(..)`, `.result(..)` só com `pop`/`pushReplacement*`.
- Overlays: `dialog()`, `modal_bottom_sheet()`, `snack_bar(content)` (escopo opaco: o validador não confere estado dentro deles).

## Composição reutilizável

```rust
pub struct StandardScreen { title: String, body: Widget }
impl From<StandardScreen> for Widget { fn from(s: StandardScreen) -> Self { /* scaffold... */ } }
```
O JSON só contém widgets Stac padrão: o app Flutter não muda. Widget que o app registra como parser próprio: `CustomWidget`/`CustomAction` (struct `Serialize` + `Validate` + `TYPE_NAME`).

## Validação

Duas camadas: `widget.validate()` (tipada) devolve `Vec<ValidationIssue>` com caminho JSON (`$.children[2]...`); `derust::sduix::stacx::v1::state::check_screen(&json)` (contextual: estado declarado, `response` no lugar certo) devolve `report.errors`/`report.warnings`. Teste as duas (ver `screen-patterns.md`). `SduiResponse::try_new(StatusCode::OK, screen, DerustTags::default())` roda as duas e serializa uma vez; erro vira `DerustError` 500. Erros comuns: chave de estado vazia/reservada, `bind` em widget errado, escrita em chave não declarada, `response` fora do lugar, `routeName` inválido. Avisos (não bloqueiam): leitura de chave não declarada.

## Limites do v1 (não contorne)

Identidade de item de lista é o índice; `state` aninhado não encadeia com o externo; `separator` de lista não vê `item/index`; sem edição in-place de campo de item; `enabled` só vale em widgets de uma lista fechada.

## Não editar

Arquivos `// @generated` (quase todo o `v1`). Para mudar o modelo, regenerar com `tools/stac-inventory`.
