# Design system na DSL

Valores, papéis e porquês: `ui-screen-craft/references/tokens.md` (fonte). Aqui, como eles vivem no BFF.

## Módulo de tokens (`kit::tokens`)

```rust
use kit::{space, radius, size, Palette, Tone};

space::SCREEN_H   // 16 gutter       space::SECTION // 24 entre seções
space::CARD_PAD   // 16              space::INLINE  // 8 ícone↔texto
space::META_GAP   // 6               space::BEFORE_SUBMIT // 32
radius::CONTROL   // 12 botão/campo/banner; CARD 16 cartão/tabela/diálogo; PANEL 24 acesso/herói; PILL chip/nav
size::BUTTON_LG   // 52; TOUCH 48; AVATAR 40; ICON 20; ICON_META 16
size::MAX_CONTENT // 560 estreita; MAX_READ 720; MAX_WIDE 1200; MAX_AUTH 440; SIDEBAR 264; TABLE_ROW 52
tokens::color::ON_SURFACE_VARIANT // "onSurfaceVariant" (nome do tema)
```

`Palette::LIGHT` (padrão) e `Palette::DARK` têm as mesmas chaves (papéis M3 + `inverse_primary` + `success/warning/info`), em `Hex(0xRRGGBB)`: `Copy`, `const` e com conta de contraste (`Hex::parse`, `.contrast`, `.mix`, `.until`, `.css`). `tokens::ACTIVE` é a paleta dos tons de status e do brilho; não precisa acompanhar a marca.

## Identidade a partir da marca

```rust
// Projeto com uma marca: constante calculada uma vez (ex.: `LazyLock`).
let p = Palette::LIGHT.with_brand("#0F7F74").tinted(1.0);
let theme = app_theme_with(&p, &Fonts::pair("Família de Título", "Família de Corpo"));

// Multi-tenant / white-label: mesma chamada por requisição, com o hex do tenant.
let p = Palette::LIGHT.with_brand(&tenant.primary_color).tinted(1.0);
```

- `with_brand(hex)`: só a cor de ação muda. Se a cor não dá 4.5:1 como texto sobre a superfície, é ajustada no próprio matiz até dar (um amarelo vira ocre no claro e continua amarelo no escuro); `on_primary`, containers e `inverse_primary` saem da conta. Hex inválido devolve a paleta como estava: a tela nunca quebra por dado ruim de tenant. Para saber se a marca foi aplicada, compare `p.primary` com a base.
- `tinted(força)`: mistura a cor de ação em fundo, camadas, bordas, texto, superfície inversa e sombra, e reconfere os contrastes. `0.0` não muda nada, `1.0` é o padrão, acima de `1.5` pesa. `surface` (cartão) fica intacto.
- `Fonts::pair(título, corpo)`: `título` vai nos papéis `Display*`, `Headline*`, `TitleLarge` e na app bar; `corpo` é a família do tema. O nome tem de ser de uma família **empacotada no app** (`pubspec.yaml`); nome desconhecido cai na fonte do sistema sem erro. `Fonts::SYSTEM` não define família.

Teste de contrato da identidade (copie para o BFF): para a paleta derivada, `on_primary` × `primary`, `primary` × `surface`, `on_primary_container` × `primary_container` e `inverse_primary` × `inverse_surface` ≥ 4.5; `on_surface` × `background` ≥ 7.

## Tema

`app_theme(&Palette)` monta o `Theme` M3 completo:

- `ColorScheme` com containers, `surface_container_*`, `on_surface_variant`, `outline(_variant)`, `inverse_*`; `surface_tint` transparente (sem véu colorido).
- `TextTheme` da escala de `tokens.md` (tamanho, peso, altura, espaçamento), com `displayMedium` 32 w800 para o título/número único da tela.
- Controles: botões com altura 52, raio 12, rótulo w600; input preenchido `surfaceContainerLow`, borda `outlineVariant`, foco `secondary` 1.6, erro `error`; card sem elevação; chip pílula; snack bar flutuante raio 12; bottom sheet com alça 40×4; divisor `outlineVariant`; app bar `surface` sem elevação, título 18 w700 à esquerda.

Família de fonte: `Theme::font_family("..")` se o app empacota a fonte da marca; senão a do sistema.

## Cor nas telas

- Papel do tema por nome: `Color::new("primary")`, ou string direta nos setters que pedem `Dyn<String>` (`icon().color("onSurfaceVariant")`).
- Tinta: `Tone::Success.tint(0.12)`; cor cheia: `.fg()` (para `Color`) ou `.name()` (para string).
- Âncora invertida: `inverseSurface` (fundo), `onInverseSurface` (texto; `@70`/`@85` para apoio) e `inversePrimary` (ação). Já vêm prontos em `hero_card`, `floating_nav` e no menu de `WideScreen`.
- Sombra: `shadow_card()` e `shadow_panel()` usam a cor `shadow` do tema (tingida quando a paleta é tingida).
- Reativa: `Expr::cond(selecionado, Expr::text("primary"), Expr::text("outlineVariant"))` em qualquer propriedade (`IntoReactive` aceita `Expr`).
