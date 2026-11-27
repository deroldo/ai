//! Kit de layout derust (`sdui_stac_1`) que implementa a skill `ui-screen-craft`.
//! Compilado e validado contra derust 0.7. Copie para o BFF (ex.: `src/ui/kit.rs`), derive a
//! paleta da marca do projeto (`Palette::with_brand(..).tinted(1.0)`) e estenda. Nada aqui é de
//! domínio nem de um produto específico.
//!
//! Regra de cor: telas usam NOMES de cor do tema (`"primary"`, `"onSurfaceVariant@60"`), que o
//! cliente resolve no `ColorScheme` (claro/escuro automático). Hex só existe em `Palette`,
//! usada por `app_theme()` e pelos tons de status (que não existem no `ColorScheme`).

use derust::sduix::stacx::v1::prelude::*;

// ───────────────────────────── tokens ─────────────────────────────

pub mod tokens {
    /// Espaçamento base 4.
    pub mod space {
        pub const XXS: f64 = 2.0;
        pub const XS: f64 = 4.0;
        pub const SM: f64 = 8.0;
        pub const MD: f64 = 12.0;
        pub const LG: f64 = 16.0;
        pub const XL: f64 = 20.0;
        pub const XL2: f64 = 24.0;
        pub const XL3: f64 = 32.0;
        pub const XL4: f64 = 40.0;
        pub const XL5: f64 = 48.0;
        pub const XL6: f64 = 64.0;
        pub const SCREEN_H: f64 = LG;
        pub const SECTION: f64 = XL2;
        pub const CARD_PAD: f64 = LG;
        pub const INLINE: f64 = SM;
        pub const META_GAP: f64 = 6.0;
        pub const BEFORE_SUBMIT: f64 = XL3;
    }

    /// Um raio por papel: quanto maior o contêiner, maior o raio. Use os papéis (`CONTROL`,
    /// `CARD`, `PANEL`, `PILL`); a escala crua só existe para o kit.
    pub mod radius {
        pub const XS: f64 = 6.0;
        pub const SM: f64 = 8.0;
        pub const MD: f64 = 12.0;
        pub const LG: f64 = 16.0;
        pub const XL: f64 = 20.0;
        pub const XL2: f64 = 24.0;
        pub const PILL: f64 = 999.0;
        /// Botão, campo, banner, chip retangular, skeleton, avatar quadrado.
        pub const CONTROL: f64 = MD;
        /// Cartão, lista agrupada, diálogo, tabela.
        pub const CARD: f64 = LG;
        /// Painel de acesso, cartão herói, painel lateral.
        pub const PANEL: f64 = XL2;
    }

    pub mod size {
        pub const BUTTON_LG: f64 = 52.0;
        pub const BUTTON_MD: f64 = 48.0;
        pub const BUTTON_SM: f64 = 40.0;
        pub const TOUCH: f64 = 48.0;
        pub const AVATAR: f64 = 40.0;
        pub const AVATAR_LG: f64 = 72.0;
        pub const ICON: f64 = 20.0;
        pub const ICON_ACTION: f64 = 24.0;
        pub const ICON_META: f64 = 16.0;
        pub const MAX_CONTENT: f64 = 560.0;
        /// Largura de leitura/formulário em tela larga.
        pub const MAX_READ: f64 = 720.0;
        /// Largura de conteúdo de painel/tabela em tela larga.
        pub const MAX_WIDE: f64 = 1200.0;
        pub const MAX_AUTH: f64 = 440.0;
        pub const SIDEBAR: f64 = 264.0;
        pub const NAV_ITEM: f64 = 44.0;
        pub const FLOATING_NAV: f64 = 64.0;
        pub const TABLE_ROW: f64 = 52.0;
        pub const FIELD: f64 = 52.0;
    }

    /// Nomes de cor do tema (resolvidos no cliente). Aceitam `@<percent>` de opacidade.
    pub mod color {
        pub const PRIMARY: &str = "primary";
        pub const ON_PRIMARY: &str = "onPrimary";
        pub const PRIMARY_CONTAINER: &str = "primaryContainer";
        pub const ON_PRIMARY_CONTAINER: &str = "onPrimaryContainer";
        pub const SECONDARY: &str = "secondary";
        pub const SECONDARY_CONTAINER: &str = "secondaryContainer";
        pub const ON_SECONDARY_CONTAINER: &str = "onSecondaryContainer";
        pub const SURFACE: &str = "surface";
        pub const SURFACE_LOW: &str = "surfaceContainerLow";
        pub const SURFACE_CONTAINER: &str = "surfaceContainer";
        pub const SURFACE_HIGH: &str = "surfaceContainerHigh";
        pub const ON_SURFACE: &str = "onSurface";
        pub const ON_SURFACE_VARIANT: &str = "onSurfaceVariant";
        pub const OUTLINE: &str = "outline";
        pub const OUTLINE_VARIANT: &str = "outlineVariant";
        pub const INVERSE_SURFACE: &str = "inverseSurface";
        pub const ERROR: &str = "error";
        pub const ON_ERROR: &str = "onError";
        pub const ON_INVERSE_SURFACE: &str = "onInverseSurface";
        pub const SHADOW: &str = "shadow";
        pub const INVERSE_PRIMARY: &str = "inversePrimary";
        pub const BACKGROUND_LAYER: &str = "surfaceContainerLow";
    }

    /// Cor sRGB `0xRRGGBB`. `Copy` e `const`, para a paleta ser constante **e** derivável em
    /// runtime (marca por tenant) com conta de contraste.
    #[derive(Debug, Clone, Copy, PartialEq, Eq)]
    pub struct Hex(pub u32);

    impl Hex {
        pub const WHITE: Hex = Hex(0xFFFFFF);
        pub const BLACK: Hex = Hex(0x000000);

        /// Lê `#RGB` ou `#RRGGBB`; qualquer outro formato é `None`.
        pub fn parse(value: &str) -> Option<Hex> {
            let digits = value.strip_prefix('#')?;
            if !digits.chars().all(|ch| ch.is_ascii_hexdigit()) {
                return None;
            }
            let full = match digits.len() {
                3 => digits.chars().flat_map(|ch| [ch, ch]).collect::<String>(),
                6 => digits.to_string(),
                _ => return None,
            };
            u32::from_str_radix(&full, 16).ok().map(Hex)
        }

        /// `#RRGGBB`, o formato que o tema e os setters de cor recebem.
        pub fn css(self) -> String {
            format!("#{:06X}", self.0 & 0xFF_FFFF)
        }

        fn channels(self) -> [f64; 3] {
            [16, 8, 0].map(|shift| f64::from((self.0 >> shift) & 0xFF))
        }

        /// Luminância relativa (WCAG 2.x).
        pub fn luminance(self) -> f64 {
            let [r, g, b] = self.channels().map(|v| {
                let v = v / 255.0;
                if v <= 0.03928 {
                    v / 12.92
                } else {
                    ((v + 0.055) / 1.055).powf(2.4)
                }
            });
            0.2126 * r + 0.7152 * g + 0.0722 * b
        }

        /// Razão de contraste WCAG (1 a 21, ordem indiferente).
        pub fn contrast(self, other: Hex) -> f64 {
            let (a, b) = (self.luminance(), other.luminance());
            (a.max(b) + 0.05) / (a.min(b) + 0.05)
        }

        /// Mistura linear: `t = 0` é `self`, `t = 1` é `other`.
        pub fn mix(self, other: Hex, t: f64) -> Hex {
            let t = t.clamp(0.0, 1.0);
            let (a, b) = (self.channels(), other.channels());
            let ch = |i: usize| (a[i] + (b[i] - a[i]) * t).round() as u32;
            Hex((ch(0) << 16) | (ch(1) << 8) | ch(2))
        }

        /// Caminha de `self` até `pole` em passos de 5% e para no primeiro tom que satisfaz `ok`
        /// (mantém o matiz o máximo possível).
        pub fn until(self, pole: Hex, ok: impl Fn(Hex) -> bool) -> Hex {
            (0..=20)
                .map(|step| self.mix(pole, f64::from(step) / 20.0))
                .find(|tone| ok(*tone))
                .unwrap_or(pole)
        }
    }

    /// Paleta completa (papéis M3 + status). Fallback de `ui-screen-craft/references/tokens.md`.
    #[derive(Debug, Clone, Copy, PartialEq)]
    pub struct Palette {
        pub dark: bool,
        pub primary: Hex,
        pub on_primary: Hex,
        pub primary_container: Hex,
        pub on_primary_container: Hex,
        pub secondary: Hex,
        pub on_secondary: Hex,
        pub secondary_container: Hex,
        pub on_secondary_container: Hex,
        pub error: Hex,
        pub on_error: Hex,
        pub error_container: Hex,
        pub on_error_container: Hex,
        pub background: Hex,
        pub surface: Hex,
        pub surface_lowest: Hex,
        pub surface_low: Hex,
        pub surface_container: Hex,
        pub surface_high: Hex,
        pub surface_highest: Hex,
        pub on_surface: Hex,
        pub on_surface_variant: Hex,
        pub outline: Hex,
        pub outline_variant: Hex,
        pub inverse_surface: Hex,
        pub on_inverse_surface: Hex,
        /// Cor de ação sobre `inverse_surface` (menu escuro, cartão herói, barra flutuante).
        pub inverse_primary: Hex,
        pub shadow: Hex,
        pub success: Hex,
        pub warning: Hex,
        pub info: Hex,
    }

    impl Palette {
        pub const LIGHT: Palette = Palette {
            dark: false,
            primary: Hex(0x2F4B7C),
            on_primary: Hex(0xFFFFFF),
            primary_container: Hex(0xE3EAF6),
            on_primary_container: Hex(0x142A4D),
            secondary: Hex(0x0F7F74),
            on_secondary: Hex(0xFFFFFF),
            secondary_container: Hex(0xD5F0EC),
            on_secondary_container: Hex(0x063F39),
            error: Hex(0xB82B41),
            on_error: Hex(0xFFFFFF),
            error_container: Hex(0xFCE8EB),
            on_error_container: Hex(0x7A1424),
            background: Hex(0xF6F6F4),
            surface: Hex(0xFFFFFF),
            surface_lowest: Hex(0xFFFFFF),
            surface_low: Hex(0xF6F6F4),
            surface_container: Hex(0xEFEFEC),
            surface_high: Hex(0xE6E6E2),
            surface_highest: Hex(0xDCDCD7),
            on_surface: Hex(0x1C1E21),
            on_surface_variant: Hex(0x5E6369),
            outline: Hex(0xC9CCCF),
            outline_variant: Hex(0xE3E5E7),
            inverse_surface: Hex(0x2A2D31),
            on_inverse_surface: Hex(0xF1F1EF),
            inverse_primary: Hex(0x9DB8E8),
            shadow: Hex(0x0E1B1A),
            success: Hex(0x1A7443),
            warning: Hex(0x9A5B00),
            info: Hex(0x2A65A3),
        };

        pub const DARK: Palette = Palette {
            dark: true,
            primary: Hex(0x9DB8E8),
            on_primary: Hex(0x10284F),
            primary_container: Hex(0x26406B),
            on_primary_container: Hex(0xDCE6F8),
            secondary: Hex(0x5FD0C2),
            on_secondary: Hex(0x003731),
            secondary_container: Hex(0x0F4F48),
            on_secondary_container: Hex(0xC9F2EC),
            error: Hex(0xF08C9B),
            on_error: Hex(0x4D0A15),
            error_container: Hex(0x6B1B28),
            on_error_container: Hex(0xFDDDE2),
            background: Hex(0x121315),
            surface: Hex(0x1A1C1F),
            surface_lowest: Hex(0x0E0F11),
            surface_low: Hex(0x1A1C1F),
            surface_container: Hex(0x212428),
            surface_high: Hex(0x2A2D32),
            surface_highest: Hex(0x34383D),
            on_surface: Hex(0xECEDEE),
            on_surface_variant: Hex(0xA6ABB2),
            outline: Hex(0x4A4F56),
            outline_variant: Hex(0x30343A),
            inverse_surface: Hex(0xECEDEE),
            on_inverse_surface: Hex(0x1C1E21),
            inverse_primary: Hex(0x2F4B7C),
            shadow: Hex(0x000000),
            success: Hex(0x6CCB93),
            warning: Hex(0xF2B65C),
            info: Hex(0x8CB8E8),
        };
    }

    impl Palette {
        /// Polo do texto: preto no claro, branco no escuro.
        fn pole(&self) -> Hex {
            if self.dark {
                Hex::WHITE
            } else {
                Hex::BLACK
            }
        }

        /// Troca só a cor de ação pela da marca (projeto ou tenant) e deriva `on_primary` e os
        /// containers. A marca nunca é recusada: se não der 4.5:1 como texto sobre a superfície,
        /// é escurecida (claro) ou clareada (escuro) no próprio matiz até dar. Hex inválido
        /// devolve a paleta como estava.
        pub fn with_brand(self, brand: &str) -> Palette {
            let Some(brand) = Hex::parse(brand) else {
                return self;
            };
            let mut p = self;
            p.primary = brand;
            p.inverse_primary = brand;
            p = p.settled();
            let dark_ink = Hex(0x111111);
            p.on_primary = if Hex::WHITE.contrast(p.primary) >= dark_ink.contrast(p.primary) {
                Hex::WHITE
            } else {
                dark_ink
            };
            p.primary_container = p.surface.mix(p.primary, if p.dark { 0.28 } else { 0.12 });
            let container = p.primary_container;
            p.on_primary_container = p
                .primary
                .mix(p.pole(), 0.35)
                .until(p.pole(), |tone| tone.contrast(container) >= 4.5);
            p
        }

        /// Tinge os neutros (fundo, camadas, bordas, texto, superfície inversa, sombra) com a cor
        /// de ação: é o que faz a tela parecer "da marca" sem aumentar a área de cor sólida.
        /// `strength` 0.0 não muda nada; 1.0 é o padrão; acima de 1.5 começa a pesar. Os cartões
        /// (`surface`) continuam na cor original para destacar do fundo tingido.
        pub fn tinted(self, strength: f64) -> Palette {
            let k = strength.clamp(0.0, 2.0);
            if k == 0.0 {
                return self;
            }
            let tint = self.primary;
            let mut p = self;
            p.background = p.background.mix(tint, 0.05 * k);
            p.surface_low = p.surface_low.mix(tint, 0.04 * k);
            p.surface_container = p.surface_container.mix(tint, 0.07 * k);
            p.surface_high = p.surface_high.mix(tint, 0.09 * k);
            p.surface_highest = p.surface_highest.mix(tint, 0.11 * k);
            p.outline = p.outline.mix(tint, 0.18 * k);
            p.outline_variant = p.outline_variant.mix(tint, 0.14 * k);
            p.on_surface = p.on_surface.mix(tint, 0.24 * k);
            p.on_surface_variant = p.on_surface_variant.mix(tint, 0.25 * k);
            p.inverse_surface = p.inverse_surface.mix(tint, 0.35 * k);
            p = p.settled();
            if !p.dark {
                p.shadow = p.on_surface;
            }
            p
        }

        /// Recoloca cada par texto/fundo no contraste mínimo (4.5:1 texto, 7:1 texto principal),
        /// mexendo só no que falhou. Paleta que já passa sai idêntica.
        fn settled(self) -> Palette {
            let mut p = self;
            let pole = p.pole();
            let (surface, background, layer) = (p.surface, p.background, p.surface_high);
            p.primary = p.primary.until(pole, |tone| {
                tone.contrast(surface) >= 4.5 && tone.contrast(background) >= 4.5
            });
            if p.on_primary.contrast(p.primary) < 4.5 {
                p.on_primary = p.on_primary.until(
                    if p.primary.luminance() > 0.18 {
                        Hex::BLACK
                    } else {
                        Hex::WHITE
                    },
                    |tone| tone.contrast(p.primary) >= 4.5,
                );
            }
            let container = p.primary_container;
            p.on_primary_container = p
                .on_primary_container
                .until(pole, |tone| tone.contrast(container) >= 4.5);
            p.on_surface = p
                .on_surface
                .until(pole, |tone| tone.contrast(background) >= 7.0);
            p.on_surface_variant = p
                .on_surface_variant
                .until(pole, |tone| tone.contrast(layer) >= 4.5);
            let on_inverse = p.on_inverse_surface;
            p.inverse_surface = p
                .inverse_surface
                .until(pole, |tone| tone.contrast(on_inverse) >= 7.0);
            let (inverse, anti) = (
                p.inverse_surface,
                if p.dark { Hex::BLACK } else { Hex::WHITE },
            );
            p.inverse_primary = p
                .inverse_primary
                .until(anti, |tone| tone.contrast(inverse) >= 4.5);
            p
        }
    }

    /// Par de fontes. A família precisa estar empacotada no app (`pubspec.yaml`); nome que o
    /// app não conhece cai na fonte do sistema sem erro. `SYSTEM` não define família.
    #[derive(Debug, Clone, Copy, Default, PartialEq, Eq)]
    pub struct Fonts {
        /// Títulos e números de destaque (display, headline, `title_large`, app bar).
        pub heading: Option<&'static str>,
        /// Todo o resto.
        pub body: Option<&'static str>,
    }

    impl Fonts {
        pub const SYSTEM: Fonts = Fonts {
            heading: None,
            body: None,
        };

        pub const fn pair(heading: &'static str, body: &'static str) -> Fonts {
            Fonts {
                heading: Some(heading),
                body: Some(body),
            }
        }
    }

    /// Paleta servida por este BFF. Os tons de status (`success/warning/info`) não existem no
    /// `ColorScheme` e saem em hex desta paleta: se o app alterna claro/escuro no cliente, o BFF
    /// precisa saber o brilho (ex.: header) e usar `Palette::DARK` nessas respostas.
    pub const ACTIVE: Palette = Palette::LIGHT;
}

use tokens::color as c;
pub use tokens::{radius, size, space, Fonts, Hex, Palette};

// ───────────────────────────── helpers ─────────────────────────────

/// Tom semântico. Cor entra como tinta (`tint`) atrás de ícone/texto na cor cheia (`fg`).
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Tone {
    Primary,
    Secondary,
    Success,
    Warning,
    Info,
    Error,
    Neutral,
}

impl Tone {
    fn base(self) -> String {
        match self {
            Tone::Primary => c::PRIMARY.to_string(),
            Tone::Secondary => c::SECONDARY.to_string(),
            Tone::Error => c::ERROR.to_string(),
            Tone::Neutral => c::ON_SURFACE_VARIANT.to_string(),
            Tone::Success => tokens::ACTIVE.success.css(),
            Tone::Warning => tokens::ACTIVE.warning.css(),
            Tone::Info => tokens::ACTIVE.info.css(),
        }
    }

    /// Nome/hex da cor cheia (para setters que pedem string, como `icon().color`).
    pub fn name(self) -> String {
        self.base()
    }

    /// Cor cheia (texto/ícone).
    pub fn fg(self) -> Color {
        Color::new(self.base())
    }

    /// Tinta: a cor do tom com opacidade (0.08 skeleton/avatar, 0.12 chip/banner, 0.15 destaque).
    pub fn tint(self, alpha: f64) -> Color {
        Color::new(self.base()).with_opacity(alpha)
    }
}

pub fn br(v: f64) -> BorderRadius {
    BorderRadius::new()
        .top_left(v)
        .top_right(v)
        .bottom_left(v)
        .bottom_right(v)
}

fn rounded(v: f64) -> ShapeBorder {
    RoundedRectangleBorder::new().border_radius(br(v)).into()
}

/// Sombra na cor `shadow` do tema (tingida pela marca quando a paleta é tingida).
fn shadow(alpha: f64, blur: f64, dy: f64) -> BoxShadow {
    BoxShadow::new()
        .color(Color::new(c::SHADOW).with_opacity(alpha))
        .blur_radius(blur)
        .offset(Offset::new(0.0, dy))
}

/// Sombra de cartão (suave e difusa).
pub fn shadow_card() -> Vec<BoxShadow> {
    let p = tokens::ACTIVE;
    if p.dark {
        vec![shadow(0.25, 16.0, 6.0)]
    } else {
        vec![shadow(0.06, 18.0, 8.0), shadow(0.04, 2.0, 1.0)]
    }
}

/// Sombra de painel flutuante (painel de acesso, painel lateral, cartão herói): funda e difusa.
pub fn shadow_panel() -> Vec<BoxShadow> {
    if tokens::ACTIVE.dark {
        vec![shadow(0.45, 32.0, 14.0)]
    } else {
        vec![shadow(0.18, 40.0, 20.0), shadow(0.06, 10.0, 6.0)]
    }
}

/// Sombra da barra inferior fixa (para cima).
pub fn shadow_bar_up() -> Vec<BoxShadow> {
    let p = tokens::ACTIVE;
    vec![BoxShadow::new()
        .color(Color::hex("#000000").with_opacity(if p.dark { 0.30 } else { 0.06 }))
        .blur_radius(12.0)
        .offset(Offset::new(0.0, -4.0))]
}

fn gap(h: f64) -> Widget {
    Widget::from(sized_box().height(h))
}

// ───────────────────────────── tipografia ─────────────────────────────

fn ts(role: MaterialTextStyle) -> ThemeTextStyle {
    ThemeTextStyle::new(role)
}

/// Texto com papel do tema.
pub fn txt(data: impl Into<Dyn<String>>, role: MaterialTextStyle) -> Text {
    text(data).style(ts(role))
}

/// Texto de apoio (`onSurfaceVariant`).
pub fn muted(data: impl Into<Dyn<String>>, role: MaterialTextStyle) -> Text {
    text(data).style(ts(role).color(Color::new(c::ON_SURFACE_VARIANT)))
}

/// Dinheiro / número de destaque: w800.
pub fn money(data: impl Into<Dyn<String>>, role: MaterialTextStyle) -> Text {
    text(data).style(ts(role).font_weight(FontWeight::W800))
}

/// Rótulo de grupo: CAIXA ALTA 12, w700, espaçamento 0.8, apagado.
pub fn group_label(label: &str) -> Widget {
    Widget::from(
        padding()
            .padding(EdgeInsets::only(space::XS, 0.0, 0.0, 6.0))
            .child(
                text(label.to_uppercase()).style(
                    CustomTextStyle::new()
                        .font_size(12.0)
                        .font_weight(FontWeight::W700)
                        .letter_spacing(0.8)
                        .color(Color::new(c::ON_SURFACE_VARIANT)),
                ),
            ),
    )
}

// ───────────────────────────── tema ─────────────────────────────

fn type_style(size: f64, weight: FontWeight, height: f64, spacing: f64) -> CustomTextStyle {
    CustomTextStyle::new()
        .font_size(size)
        .font_weight(weight)
        .height(height)
        .letter_spacing(spacing)
}

fn input_border(color: String, width: f64) -> InputBorder {
    InputBorder::new()
        .type_(InputBorderType::OutlineInputBorder)
        .border_radius(br(radius::CONTROL))
        .color(color)
        .width(width)
}

fn button_theme(min_h: f64) -> ButtonStyle {
    ButtonStyle::new()
        .minimum_size(Size::new(64.0, min_h))
        .padding(EdgeInsets::symmetric(0.0, space::XL2))
        .text_style(type_style(14.0, FontWeight::W600, 1.2, 0.1))
        .shape(rounded(radius::CONTROL))
}

/// Tema completo: `ColorScheme` M3 + estilos dos controles nativos, para que o widget cru já
/// saia no padrão. Sirva-o ao app pelo mecanismo de tema do Stac (rede/JSON).
pub fn app_theme(p: &Palette) -> Theme {
    app_theme_with(p, &Fonts::SYSTEM)
}

/// `app_theme` com o par de fontes da marca: `heading` nos títulos, `body` no resto.
pub fn app_theme_with(p: &Palette, fonts: &Fonts) -> Theme {
    let heading = |size: f64, weight: FontWeight, height: f64, spacing: f64| {
        let style = type_style(size, weight, height, spacing);
        match fonts.heading {
            Some(family) => style.font_family(family),
            None => style,
        }
    };
    let scheme = ColorScheme::new(
        if p.dark {
            Brightness::Dark
        } else {
            Brightness::Light
        },
        p.primary.css(),
        p.on_primary.css(),
        p.secondary.css(),
        p.on_secondary.css(),
        p.error.css(),
        p.on_error.css(),
        p.surface.css(),
        p.on_surface.css(),
    )
    .primary_container(p.primary_container.css())
    .on_primary_container(p.on_primary_container.css())
    .secondary_container(p.secondary_container.css())
    .on_secondary_container(p.on_secondary_container.css())
    .error_container(p.error_container.css())
    .on_error_container(p.on_error_container.css())
    .surface_container_lowest(p.surface_lowest.css())
    .surface_container_low(p.surface_low.css())
    .surface_container(p.surface_container.css())
    .surface_container_high(p.surface_high.css())
    .surface_container_highest(p.surface_highest.css())
    .on_surface_variant(p.on_surface_variant.css())
    .outline(p.outline.css())
    .outline_variant(p.outline_variant.css())
    .inverse_surface(p.inverse_surface.css())
    .on_inverse_surface(p.on_inverse_surface.css())
    .inverse_primary(p.inverse_primary.css())
    .shadow(p.shadow.css())
    .surface_tint("#00000000");

    let text_theme = TextTheme::new()
        .display_medium(heading(32.0, FontWeight::W800, 1.15, -0.5))
        .display_small(heading(28.0, FontWeight::W700, 1.2, -0.3))
        .headline_medium(heading(24.0, FontWeight::W700, 1.25, -0.2))
        .headline_small(heading(20.0, FontWeight::W700, 1.3, 0.0))
        .title_large(heading(18.0, FontWeight::W700, 1.3, 0.0))
        .title_medium(type_style(16.0, FontWeight::W600, 1.35, 0.0))
        .title_small(type_style(14.0, FontWeight::W600, 1.4, 0.0))
        .body_large(type_style(16.0, FontWeight::W400, 1.5, 0.0))
        .body_medium(type_style(14.0, FontWeight::W400, 1.5, 0.0))
        .body_small(type_style(12.0, FontWeight::W400, 1.45, 0.0))
        .label_large(type_style(14.0, FontWeight::W600, 1.2, 0.1))
        .label_medium(type_style(12.0, FontWeight::W600, 1.2, 0.2))
        .label_small(type_style(11.0, FontWeight::W600, 1.2, 0.4));

    let theme = match fonts.body {
        Some(family) => Theme::new().font_family(family),
        None => Theme::new(),
    };
    theme
        .use_material3(true)
        .color_scheme(scheme)
        .scaffold_background_color(p.background.css())
        .text_theme(text_theme)
        .app_bar_theme(
            AppBarTheme::new()
                .background_color(p.surface.css())
                .foreground_color(p.on_surface.css())
                .elevation(0.0)
                .scrolled_under_elevation(0.5)
                .center_title(false)
                .title_text_style(
                    heading(18.0, FontWeight::W700, 1.3, 0.0).color(Color::hex(p.on_surface.css())),
                ),
        )
        .card_theme(
            CardThemeData::new()
                .color(p.surface.css())
                .elevation(0.0)
                .margin(EdgeInsets::all(0.0)),
        )
        .chip_theme(
            ChipThemeData::new()
                .background_color(p.surface_container.css())
                .selected_color(p.primary_container.css())
                .padding(EdgeInsets::symmetric(space::SM, space::MD))
                .shape(rounded(radius::PILL)),
        )
        .input_decoration_theme(
            InputDecorationTheme::new()
                .filled(true)
                .fill_color(p.surface_low.css())
                .content_padding(EdgeInsets::all(space::LG))
                .border(input_border(p.outline_variant.css(), 1.0))
                .enabled_border(input_border(p.outline_variant.css(), 1.0))
                .focused_border(input_border(p.secondary.css(), 1.6))
                .error_border(input_border(p.error.css(), 1.0))
                .focused_error_border(input_border(p.error.css(), 1.6)),
        )
        .filled_button_theme(button_theme(size::BUTTON_LG))
        .elevated_button_theme(button_theme(size::BUTTON_LG))
        .outlined_button_theme(
            button_theme(size::BUTTON_LG).side(
                BorderSide::new()
                    .color(Color::hex(p.outline.css()))
                    .width(1.0),
            ),
        )
        .text_button_theme(
            ButtonStyle::new()
                .foreground_color(Color::hex(p.primary.css()))
                .text_style(type_style(14.0, FontWeight::W600, 1.2, 0.1))
                .shape(rounded(radius::SM)),
        )
        .snack_bar_theme(
            SnackBarThemeData::new()
                .behavior(SnackBarBehavior::Floating)
                .background_color(p.inverse_surface.css())
                .shape(rounded(radius::CONTROL)),
        )
        .dialog_theme(
            DialogThemeData::new()
                .background_color(p.surface.css())
                .elevation(0.0),
        )
        .bottom_sheet_theme(
            BottomSheetThemeData::new()
                .background_color(p.surface.css())
                .show_drag_handle(true)
                .drag_handle_color(p.outline.css())
                .drag_handle_size(Size::new(40.0, 4.0)),
        )
        .divider_theme(
            DividerThemeData::new()
                .color(p.outline_variant.css())
                .thickness(1.0)
                .space(1.0),
        )
}

// ───────────────────────────── estrutura ─────────────────────────────

/// Shell único de tela: app bar + safe area + rolagem + gutter + largura máx. + seções a 24.
/// Com `bottom_bar`, o conteúdo rola e a barra fica fixa.
pub struct Screen {
    title: String,
    children: Vec<Widget>,
    actions: Vec<Widget>,
    bottom_bar: Option<Widget>,
    state: Option<StateBlock>,
    on_init: Vec<Action>,
}

impl Screen {
    pub fn new(title: impl Into<String>) -> Self {
        Self {
            title: title.into(),
            children: vec![],
            actions: vec![],
            bottom_bar: None,
            state: None,
            on_init: vec![],
        }
    }
    pub fn children(mut self, children: impl IntoIterator<Item = Widget>) -> Self {
        self.children = children.into_iter().collect();
        self
    }
    /// Ações da app bar (use `icon_action`, sempre com tooltip).
    pub fn actions(mut self, actions: impl IntoIterator<Item = Widget>) -> Self {
        self.actions = actions.into_iter().collect();
        self
    }
    pub fn bottom_bar(mut self, bar: impl Into<Widget>) -> Self {
        self.bottom_bar = Some(bar.into());
        self
    }
    /// Toda chave de estado da tela é declarada aqui.
    pub fn state(mut self, state: StateBlock) -> Self {
        self.state = Some(state);
        self
    }
    /// Ações disparadas ao abrir a tela (ex.: carregar dados).
    pub fn on_init(mut self, actions: impl IntoIterator<Item = Action>) -> Self {
        self.on_init = actions.into_iter().collect();
        self
    }
}

impl From<Screen> for Widget {
    fn from(s: Screen) -> Self {
        let content = column()
            .cross_axis_alignment(CrossAxisAlignment::Stretch)
            .spacing(space::SECTION)
            .children(s.children);
        let body = safe_area().child(
            single_child_scroll_view().child(
                padding()
                    .padding(EdgeInsets::symmetric(space::LG, space::SCREEN_H))
                    .child(
                        align().alignment(AlignmentDirectional::TopCenter).child(
                            container()
                                .constraints(BoxConstraints::new().max_width(size::MAX_CONTENT))
                                .child(content),
                        ),
                    ),
            ),
        );
        let mut bar = app_bar().title(text(s.title));
        if !s.actions.is_empty() {
            bar = bar.actions(s.actions);
        }
        let mut sc = scaffold().app_bar(bar).body(body);
        if let Some(b) = s.bottom_bar {
            sc = sc.bottom_navigation_bar(b);
        }
        if let Some(st) = s.state {
            sc = sc.state(st);
        }
        if !s.on_init.is_empty() {
            sc = sc.on_init(s.on_init);
        }
        Widget::from(sc)
    }
}

/// Seção: cabeçalho + conteúdo (spacing 12).
pub fn section(header: Widget, content: impl IntoIterator<Item = Widget>) -> Widget {
    let mut children = vec![header];
    children.extend(content);
    Widget::from(
        column()
            .cross_axis_alignment(CrossAxisAlignment::Stretch)
            .spacing(space::MD)
            .children(children),
    )
}

/// Cabeçalho de seção: título w600 + ação opcional ("Ver tudo") à direita.
pub fn section_header(title: &str, action: Option<(&str, Action)>) -> Widget {
    let mut children = vec![Widget::from(
        expanded().child(txt(title, MaterialTextStyle::TitleMedium)),
    )];
    if let Some((label, on_pressed)) = action {
        children.push(Widget::from(
            text_button().on_pressed(on_pressed).child(text(label)),
        ));
    }
    Widget::from(row().children(children))
}

// ───────────────────────────── ações ─────────────────────────────

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum Variant {
    Primary,
    Secondary,
    Outline,
    Ghost,
    Danger,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum BtnSize {
    Large,
    Medium,
    Small,
}

/// Botão do kit. `loading(key, "Salvando…")` liga o estado de envio: desabilita enquanto a chave
/// é `true` e troca o rótulo pelo gerúndio (a chave volta a `false` no `on_finally`).
pub struct AppButton {
    label: String,
    on_pressed: Action,
    variant: Variant,
    size: BtnSize,
    icon: Option<String>,
    expanded: bool,
    loading: Option<(String, String)>,
    enabled: Option<Expr>,
}

pub fn app_button(label: impl Into<String>, on_pressed: impl Into<Action>) -> AppButton {
    AppButton {
        label: label.into(),
        on_pressed: on_pressed.into(),
        variant: Variant::Primary,
        size: BtnSize::Large,
        icon: None,
        expanded: true,
        loading: None,
        enabled: None,
    }
}

impl AppButton {
    pub fn variant(mut self, v: Variant) -> Self {
        self.variant = v;
        self
    }
    pub fn size(mut self, s: BtnSize) -> Self {
        self.size = s;
        self
    }
    pub fn icon(mut self, icon: &str) -> Self {
        self.icon = Some(icon.into());
        self
    }
    pub fn compact(mut self) -> Self {
        self.expanded = false;
        self
    }
    pub fn loading(mut self, state_key: &str, busy_label: &str) -> Self {
        self.loading = Some((state_key.into(), busy_label.into()));
        self
    }
    /// Habilitação reativa extra (ex.: formulário válido, opção escolhida).
    pub fn enabled_when(mut self, expr: impl Into<Expr>) -> Self {
        self.enabled = Some(expr.into());
        self
    }
}

impl From<AppButton> for Widget {
    fn from(b: AppButton) -> Self {
        let height = match b.size {
            BtnSize::Large => size::BUTTON_LG,
            BtnSize::Medium => size::BUTTON_MD,
            BtnSize::Small => size::BUTTON_SM,
        };
        let (bg, fg): (Option<&str>, &str) = match b.variant {
            Variant::Primary => (Some(c::PRIMARY), c::ON_PRIMARY),
            Variant::Secondary => (Some(c::SECONDARY_CONTAINER), c::ON_SECONDARY_CONTAINER),
            Variant::Outline => (None, c::ON_SURFACE),
            Variant::Ghost => (None, c::PRIMARY),
            Variant::Danger => (Some(c::ERROR), c::ON_ERROR),
        };
        let mut style = ButtonStyle::new()
            .foreground_color(Color::new(fg))
            .minimum_size(Size::new(if b.expanded { 0.0 } else { 64.0 }, height))
            .shape(rounded(radius::CONTROL));
        if let Some(bg) = bg {
            style = style.background_color(Color::new(bg));
        }
        if b.variant == Variant::Outline {
            style = style.side(BorderSide::new().color(Color::new(c::OUTLINE)).width(1.0));
        }

        let label: Widget = match &b.loading {
            Some((key, busy)) => Widget::from(
                text(Expr::cond(
                    StatePath::key(key.as_str()),
                    Expr::text(busy.as_str()),
                    Expr::text(b.label.as_str()),
                ))
                .max_lines(1)
                .overflow(TextOverflow::Ellipsis),
            ),
            None => Widget::from(
                text(b.label.as_str())
                    .max_lines(1)
                    .overflow(TextOverflow::Ellipsis),
            ),
        };
        let mut content = vec![];
        if let Some((key, _)) = &b.loading {
            content.push(Widget::from(
                sized_box()
                    .width(18.0)
                    .height(18.0)
                    .child(
                        circular_progress_indicator()
                            .stroke_width(2.0)
                            .color(Color::new(fg)),
                    )
                    .visible(StatePath::key(key.as_str())),
            ));
        }
        if let Some(icon) = &b.icon {
            let mut i = icon_widget(icon, size::ICON, fg);
            if let Some((key, _)) = &b.loading {
                i = Widget::from(
                    sized_box()
                        .child(i)
                        .visible(!Expr::from(StatePath::key(key.as_str()))),
                );
            }
            content.push(i);
        }
        content.push(Widget::from(flexible().child(label)));
        let child = row()
            .main_axis_size(MainAxisSize::Min)
            .main_axis_alignment(MainAxisAlignment::Center)
            .spacing(space::INLINE)
            .children(content);

        let enabled: Option<Expr> = match (&b.loading, b.enabled) {
            (Some((key, _)), Some(e)) => Some((!Expr::from(StatePath::key(key.as_str()))).and(e)),
            (Some((key, _)), None) => Some(!Expr::from(StatePath::key(key.as_str()))),
            (None, e) => e,
        };

        let button: Widget = match b.variant {
            Variant::Primary | Variant::Secondary | Variant::Danger => {
                let mut w = filled_button()
                    .style(style)
                    .on_pressed(b.on_pressed)
                    .child(child);
                if let Some(e) = enabled {
                    w = w.enabled(e);
                }
                Widget::from(w)
            }
            Variant::Outline => {
                let mut w = outlined_button()
                    .style(style)
                    .on_pressed(b.on_pressed)
                    .child(child);
                if let Some(e) = enabled {
                    w = w.enabled(e);
                }
                Widget::from(w)
            }
            Variant::Ghost => {
                let mut w = text_button()
                    .style(style)
                    .on_pressed(b.on_pressed)
                    .child(child);
                if let Some(e) = enabled {
                    w = w.enabled(e);
                }
                Widget::from(w)
            }
        };
        // Largura total vem do pai (`column` com `CrossAxisAlignment::Stretch`, ou `expanded` numa
        // `row`); infinito não é JSON válido. Compacto: `center` impede o pai de esticar.
        if b.expanded {
            button
        } else {
            Widget::from(center().child(button))
        }
    }
}

fn icon_widget(name: &str, sz: f64, color: &str) -> Widget {
    Widget::from(icon(name).size(sz).color(color))
}

/// Botão só de ícone: alvo 48, tooltip obrigatório.
pub fn icon_action(icon_name: &str, tooltip: &str, on_pressed: impl Into<Action>) -> Widget {
    Widget::from(
        icon_button()
            .tooltip(tooltip)
            .icon(icon(icon_name).size(size::ICON_ACTION))
            .on_pressed(on_pressed),
    )
}

/// Ação rápida em grade: ícone em círculo de tinta + rótulo curto.
pub fn quick_action(icon_name: &str, label: &str, on_tap: impl Into<Action>) -> Widget {
    Widget::from(
        app_card(
            column().spacing(6.0).children([
                icon_avatar(icon_name, Tone::Primary),
                Widget::from(
                    txt(label, MaterialTextStyle::LabelMedium)
                        .text_align(TextAlign::Center)
                        .max_lines(2),
                ),
            ]),
        )
        .padding(space::MD)
        .on_tap(on_tap),
    )
}

// ───────────────────────────── superfícies ─────────────────────────────

/// Cartão: `surface`, raio 12, borda `outlineVariant`, sombra suave. `selected(expr)` troca para
/// borda 2 `primary` (seleção nunca só por cor: junte um ícone de check no conteúdo).
pub struct AppCard {
    child: Widget,
    on_tap: Option<Action>,
    selected: Option<Expr>,
    padding: f64,
    elevated: bool,
    tone: Option<Tone>,
}

pub fn app_card(child: impl Into<Widget>) -> AppCard {
    AppCard {
        child: child.into(),
        on_tap: None,
        selected: None,
        padding: space::CARD_PAD,
        elevated: true,
        tone: None,
    }
}

impl AppCard {
    pub fn on_tap(mut self, action: impl Into<Action>) -> Self {
        self.on_tap = Some(action.into());
        self
    }
    pub fn selected(mut self, expr: impl Into<Expr>) -> Self {
        self.selected = Some(expr.into());
        self
    }
    pub fn padding(mut self, p: f64) -> Self {
        self.padding = p;
        self
    }
    pub fn flat(mut self) -> Self {
        self.elevated = false;
        self
    }
    /// Cartão de atenção: borda no tom (ex.: pendências).
    pub fn tone(mut self, tone: Tone) -> Self {
        self.tone = Some(tone);
        self
    }
}

impl From<AppCard> for Widget {
    fn from(card: AppCard) -> Self {
        let border = match (&card.selected, card.tone) {
            (Some(sel), _) => Border::new()
                .color(Expr::cond(
                    sel.clone(),
                    Expr::text(c::PRIMARY),
                    Expr::text(c::OUTLINE_VARIANT),
                ))
                .width(Expr::cond(sel.clone(), 2.0, 1.0)),
            (None, Some(t)) => Border::new().color(t.tint(0.8)).width(1.0),
            (None, None) => Border::new()
                .color(Color::new(c::OUTLINE_VARIANT))
                .width(1.0),
        };
        let mut deco = BoxDecoration::new()
            .color(Color::new(c::SURFACE))
            .border_radius(br(radius::CARD))
            .border(border);
        if card.elevated {
            deco = deco.box_shadow(shadow_card());
        }
        let inner: Widget = match card.on_tap {
            Some(action) => Widget::from(
                ink_well()
                    .border_radius(br(radius::CARD))
                    .on_tap(action)
                    .child(
                        padding()
                            .padding(EdgeInsets::all(card.padding))
                            .child(card.child),
                    ),
            ),
            None => Widget::from(
                padding()
                    .padding(EdgeInsets::all(card.padding))
                    .child(card.child),
            ),
        };
        Widget::from(container().decoration(deco).child(inner))
    }
}

/// Avatar de ícone: círculo de tinta (0.12) + ícone 20 na cor cheia do tom.
pub fn icon_avatar(icon_name: &str, tone: Tone) -> Widget {
    Widget::from(
        container()
            .width(size::AVATAR)
            .height(size::AVATAR)
            .decoration(
                BoxDecoration::new()
                    .color(tone.tint(0.12))
                    .shape(BoxShape::Circle),
            )
            .child(center().child(icon(icon_name).size(size::ICON).color(tone.name()))),
    )
}

/// Avatar de pessoa: imagem, ou iniciais sobre a tinta de um tom estável por nome.
pub fn avatar(name: &str, image_url: Option<&str>, diameter: f64) -> Widget {
    let initials: String = {
        let words: Vec<&str> = name.split_whitespace().collect();
        let first = words.first().and_then(|w| w.chars().next());
        let last = if words.len() > 1 {
            words.last().and_then(|w| w.chars().next())
        } else {
            None
        };
        first
            .into_iter()
            .chain(last)
            .flat_map(char::to_uppercase)
            .collect()
    };
    // Mesmo nome, mesmo tom: a lista ganha ritmo de cor sem inventar significado.
    const TONES: [Tone; 5] = [
        Tone::Primary,
        Tone::Secondary,
        Tone::Info,
        Tone::Success,
        Tone::Warning,
    ];
    let tone = TONES[name.chars().map(|ch| ch as usize).sum::<usize>() % TONES.len()];
    let mut a = circle_avatar()
        .radius(diameter / 2.0)
        .background_color(tone.tint(0.16))
        .child(
            text(initials).style(
                CustomTextStyle::new()
                    .font_size(diameter * 0.4)
                    .font_weight(FontWeight::W700)
                    .color(tone.fg()),
            ),
        );
    if let Some(url) = image_url {
        a = a.foreground_image(url);
    }
    Widget::from(a)
}

/// Linha de metadado: ícone 16 apagado + 6 + texto pequeno apagado.
pub fn meta_row(icon_name: &str, data: impl Into<Dyn<String>>) -> Widget {
    Widget::from(
        row().spacing(space::META_GAP).children([
            icon_widget(icon_name, size::ICON_META, c::ON_SURFACE_VARIANT),
            Widget::from(
                flexible().child(
                    muted(data, MaterialTextStyle::BodySmall)
                        .max_lines(1)
                        .overflow(TextOverflow::Ellipsis),
                ),
            ),
        ]),
    )
}

/// Item de lista (altura mín. 56). `destructive` pinta de `error` e tira o chevron.
pub struct ListItem {
    title: Dyn<String>,
    subtitle: Option<Dyn<String>>,
    leading: Option<Widget>,
    trailing: Option<Widget>,
    on_tap: Option<Action>,
    destructive: bool,
}

pub fn list_item(title: impl Into<Dyn<String>>) -> ListItem {
    ListItem {
        title: title.into(),
        subtitle: None,
        leading: None,
        trailing: None,
        on_tap: None,
        destructive: false,
    }
}

impl ListItem {
    pub fn subtitle(mut self, s: impl Into<Dyn<String>>) -> Self {
        self.subtitle = Some(s.into());
        self
    }
    pub fn leading(mut self, w: impl Into<Widget>) -> Self {
        self.leading = Some(w.into());
        self
    }
    pub fn trailing(mut self, w: impl Into<Widget>) -> Self {
        self.trailing = Some(w.into());
        self
    }
    /// Navega: ganha chevron.
    pub fn on_tap(mut self, a: impl Into<Action>) -> Self {
        self.on_tap = Some(a.into());
        self
    }
    pub fn destructive(mut self) -> Self {
        self.destructive = true;
        self
    }
}

impl From<ListItem> for Widget {
    fn from(i: ListItem) -> Self {
        let title_style = if i.destructive {
            ts(MaterialTextStyle::TitleSmall).color(Color::new(c::ERROR))
        } else {
            ts(MaterialTextStyle::TitleSmall)
        };
        let mut tile = list_tile()
            .content_padding(EdgeInsets::symmetric(space::XS, space::LG))
            .title(
                text(i.title)
                    .style(title_style)
                    .max_lines(2)
                    .overflow(TextOverflow::Ellipsis),
            );
        if let Some(s) = i.subtitle {
            tile = tile.subtitle(
                muted(s, MaterialTextStyle::BodySmall)
                    .max_lines(2)
                    .overflow(TextOverflow::Ellipsis),
            );
        }
        if let Some(l) = i.leading {
            tile = tile.leading(l);
        }
        let navigates = i.on_tap.is_some() && !i.destructive;
        match (i.trailing, navigates) {
            (Some(t), _) => tile = tile.trailing(t),
            (None, true) => {
                tile = tile.trailing(icon_widget(
                    "chevron_right",
                    size::ICON_ACTION,
                    c::ON_SURFACE_VARIANT,
                ))
            }
            (None, false) => {}
        }
        if let Some(a) = i.on_tap {
            tile = tile.on_tap(a);
        }
        Widget::from(tile)
    }
}

/// Grupo agrupado: rótulo + um cartão com itens separados por divisor recuado 56.
/// Grupo vazio não é renderizado (devolve `None`).
pub fn grouped_list(label: &str, items: Vec<Widget>) -> Option<Widget> {
    if items.is_empty() {
        return None;
    }
    let mut children = vec![];
    for (idx, item) in items.into_iter().enumerate() {
        if idx > 0 {
            children.push(Widget::from(divider().height(1.0).indent(56.0)));
        }
        children.push(item);
    }
    Some(Widget::from(
        column()
            .cross_axis_alignment(CrossAxisAlignment::Stretch)
            .children([
                group_label(label),
                Widget::from(
                    clip_r_rect().border_radius(br(radius::CARD)).child(
                        container()
                            .decoration(
                                BoxDecoration::new()
                                    .color(Color::new(c::SURFACE))
                                    .border_radius(br(radius::CARD))
                                    .border(
                                        Border::new()
                                            .color(Color::new(c::OUTLINE_VARIANT))
                                            .width(1.0),
                                    ),
                            )
                            .child(
                                column()
                                    .cross_axis_alignment(CrossAxisAlignment::Stretch)
                                    .children(children),
                            ),
                    ),
                ),
            ]),
    ))
}

/// Chip de status: tinta 0.12 + texto w600 no tom (+ ícone opcional). Nunca só cor.
pub fn status_chip(label: impl Into<Dyn<String>>, tone: Tone, icon_name: Option<&str>) -> Widget {
    let mut children = vec![];
    if let Some(i) = icon_name {
        children.push(Widget::from(icon(i).size(14.0).color(tone.name())));
    }
    children.push(Widget::from(
        text(label).style(ts(MaterialTextStyle::LabelMedium).color(tone.name())),
    ));
    Widget::from(
        container()
            .padding(EdgeInsets::symmetric(space::XS, space::MD))
            .decoration(
                BoxDecoration::new()
                    .color(tone.tint(0.12))
                    .border_radius(br(radius::CONTROL)),
            )
            .child(
                row()
                    .main_axis_size(MainAxisSize::Min)
                    .spacing(space::XS)
                    .children(children),
            ),
    )
}

/// "?" ao lado do status: abre diálogo com significado, quem age e o próximo passo.
pub fn status_help(status: &str, meaning: &str, next_step: &str) -> Widget {
    icon_action(
        "help_outline",
        "O que significa este status?",
        info_dialog(status, &format!("{meaning}\n\nPróximo passo: {next_step}")),
    )
}

/// Banner: tinta 0.12 + ícone no tom + texto. Use só quando muda o que a pessoa faz.
pub fn banner(tone: Tone, message: impl Into<Dyn<String>>, title: Option<&str>) -> Widget {
    let icon_name = match tone {
        Tone::Success => "check_circle_outline",
        Tone::Warning => "warning_amber",
        Tone::Error => "error_outline",
        _ => "info_outline",
    };
    let mut texts = vec![];
    if let Some(t) = title {
        texts.push(Widget::from(
            text(t).style(ts(MaterialTextStyle::TitleSmall).color(tone.name())),
        ));
    }
    texts.push(Widget::from(txt(message, MaterialTextStyle::BodyMedium)));
    Widget::from(
        container()
            .padding(EdgeInsets::all(space::MD))
            .decoration(
                BoxDecoration::new()
                    .color(tone.tint(0.12))
                    .border_radius(br(radius::CONTROL)),
            )
            .child(
                row()
                    .cross_axis_alignment(CrossAxisAlignment::Start)
                    .spacing(space::MD)
                    .children([
                        Widget::from(icon(icon_name).size(size::ICON).color(tone.name())),
                        Widget::from(
                            expanded().child(
                                column()
                                    .cross_axis_alignment(CrossAxisAlignment::Start)
                                    .spacing(space::XXS)
                                    .children(texts),
                            ),
                        ),
                    ]),
            ),
    )
}

/// Resumo: rótulo ↔ valor; total depois do divisor em w800.
pub fn summary_block(rows: &[(&str, &str)], total: Option<(&str, &str)>) -> Widget {
    let line = |label: &str, value: &str| {
        Widget::from(row().children([
            Widget::from(expanded().child(muted(label, MaterialTextStyle::BodyMedium))),
            Widget::from(
                text(value).style(ts(MaterialTextStyle::BodyMedium).font_weight(FontWeight::W600)),
            ),
        ]))
    };
    let mut children: Vec<Widget> = rows.iter().map(|(l, v)| line(l, v)).collect();
    if let Some((l, v)) = total {
        children.push(Widget::from(divider().height(space::LG)));
        children.push(Widget::from(row().children([
            Widget::from(expanded().child(
                text(l).style(ts(MaterialTextStyle::TitleMedium).font_weight(FontWeight::W700)),
            )),
            Widget::from(money(v, MaterialTextStyle::TitleLarge)),
        ])));
    }
    Widget::from(
        app_card(
            column()
                .cross_axis_alignment(CrossAxisAlignment::Stretch)
                .spacing(space::SM)
                .children(children),
        )
        .flat(),
    )
}

/// Cartão de métrica: só com dado real; `delta` some sem período anterior.
pub fn metric_card(
    label: &str,
    value: &str,
    icon_name: &str,
    delta: Option<(&str, bool)>,
) -> Widget {
    let mut children = vec![stat_head(label, Some(icon_name)), stat_value(value)];
    if let Some((d, up)) = delta {
        children.push(Widget::from(row().children([status_chip(
            d,
            if up { Tone::Success } else { Tone::Error },
            Some(if up { "trending_up" } else { "trending_down" }),
        )])));
    }
    Widget::from(app_card(
        column()
            .cross_axis_alignment(CrossAxisAlignment::Stretch)
            .spacing(space::SM)
            .children(children),
    ))
}

/// Barra de ação inferior fixa: legenda opcional + até 2 botões, sombra para cima, safe area.
pub fn bottom_action_bar(
    primary: impl Into<Widget>,
    secondary: Option<Widget>,
    caption: Option<Widget>,
) -> Widget {
    let mut buttons = vec![];
    if let Some(s) = secondary {
        buttons.push(Widget::from(expanded().child(s)));
    }
    buttons.push(Widget::from(expanded().flex(2).child(primary.into())));
    let mut children = vec![];
    if let Some(cap) = caption {
        children.push(cap);
    }
    children.push(Widget::from(row().spacing(space::INLINE).children(buttons)));
    Widget::from(
        container()
            .decoration(
                BoxDecoration::new()
                    .color(Color::new(c::SURFACE))
                    .box_shadow(shadow_bar_up()),
            )
            .child(
                safe_area().top(false).child(
                    padding().padding(EdgeInsets::all(space::LG)).child(
                        column()
                            .main_axis_size(MainAxisSize::Min)
                            .cross_axis_alignment(CrossAxisAlignment::Stretch)
                            .spacing(space::SM)
                            .children(children),
                    ),
                ),
            ),
    )
}

// ───────────────────────────── entrada ─────────────────────────────

/// Campo do kit ligado a uma chave de estado (`bind`). `error_key` aponta para uma chave de texto
/// com o erro vindo do servidor (ex.: 422): aparece sob o campo quando não vazia.
pub struct Field {
    key: String,
    label: String,
    hint: Option<String>,
    help: Option<String>,
    prefix_icon: Option<String>,
    keyboard: Option<TextInputType>,
    obscure: bool,
    optional: bool,
    error_key: Option<String>,
    reveal_key: Option<String>,
}

pub fn field(state_key: &str, label: &str) -> Field {
    Field {
        key: state_key.into(),
        label: label.into(),
        hint: None,
        help: None,
        prefix_icon: None,
        keyboard: None,
        obscure: false,
        optional: false,
        error_key: None,
        reveal_key: None,
    }
}

impl Field {
    pub fn hint(mut self, h: &str) -> Self {
        self.hint = Some(h.into());
        self
    }
    pub fn help(mut self, h: &str) -> Self {
        self.help = Some(h.into());
        self
    }
    pub fn icon(mut self, i: &str) -> Self {
        self.prefix_icon = Some(i.into());
        self
    }
    pub fn keyboard(mut self, k: TextInputType) -> Self {
        self.keyboard = Some(k);
        self
    }
    pub fn obscure(mut self) -> Self {
        self.obscure = true;
        self
    }
    pub fn optional(mut self) -> Self {
        self.optional = true;
        self
    }
    pub fn error_key(mut self, k: &str) -> Self {
        self.error_key = Some(k.into());
        self
    }
    /// Campo secreto com botão "mostrar/ocultar" (alvo 48, tooltip). `state_key` é uma chave
    /// booleana da tela (declare-a em `Screen::state` com `false`): `true` mostra o texto.
    /// Substitui `obscure()`.
    pub fn reveal_toggle(mut self, state_key: &str) -> Self {
        self.reveal_key = Some(state_key.into());
        self
    }
}

impl From<Field> for Widget {
    fn from(f: Field) -> Self {
        let label = if f.optional {
            format!("{} (opcional)", f.label)
        } else {
            f.label
        };
        let mut deco = InputDecoration::new().label_text(label);
        if let Some(h) = f.hint {
            deco = deco.hint_text(h);
        }
        if let Some(i) = f.prefix_icon {
            deco = deco.prefix_icon(icon(i).size(size::ICON).color(c::ON_SURFACE_VARIANT));
        }
        let mut input = match &f.reveal_key {
            Some(k) => {
                let shown = Expr::from(StatePath::key(k.as_str()));
                deco = deco.suffix_icon(
                    icon_button()
                        .tooltip(Expr::cond(
                            shown.clone(),
                            Expr::text("Ocultar senha"),
                            Expr::text("Mostrar senha"),
                        ))
                        .icon(
                            icon(Expr::cond(
                                shown.clone(),
                                Expr::text("visibility_off"),
                                Expr::text("visibility"),
                            ))
                            .size(size::ICON)
                            .color(c::ON_SURFACE_VARIANT),
                        )
                        .on_pressed(toggle_state(k.as_str())),
                );
                text_field().decoration(deco).obscure_text(!shown)
            }
            None => text_field().decoration(deco).obscure_text(f.obscure),
        }
        .bind(f.key.as_str());
        if let Some(k) = f.keyboard {
            input = input.keyboard_type(k);
        }
        let mut children = vec![Widget::from(input)];
        let has_error = f
            .error_key
            .as_ref()
            .map(|k| Expr::length(StatePath::key(k.as_str())).gt(0));
        if let Some(k) = &f.error_key {
            children.push(Widget::from(
                padding()
                    .padding(EdgeInsets::only(space::LG, 0.0, 0.0, 0.0))
                    .child(
                        text(StatePath::key(k.as_str()))
                            .style(ts(MaterialTextStyle::BodySmall).color(Color::new(c::ERROR)))
                            .visible(has_error.clone().expect("error key")),
                    ),
            ));
        }
        if let Some(h) = f.help {
            let help = padding()
                .padding(EdgeInsets::only(space::LG, 0.0, 0.0, 0.0))
                .child(muted(h, MaterialTextStyle::BodySmall));
            children.push(match has_error {
                Some(e) => Widget::from(help.visible(!e)),
                None => Widget::from(help),
            });
        }
        Widget::from(
            column()
                .cross_axis_alignment(CrossAxisAlignment::Stretch)
                .spacing(space::XS)
                .children(children),
        )
    }
}

/// Filtro em chips ligado a uma chave de estado. Selecionado = `primaryContainer` + check + w600.
/// `on_change` roda depois de gravar a chave (ex.: recarregar a lista).
pub fn filter_chips(
    state_key: &str,
    options: &[(&str, &str)],
    on_change: Option<Action>,
) -> Widget {
    let chips = options.iter().map(|(value, label)| {
        let selected = Expr::from(StatePath::key(state_key)).eq_(Expr::text(*value));
        let mut actions = vec![Action::from(set_state(state_key, *value))];
        if let Some(a) = &on_change {
            actions.push(a.clone());
        }
        Widget::from(
            ink_well()
                .border_radius(br(radius::PILL))
                .on_tap(MultiAction::new().sync(true).actions(actions))
                .child(
                    container()
                        .padding(EdgeInsets::symmetric(space::SM, space::MD))
                        .decoration(
                            BoxDecoration::new()
                                .color(Expr::cond(
                                    selected.clone(),
                                    Expr::text(c::PRIMARY_CONTAINER),
                                    Expr::text(c::SURFACE_CONTAINER),
                                ))
                                .border_radius(br(radius::PILL)),
                        )
                        .child(
                            row()
                                .main_axis_size(MainAxisSize::Min)
                                .spacing(space::XS)
                                .children([
                                    Widget::from(
                                        sized_box()
                                            .child(
                                                icon("check")
                                                    .size(16.0)
                                                    .color(c::ON_PRIMARY_CONTAINER),
                                            )
                                            .visible(selected.clone()),
                                    ),
                                    Widget::from(text(*label).style(
                                        ts(MaterialTextStyle::LabelLarge).color(Expr::cond(
                                            selected,
                                            Expr::text(c::ON_PRIMARY_CONTAINER),
                                            Expr::text(c::ON_SURFACE_VARIANT),
                                        )),
                                    )),
                                ]),
                        ),
                ),
        )
    });
    Widget::from(
        wrap()
            .spacing(space::SM)
            .run_spacing(space::SM)
            .children(chips.collect::<Vec<_>>()),
    )
}

/// Progresso de etapas: "Etapa 2 de 3 · Horário" + barra fina.
pub fn step_progress(current: u32, total: u32, label: &str) -> Widget {
    Widget::from(
        column()
            .cross_axis_alignment(CrossAxisAlignment::Stretch)
            .spacing(space::SM)
            .children([
                Widget::from(muted(
                    format!("Etapa {current} de {total} · {label}"),
                    MaterialTextStyle::LabelMedium,
                )),
                Widget::from(
                    clip_r_rect().border_radius(br(radius::PILL)).child(
                        linear_progress_indicator()
                            .value(current as f64 / total as f64)
                            .min_height(4.0)
                            .color(Color::new(c::PRIMARY))
                            .background_color(Color::new(c::SURFACE_HIGH)),
                    ),
                ),
            ]),
    )
}

// ───────────────────────────── estados ─────────────────────────────

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum StateKind {
    Empty,
    EmptyFiltered,
    Error,
    Offline,
}

impl StateKind {
    fn look(self) -> (&'static str, Tone) {
        match self {
            StateKind::Empty => ("inbox", Tone::Primary),
            StateKind::EmptyFiltered => ("search_off", Tone::Neutral),
            StateKind::Error => ("error_outline", Tone::Error),
            StateKind::Offline => ("wifi_off", Tone::Error),
        }
    }
}

/// Estado centralizado: círculo 72 de tinta + ícone 34 + título + mensagem + ação.
pub fn state_view(
    kind: StateKind,
    title: &str,
    message: Option<&str>,
    action: Option<(&str, Action)>,
) -> Widget {
    let (icon_name, tone) = kind.look();
    let mut children = vec![
        Widget::from(
            container()
                .width(size::AVATAR_LG)
                .height(size::AVATAR_LG)
                .decoration(
                    BoxDecoration::new()
                        .color(tone.tint(0.12))
                        .shape(BoxShape::Circle),
                )
                .child(center().child(icon(icon_name).size(34.0).color(tone.name()))),
        ),
        gap(space::XL),
        Widget::from(txt(title, MaterialTextStyle::TitleMedium).text_align(TextAlign::Center)),
    ];
    if let Some(m) = message {
        children.push(gap(space::SM));
        children.push(Widget::from(
            muted(m, MaterialTextStyle::BodyMedium).text_align(TextAlign::Center),
        ));
    }
    if let Some((label, a)) = action {
        children.push(gap(space::XL2));
        let variant = if matches!(kind, StateKind::Error | StateKind::Offline) {
            Variant::Outline
        } else {
            Variant::Primary
        };
        children.push(Widget::from(
            app_button(label, a)
                .variant(variant)
                .size(BtnSize::Medium)
                .compact(),
        ));
    }
    Widget::from(
        padding().padding(EdgeInsets::all(space::XL2)).child(
            column()
                .main_axis_size(MainAxisSize::Min)
                .children(children),
        ),
    )
}

/// Estado compacto dentro de uma seção: ícone + texto apagado + ação ghost.
pub fn compact_state(kind: StateKind, message: &str, action: Option<(&str, Action)>) -> Widget {
    let (icon_name, tone) = kind.look();
    let mut children = vec![
        Widget::from(icon(icon_name).size(size::ICON).color(tone.name())),
        Widget::from(expanded().child(muted(message, MaterialTextStyle::BodyMedium))),
    ];
    if let Some((label, a)) = action {
        children.push(Widget::from(text_button().on_pressed(a).child(text(label))));
    }
    Widget::from(row().spacing(space::MD).children(children))
}

fn bone(width: Option<f64>, height: f64, r: f64) -> Widget {
    let mut b = container().height(height).decoration(
        BoxDecoration::new()
            .color(Tone::Primary.tint(0.08))
            .border_radius(br(r)),
    );
    if let Some(w) = width {
        b = b.width(w);
    }
    Widget::from(b)
}

fn bone_circle(d: f64) -> Widget {
    Widget::from(
        container().width(d).height(d).decoration(
            BoxDecoration::new()
                .color(Tone::Primary.tint(0.08))
                .shape(BoxShape::Circle),
        ),
    )
}

fn bone_lines(widths: &[f64], h: f64) -> Widget {
    Widget::from(
        column()
            .cross_axis_alignment(CrossAxisAlignment::Start)
            .spacing(space::SM)
            .children(
                widths
                    .iter()
                    .map(|w| bone(Some(*w), h, radius::SM))
                    .collect::<Vec<_>>(),
            ),
    )
}

/// Skeleton de itens: círculo 40 + 2 linhas (larguras alternadas).
pub fn skeleton_tiles(n: usize) -> Widget {
    let rows = (0..n).map(|i| {
        let w = if i % 2 == 0 {
            [160.0, 220.0]
        } else {
            [200.0, 140.0]
        };
        Widget::from(
            row()
                .spacing(space::MD)
                .children([bone_circle(size::AVATAR), bone_lines(&w, 12.0)]),
        )
    });
    Widget::from(
        column()
            .spacing(space::LG)
            .children(rows.collect::<Vec<_>>()),
    )
}

/// Skeleton de cartões: círculo 40, linhas 16/12 e pílula de "preço", na altura do cartão real.
pub fn skeleton_cards(n: usize) -> Widget {
    let cards = (0..n).map(|_| {
        Widget::from(
            app_card(row().spacing(space::MD).children([
                bone_circle(size::AVATAR),
                Widget::from(expanded().child(bone_lines(&[180.0, 120.0], 14.0))),
                bone(Some(64.0), 20.0, radius::CONTROL),
            ]))
            .flat(),
        )
    });
    Widget::from(
        column()
            .cross_axis_alignment(CrossAxisAlignment::Stretch)
            .spacing(space::MD)
            .children(cards.collect::<Vec<_>>()),
    )
}

/// Skeleton de formulário: rótulo 12×96 + caixa 52 por campo, botão 52 no fim.
pub fn skeleton_form(fields: usize) -> Widget {
    let mut children: Vec<Widget> = (0..fields)
        .map(|_| {
            Widget::from(
                column()
                    .cross_axis_alignment(CrossAxisAlignment::Start)
                    .spacing(space::SM)
                    .children([
                        bone(Some(96.0), 12.0, radius::SM),
                        bone(None, size::FIELD, radius::CONTROL),
                    ]),
            )
        })
        .collect();
    children.push(gap(space::LG));
    children.push(bone(None, size::BUTTON_LG, radius::CONTROL));
    Widget::from(
        column()
            .cross_axis_alignment(CrossAxisAlignment::Stretch)
            .spacing(space::LG)
            .children(children),
    )
}

/// Skeleton de detalhe: círculo 72, título, subtítulo e dois blocos.
pub fn skeleton_detail() -> Widget {
    Widget::from(
        column()
            .cross_axis_alignment(CrossAxisAlignment::Stretch)
            .spacing(space::LG)
            .children([
                Widget::from(row().spacing(space::LG).children([
                    bone_circle(size::AVATAR_LG),
                    bone_lines(&[180.0, 120.0], 16.0),
                ])),
                bone(None, 96.0, radius::CARD),
                bone(None, 96.0, radius::CARD),
            ]),
    )
}

// ───────────────────────────── feedback ─────────────────────────────

/// Toast flutuante no tom, com ícone. Sucesso no particípio: "Agendamento cancelado".
pub fn feedback(tone: Tone, message: &str) -> Action {
    // Fundo sólido do tom; texto com contraste (no escuro os tons de status são claros).
    let on_status = if tokens::ACTIVE.dark {
        "#1C1E21"
    } else {
        "#FFFFFF"
    };
    let (icon_name, bg, fg) = match tone {
        Tone::Success => ("check_circle", tokens::ACTIVE.success.css(), on_status),
        Tone::Warning => ("warning_amber", tokens::ACTIVE.warning.css(), on_status),
        Tone::Error => ("error", c::ERROR.to_string(), c::ON_ERROR),
        _ => (
            "info",
            c::INVERSE_SURFACE.to_string(),
            c::ON_INVERSE_SURFACE,
        ),
    };
    Action::from(
        snack_bar(row().spacing(space::MD).children([
            Widget::from(icon(icon_name).size(size::ICON).color(fg)),
            Widget::from(expanded().child(
                text(message).style(ts(MaterialTextStyle::BodyMedium).color(Color::new(fg))),
            )),
        ]))
        .behavior(SnackBarBehavior::Floating)
        .background_color(bg)
        .shape(rounded(radius::CONTROL)),
    )
}

fn pop() -> Action {
    Action::from(navigate().navigation_style(NavigationStyle::Pop))
}

/// Diálogo informativo com um botão "Entendi".
pub fn info_dialog(title: &str, body: &str) -> Action {
    Action::from(
        dialog().widget(
            alert_dialog()
                .shape(rounded(radius::CARD))
                .title(txt(title, MaterialTextStyle::HeadlineSmall))
                .content(muted(body, MaterialTextStyle::BodyMedium))
                .actions([Widget::from(
                    text_button().on_pressed(pop()).child(text("Entendi")),
                )]),
        ),
    )
}

/// Confirmação destrutiva: título = ação?, texto = consequência, "Voltar" + verbo repetido.
pub fn confirm_destructive(
    title: &str,
    consequence: &str,
    confirm_label: &str,
    on_confirm: impl Into<Action>,
) -> Action {
    let confirm = MultiAction::new()
        .sync(true)
        .actions(vec![pop(), on_confirm.into()]);
    Action::from(
        dialog().widget(
            alert_dialog()
                .shape(rounded(radius::CARD))
                .title(txt(title, MaterialTextStyle::HeadlineSmall))
                .content(muted(consequence, MaterialTextStyle::BodyMedium))
                .actions([
                    Widget::from(text_button().on_pressed(pop()).child(text("Voltar"))),
                    Widget::from(
                        app_button(confirm_label, confirm)
                            .variant(Variant::Danger)
                            .size(BtnSize::Medium)
                            .compact(),
                    ),
                ]),
        ),
    )
}

/// Bottom sheet: alça (tema), título, conteúdo, topo raio 20, por cima da navegação.
pub fn sheet(title: &str, content: impl IntoIterator<Item = Widget>) -> Action {
    let mut children = vec![Widget::from(txt(title, MaterialTextStyle::HeadlineSmall))];
    children.extend(content);
    Action::from(
        modal_bottom_sheet()
            .use_root_navigator(true)
            .is_scroll_controlled(true)
            .show_drag_handle(true)
            .widget(
                safe_area().child(
                    padding()
                        .padding(EdgeInsets::only(space::LG, 0.0, space::LG, space::LG))
                        .child(
                            column()
                                .main_axis_size(MainAxisSize::Min)
                                .cross_axis_alignment(CrossAxisAlignment::Stretch)
                                .spacing(space::LG)
                                .children(children),
                        ),
                ),
            ),
    )
}

// ───────────────────────────── regiões assíncronas ─────────────────────────────

/// Seção renderizada pelo servidor: o BFF expõe um endpoint que devolve o widget da seção já com
/// dados reais; aqui só declaramos skeleton e erro compacto. Uma seção falha sem apagar a tela.
pub fn remote_section(request: NetworkRequest, skeleton: Widget, error_message: &str) -> Widget {
    Widget::from(
        network_widget(request)
            .loading_widget(skeleton)
            .error_widget(compact_state(StateKind::Error, error_message, None)),
    )
}

/// Chaves de estado de uma região carregada no cliente: `<p>Items`, `<p>Loading`, `<p>Failed`.
pub struct AsyncKeys {
    pub items: String,
    pub loading: String,
    pub failed: String,
}

impl AsyncKeys {
    pub fn new(prefix: &str) -> Self {
        Self {
            items: format!("{prefix}Items"),
            loading: format!("{prefix}Loading"),
            failed: format!("{prefix}Failed"),
        }
    }
    /// Declara as três chaves (começa carregando).
    pub fn declare(&self, state: StateBlock) -> StateBlock {
        state
            .with(self.items.as_str(), Data::List(vec![]))
            .with(self.loading.as_str(), true)
            .with(self.failed.as_str(), false)
    }
    /// Requisição que preenche a lista a partir de `body.<items_field>`; loading encerra no `on_finally`.
    pub fn load(&self, url: impl Into<Dyn<String>>, items_field: &str) -> Action {
        Action::from(
            NetworkRequest::new(url)
                .method(Method::Get)
                .request_key(self.items.as_str())
                .on_start(Action::from(
                    set_state(self.loading.as_str(), true).and(self.failed.as_str(), false),
                ))
                .on_success(Action::from(set_state(
                    self.items.as_str(),
                    StatePath::response().field("body").field(items_field),
                )))
                .on_error(Action::from(set_state(self.failed.as_str(), true)))
                .on_finally(Action::from(set_state(self.loading.as_str(), false))),
        )
    }
    fn loading(&self) -> Expr {
        Expr::from(StatePath::key(self.loading.as_str()))
    }
    fn failed(&self) -> Expr {
        Expr::from(StatePath::key(self.failed.as_str()))
    }
    fn empty(&self) -> Expr {
        Expr::length(StatePath::key(self.items.as_str())).eq_(0)
    }
    /// Os 4 estados, mutuamente exclusivos: skeleton | erro | vazio | conteúdo.
    pub fn states(
        &self,
        skeleton: Widget,
        error: Widget,
        empty: Widget,
        content: Widget,
    ) -> Widget {
        let idle = !self.loading();
        let ok = idle.clone().and(!self.failed());
        Widget::from(
            column()
                .cross_axis_alignment(CrossAxisAlignment::Stretch)
                .children([
                    Widget::from(sized_box().child(skeleton).visible(self.loading())),
                    Widget::from(sized_box().child(error).visible(idle.and(self.failed()))),
                    Widget::from(
                        sized_box()
                            .child(empty)
                            .visible(ok.clone().and(self.empty())),
                    ),
                    Widget::from(sized_box().child(content).visible(ok.and(!self.empty()))),
                ]),
        )
    }
    pub fn items_path(&self) -> StatePath {
        StatePath::key(self.items.as_str())
    }
}

// ───────────────────────────── status, envio e recarga ─────────────────────────────

/// Um valor de status do contrato e como ele aparece (texto + tom + ícone; nunca só cor).
#[derive(Debug, Clone, Copy)]
pub struct StatusCase {
    pub value: &'static str,
    pub label: &'static str,
    pub tone: Tone,
    pub icon: Option<&'static str>,
}

/// Chip de status escolhido no cliente a partir de um valor cru (ex.: `item.status`): um
/// `status_chip` por caso, só o que casa fica visível. Valor desconhecido não mostra nada.
/// Fica numa coluna mínima para que os casos ocultos não somem `spacing` na linha do pai.
pub fn status_chip_for(value: impl Into<Expr>, cases: &[StatusCase]) -> Widget {
    let v: Expr = value.into();
    Widget::from(
        column()
            .main_axis_size(MainAxisSize::Min)
            .cross_axis_alignment(CrossAxisAlignment::End)
            .children(
                cases
                    .iter()
                    .map(|s| {
                        Widget::from(
                            sized_box()
                                .child(status_chip(s.label, s.tone, s.icon))
                                .visible(v.clone().eq_(Expr::text(s.value))),
                        )
                    })
                    .collect::<Vec<_>>(),
            ),
    )
}

/// Área de envio de formulário: 32 antes do botão (o `Screen` já dá 24, aqui entram os 8 que
/// faltam), primária e, opcionalmente, uma secundária `Ghost`/`Outline` logo abaixo.
pub fn form_actions(primary: impl Into<Widget>, secondary: Option<Widget>) -> Widget {
    let mut children = vec![primary.into()];
    children.extend(secondary);
    Widget::from(
        padding()
            .padding(EdgeInsets::only(
                0.0,
                space::BEFORE_SUBMIT - space::SECTION,
                0.0,
                0.0,
            ))
            .child(
                column()
                    .cross_axis_alignment(CrossAxisAlignment::Stretch)
                    .spacing(space::SM)
                    .children(children),
            ),
    )
}

impl AsyncKeys {
    /// Recarga silenciosa (ex.: ao voltar do detalhe): não liga o skeleton; troca a lista só se
    /// der certo e mantém a lista atual se falhar. Mesma `request_key` da carga normal.
    pub fn refresh(&self, url: impl Into<Dyn<String>>, items_field: &str) -> Action {
        Action::from(
            NetworkRequest::new(url)
                .method(Method::Get)
                .request_key(self.items.as_str())
                .on_success(Action::from(
                    set_state(
                        self.items.as_str(),
                        StatePath::response().field("body").field(items_field),
                    )
                    .and(self.failed.as_str(), false),
                )),
        )
    }
}

// ───────────────────────────── expressão ─────────────────────────────

/// Rótulo "eyebrow": CAIXA ALTA 11, w700, espaçamento 1.0, apagado. Dá o tom editorial a
/// indicadores, cabeçalhos de tabela, pares rótulo/valor e acima de títulos grandes.
pub fn eyebrow(label: &str) -> Text {
    text(label.to_uppercase()).style(
        CustomTextStyle::new()
            .font_size(11.0)
            .font_weight(FontWeight::W700)
            .letter_spacing(1.0)
            .height(1.2)
            .color(Color::new(c::ON_SURFACE_VARIANT)),
    )
}

/// Caixa de ícone: quadrado arredondado de tinta (o par "quadrado" do `icon_avatar`).
fn icon_box(icon_name: &str, tone: Tone) -> Widget {
    Widget::from(
        container()
            .width(36.0)
            .height(36.0)
            .decoration(
                BoxDecoration::new()
                    .color(tone.tint(0.12))
                    .border_radius(br(radius::CONTROL)),
            )
            .child(center().child(icon(icon_name).size(size::ICON).color(tone.name()))),
    )
}

fn stat_head(label: &str, icon_name: Option<&str>) -> Widget {
    let mut head = vec![Widget::from(expanded().child(eyebrow(label)))];
    if let Some(name) = icon_name {
        head.push(icon_box(name, Tone::Primary));
    }
    Widget::from(
        row()
            .cross_axis_alignment(CrossAxisAlignment::Center)
            .spacing(space::SM)
            .children(head),
    )
}

/// Número herói: `displaySmall` (fonte de título) w800, uma linha.
fn stat_value(value: impl Into<Dyn<String>>) -> Widget {
    Widget::from(
        text(value)
            .style(ts(MaterialTextStyle::DisplaySmall).font_weight(FontWeight::W800))
            .max_lines(1)
            .overflow(TextOverflow::Ellipsis),
    )
}

/// Indicador: eyebrow + caixa de ícone no topo, número grande embaixo. O contraste de escala
/// (11 → 28) é o que dá hierarquia; só número que o contrato devolve.
pub fn stat_card(label: &str, value: impl Into<Dyn<String>>, icon_name: Option<&str>) -> Widget {
    Widget::from(app_card(
        column()
            .cross_axis_alignment(CrossAxisAlignment::Stretch)
            .spacing(space::SM)
            .children([stat_head(label, icon_name), stat_value(value)]),
    ))
}

/// Grade de colunas iguais (indicadores, atalhos, pares). `columns` é fixo por resposta: 2 em
/// tela estreita, 3–4 em tela larga (o Stac v1 não tem breakpoint; o BFF escolhe pelo canal).
pub fn stat_grid(columns: usize, cards: Vec<Widget>) -> Widget {
    let columns = columns.max(1);
    let mut rows = Vec::new();
    let mut cells = cards.into_iter().peekable();
    while cells.peek().is_some() {
        let mut line: Vec<Widget> = cells
            .by_ref()
            .take(columns)
            .map(|cell| Widget::from(expanded().child(cell)))
            .collect();
        while line.len() < columns {
            line.push(Widget::from(expanded().child(sized_box())));
        }
        rows.push(Widget::from(
            row()
                .cross_axis_alignment(CrossAxisAlignment::Start)
                .spacing(space::MD)
                .children(line),
        ));
    }
    Widget::from(
        column()
            .cross_axis_alignment(CrossAxisAlignment::Stretch)
            .spacing(space::MD)
            .children(rows),
    )
}

fn on_inverse(role: MaterialTextStyle, alpha: f64) -> ThemeTextStyle {
    ts(role).color(Color::new(c::ON_INVERSE_SURFACE).with_opacity(alpha))
}

/// Cartão herói em superfície invertida: a âncora visual da tela (no máximo um por vista).
/// Escuro sobre tema claro e claro sobre tema escuro; ação na cor `inversePrimary`.
pub struct HeroCard {
    title: String,
    eyebrow: Option<String>,
    body: Option<String>,
    action: Option<(String, Action)>,
}

pub fn hero_card(title: impl Into<String>) -> HeroCard {
    HeroCard {
        title: title.into(),
        eyebrow: None,
        body: None,
        action: None,
    }
}

impl HeroCard {
    pub fn eyebrow(mut self, label: &str) -> Self {
        self.eyebrow = Some(label.to_string());
        self
    }
    pub fn body(mut self, body: &str) -> Self {
        self.body = Some(body.to_string());
        self
    }
    pub fn action(mut self, label: &str, action: impl Into<Action>) -> Self {
        self.action = Some((label.to_string(), action.into()));
        self
    }
}

impl From<HeroCard> for Widget {
    fn from(hero: HeroCard) -> Self {
        let mut children = Vec::new();
        if let Some(label) = hero.eyebrow {
            children.push(Widget::from(
                text(label.to_uppercase()).style(
                    CustomTextStyle::new()
                        .font_size(11.0)
                        .font_weight(FontWeight::W700)
                        .letter_spacing(1.0)
                        .color(Color::new(c::INVERSE_PRIMARY)),
                ),
            ));
        }
        children.push(Widget::from(
            text(hero.title).style(on_inverse(MaterialTextStyle::HeadlineSmall, 1.0)),
        ));
        if let Some(body) = hero.body {
            children.push(Widget::from(
                text(body).style(on_inverse(MaterialTextStyle::BodyMedium, 0.8)),
            ));
        }
        if let Some((label, action)) = hero.action {
            children.push(gap(space::XS));
            children.push(Widget::from(
                row().children([Widget::from(
                    filled_button()
                        .on_pressed(action)
                        .style(
                            ButtonStyle::new()
                                .background_color(Color::new(c::INVERSE_PRIMARY))
                                .foreground_color(Color::new(c::INVERSE_SURFACE))
                                .minimum_size(Size::new(64.0, size::BUTTON_SM))
                                .shape(rounded(radius::CONTROL)),
                        )
                        .child(text(label)),
                )]),
            ));
        }
        Widget::from(
            container()
                .padding(EdgeInsets::all(space::XL2))
                .decoration(
                    BoxDecoration::new()
                        .color(Color::new(c::INVERSE_SURFACE))
                        .border_radius(br(radius::PANEL))
                        .box_shadow(shadow_panel()),
                )
                .child(
                    column()
                        .cross_axis_alignment(CrossAxisAlignment::Start)
                        .spacing(space::SM)
                        .children(children),
                ),
        )
    }
}

/// Par rótulo/valor de um registro: eyebrow + valor.
pub fn field_pair(label: &str, value: impl Into<Dyn<String>>) -> Widget {
    Widget::from(
        column()
            .cross_axis_alignment(CrossAxisAlignment::Start)
            .spacing(space::XXS)
            .children([
                Widget::from(eyebrow(label)),
                Widget::from(txt(value, MaterialTextStyle::BodyMedium)),
            ]),
    )
}

/// Pares rótulo/valor em colunas (detalhe de registro, cabeçalho de painel).
pub fn field_grid(columns: usize, pairs: &[(&str, &str)]) -> Widget {
    stat_grid(
        columns,
        pairs
            .iter()
            .map(|(label, value)| field_pair(label, *value))
            .collect(),
    )
}

/// Primeira célula de uma linha: avatar + nome + apoio.
pub fn identity_cell(name: &str, subtitle: Option<&str>) -> Widget {
    let mut lines = vec![Widget::from(
        txt(name, MaterialTextStyle::TitleSmall)
            .max_lines(1)
            .overflow(TextOverflow::Ellipsis),
    )];
    if let Some(sub) = subtitle {
        lines.push(Widget::from(
            muted(sub, MaterialTextStyle::BodySmall)
                .max_lines(1)
                .overflow(TextOverflow::Ellipsis),
        ));
    }
    Widget::from(
        row().spacing(space::MD).children([
            avatar(name, None, 36.0),
            Widget::from(
                expanded().child(
                    column()
                        .cross_axis_alignment(CrossAxisAlignment::Start)
                        .children(lines),
                ),
            ),
        ]),
    )
}

// ───────────────────────────── acesso ─────────────────────────────

/// Tela de acesso (login, recuperar senha, convite, escolha de contexto): sem app bar, fundo
/// com véu da marca em gradiente, painel central flutuante. É a primeira impressão do produto.
pub struct AuthScreen {
    title: String,
    badge: Option<String>,
    subtitle: Option<String>,
    logo: Option<(String, String)>,
    footer: Option<String>,
    children: Vec<Widget>,
    state: Option<StateBlock>,
    on_init: Vec<Action>,
}

impl AuthScreen {
    pub fn new(title: impl Into<String>) -> Self {
        Self {
            title: title.into(),
            badge: None,
            subtitle: None,
            logo: None,
            footer: None,
            children: Vec::new(),
            state: None,
            on_init: Vec::new(),
        }
    }
    /// Selo em pílula acima do título (nome do painel ou do ambiente).
    pub fn badge(mut self, label: &str) -> Self {
        self.badge = Some(label.to_string());
        self
    }
    pub fn subtitle(mut self, subtitle: &str) -> Self {
        self.subtitle = Some(subtitle.to_string());
        self
    }
    /// Logo por URL absoluta, com o nome lido pelo leitor de tela.
    pub fn logo(mut self, url: &str, semantic_label: &str) -> Self {
        self.logo = Some((url.to_string(), semantic_label.to_string()));
        self
    }
    pub fn footer(mut self, footer: &str) -> Self {
        self.footer = Some(footer.to_string());
        self
    }
    pub fn children(mut self, children: impl IntoIterator<Item = Widget>) -> Self {
        self.children = children.into_iter().collect();
        self
    }
    pub fn state(mut self, state: StateBlock) -> Self {
        self.state = Some(state);
        self
    }
    pub fn on_init(mut self, actions: impl IntoIterator<Item = Action>) -> Self {
        self.on_init = actions.into_iter().collect();
        self
    }
}

impl From<AuthScreen> for Widget {
    fn from(s: AuthScreen) -> Self {
        let centered = |w: Widget| {
            Widget::from(
                row()
                    .main_axis_alignment(MainAxisAlignment::Center)
                    .children([w]),
            )
        };
        let mut head = Vec::new();
        if let Some((url, label)) = s.logo {
            head.push(centered(Widget::from(
                image(url)
                    .height(72.0)
                    .fit(BoxFit::Contain)
                    .semantic_label(label),
            )));
        }
        if let Some(badge) = s.badge {
            head.push(centered(Widget::from(
                container()
                    .padding(EdgeInsets::symmetric(space::XS, space::LG))
                    .decoration(
                        BoxDecoration::new()
                            .color(Tone::Primary.tint(0.12))
                            .border_radius(br(radius::PILL)),
                    )
                    .child(
                        text(badge.to_uppercase()).style(
                            CustomTextStyle::new()
                                .font_size(11.0)
                                .font_weight(FontWeight::W700)
                                .letter_spacing(1.0)
                                .color(Color::new(c::PRIMARY)),
                        ),
                    ),
            )));
        }
        head.push(Widget::from(
            txt(s.title, MaterialTextStyle::HeadlineMedium).text_align(TextAlign::Center),
        ));
        if let Some(subtitle) = s.subtitle {
            head.push(Widget::from(
                muted(subtitle, MaterialTextStyle::BodyMedium).text_align(TextAlign::Center),
            ));
        }
        let mut panel = vec![
            Widget::from(
                column()
                    .cross_axis_alignment(CrossAxisAlignment::Stretch)
                    .spacing(space::MD)
                    .children(head),
            ),
            Widget::from(
                column()
                    .cross_axis_alignment(CrossAxisAlignment::Stretch)
                    .spacing(space::LG)
                    .children(s.children),
            ),
        ];
        if let Some(footer) = s.footer {
            panel.push(Widget::from(
                muted(footer, MaterialTextStyle::BodySmall).text_align(TextAlign::Center),
            ));
        }
        let card = container()
            .constraints(BoxConstraints::new().max_width(size::MAX_AUTH))
            .padding(EdgeInsets::all(space::XL3))
            .decoration(
                BoxDecoration::new()
                    .color(Color::new(c::SURFACE))
                    .border_radius(br(radius::PANEL))
                    .border(
                        Border::new()
                            .color(Color::new(c::OUTLINE_VARIANT))
                            .width(1.0),
                    )
                    .box_shadow(shadow_panel()),
            )
            .child(
                column()
                    .cross_axis_alignment(CrossAxisAlignment::Stretch)
                    .spacing(space::XL3)
                    .children(panel),
            );
        // Véu da marca: a cor entra como tinta em gradiente, nunca como fundo sólido.
        let veil = BoxDecoration::new().gradient(
            Gradient::new()
                .gradient_type(GradientType::Linear)
                .begin(Alignment::TopLeft)
                .end(Alignment::BottomRight)
                .colors(vec![
                    Tone::Primary.tint(0.18),
                    Tone::Primary.tint(0.03),
                    Tone::Secondary.tint(0.12),
                ]),
        );
        let body = container().decoration(veil).child(
            safe_area().child(
                center().child(
                    single_child_scroll_view()
                        .child(padding().padding(EdgeInsets::all(space::XL)).child(card)),
                ),
            ),
        );
        let mut sc = scaffold().body(body);
        if let Some(st) = s.state {
            sc = sc.state(st);
        }
        if !s.on_init.is_empty() {
            sc = sc.on_init(s.on_init);
        }
        Widget::from(sc)
    }
}

// ───────────────────────────── navegação ─────────────────────────────

/// Aba da navegação inferior flutuante. O rótulo vai no tooltip e no leitor de tela.
#[derive(Clone)]
pub struct NavTab {
    icon: String,
    selected_icon: String,
    label: String,
    action: Action,
}

impl NavTab {
    pub fn new(icon: &str, selected_icon: &str, label: &str, action: impl Into<Action>) -> Self {
        Self {
            icon: icon.to_string(),
            selected_icon: selected_icon.to_string(),
            label: label.to_string(),
            action: action.into(),
        }
    }
}

/// Navegação inferior flutuante em pílula (3 a 5 abas, só ícones): barra em superfície
/// invertida, aba atual num círculo sólido da cor de ação com o ícone preenchido. Use em
/// `Screen::bottom_bar`; a aba atual é decidida pelo BFF em cada tela.
pub fn floating_nav(tabs: &[NavTab], current: usize) -> Widget {
    let buttons = tabs.iter().enumerate().map(|(index, tab)| {
        let selected = index == current;
        let (fill, ink, name) = if selected {
            (
                Color::new(c::INVERSE_PRIMARY),
                c::INVERSE_SURFACE.to_string(),
                tab.selected_icon.as_str(),
            )
        } else {
            (
                Color::new(c::ON_INVERSE_SURFACE).with_opacity(0.08),
                format!("{}@85", c::ON_INVERSE_SURFACE),
                tab.icon.as_str(),
            )
        };
        Widget::from(
            expanded().child(
                center().child(
                    tooltip().message(tab.label.as_str()).child(
                        ink_well()
                            .border_radius(br(radius::PILL))
                            .on_tap(tab.action.clone())
                            .child(
                                container()
                                    .width(size::NAV_ITEM)
                                    .height(size::NAV_ITEM)
                                    .decoration(
                                        BoxDecoration::new().color(fill).shape(BoxShape::Circle),
                                    )
                                    .child(
                                        center().child(
                                            icon(name)
                                                .size(size::ICON_ACTION)
                                                .color(ink)
                                                .semantic_label(tab.label.as_str()),
                                        ),
                                    ),
                            ),
                    ),
                ),
            ),
        )
    });
    Widget::from(
        safe_area().top(false).child(
            container()
                .height(size::FLOATING_NAV)
                .margin(EdgeInsets::only(space::LG, 0.0, space::LG, space::MD))
                .padding(EdgeInsets::symmetric(0.0, space::SM))
                .decoration(
                    BoxDecoration::new()
                        .color(Color::new(c::INVERSE_SURFACE))
                        .border_radius(br(radius::PILL))
                        .box_shadow(shadow_panel()),
                )
                .child(row().children(buttons.collect::<Vec<_>>())),
        ),
    )
}

// ───────────────────────────── tela larga ─────────────────────────────

/// Item do menu lateral. `key` identifica a entrada atual (`WideScreen::current`).
#[derive(Clone)]
pub struct NavEntry {
    key: String,
    icon: String,
    label: String,
    action: Action,
    count: Option<u32>,
}

impl NavEntry {
    pub fn new(key: &str, icon: &str, label: &str, action: impl Into<Action>) -> Self {
        Self {
            key: key.to_string(),
            icon: icon.to_string(),
            label: label.to_string(),
            action: action.into(),
            count: None,
        }
    }
    /// Contador ao lado do nome (pendências reais); zero some.
    pub fn count(mut self, count: u32) -> Self {
        self.count = Some(count).filter(|n| *n > 0);
        self
    }
}

/// Grupo do menu lateral; título opcional em eyebrow. Grupo sem itens some.
#[derive(Clone)]
pub struct NavGroup {
    title: Option<String>,
    entries: Vec<NavEntry>,
}

impl NavGroup {
    pub fn new(title: Option<&str>, entries: Vec<NavEntry>) -> Self {
        Self {
            title: title.map(str::to_string),
            entries,
        }
    }
}

fn side_label(label: &str) -> Text {
    text(label.to_uppercase()).style(
        CustomTextStyle::new()
            .font_size(11.0)
            .font_weight(FontWeight::W700)
            .letter_spacing(1.0)
            .color(Color::new(c::ON_INVERSE_SURFACE).with_opacity(0.6)),
    )
}

fn side_entry(entry: &NavEntry, selected: bool) -> Widget {
    let mut line =
        vec![
            Widget::from(container().width(3.0).height(size::NAV_ITEM).color(
                Color::new(c::INVERSE_PRIMARY).with_opacity(if selected { 1.0 } else { 0.0 }),
            )),
            Widget::from(sized_box().width(space::XL - 3.0)),
            Widget::from(icon(entry.icon.as_str()).size(size::ICON).color(format!(
                "{}@{}",
                c::ON_INVERSE_SURFACE,
                if selected { 100 } else { 70 }
            ))),
            Widget::from(sized_box().width(space::MD)),
            Widget::from(
                expanded().child(
                    text(entry.label.as_str())
                        .style(
                            on_inverse(
                                MaterialTextStyle::BodyMedium,
                                if selected { 1.0 } else { 0.85 },
                            )
                            .font_weight(if selected {
                                FontWeight::W600
                            } else {
                                FontWeight::W500
                            }),
                        )
                        .max_lines(1)
                        .overflow(TextOverflow::Ellipsis),
                ),
            ),
        ];
    if let Some(count) = entry.count {
        line.push(Widget::from(
            container()
                .padding(EdgeInsets::symmetric(space::XXS, space::SM))
                .decoration(
                    BoxDecoration::new()
                        .color(Color::new(c::ON_INVERSE_SURFACE).with_opacity(0.14))
                        .border_radius(br(radius::PILL)),
                )
                .child(text(count.to_string()).style(
                    on_inverse(MaterialTextStyle::LabelMedium, 1.0).font_weight(FontWeight::W700),
                )),
        ));
    }
    line.push(Widget::from(sized_box().width(space::LG)));
    Widget::from(
        ink_well().on_tap(entry.action.clone()).child(
            container()
                .height(size::NAV_ITEM)
                .color(Color::new(c::ON_INVERSE_SURFACE).with_opacity(if selected {
                    0.08
                } else {
                    0.0
                }))
                .child(
                    row()
                        .cross_axis_alignment(CrossAxisAlignment::Center)
                        .children(line),
                ),
        ),
    )
}

/// Botão de ícone do rodapé do menu lateral (trocar contexto, sair): ícone claro sobre a
/// superfície invertida, tooltip obrigatório.
pub fn side_action(icon_name: &str, tooltip: &str, on_pressed: impl Into<Action>) -> Widget {
    Widget::from(
        icon_button()
            .tooltip(tooltip)
            .icon(
                icon(icon_name)
                    .size(size::ICON)
                    .color(format!("{}@85", c::ON_INVERSE_SURFACE)),
            )
            .on_pressed(on_pressed),
    )
}

/// Cabeçalho de página em tela larga: título grande + apoio à esquerda, ações à direita
/// (a primária da página mora aqui).
pub fn page_header(title: &str, description: Option<&str>, actions: Vec<Widget>) -> Widget {
    let mut lines = vec![Widget::from(txt(title, MaterialTextStyle::HeadlineMedium))];
    if let Some(d) = description {
        lines.push(Widget::from(muted(d, MaterialTextStyle::BodyMedium)));
    }
    let mut children = vec![Widget::from(
        expanded().child(
            column()
                .cross_axis_alignment(CrossAxisAlignment::Start)
                .spacing(space::XS)
                .children(lines),
        ),
    )];
    if !actions.is_empty() {
        children.push(Widget::from(
            row()
                .main_axis_size(MainAxisSize::Min)
                .spacing(space::SM)
                .children(actions),
        ));
    }
    Widget::from(
        row()
            .cross_axis_alignment(CrossAxisAlignment::Start)
            .spacing(space::LG)
            .children(children),
    )
}

/// Shell de tela larga (web, desktop, tablet deitado): menu lateral em superfície invertida
/// (marca, grupos, conta no rodapé) + conteúdo com cabeçalho de página e largura máxima.
/// O menu é orientação, não autorização. Em tela estreita use `Screen` (o BFF escolhe o shell
/// pelo canal: o Stac v1 não tem breakpoint).
pub struct WideScreen {
    title: String,
    description: Option<String>,
    brand: Option<String>,
    logo: Option<(String, String)>,
    nav: Vec<NavGroup>,
    current: Option<String>,
    account: Option<(String, Option<String>)>,
    account_actions: Vec<Widget>,
    actions: Vec<Widget>,
    children: Vec<Widget>,
    max_width: f64,
    state: Option<StateBlock>,
    on_init: Vec<Action>,
}

impl WideScreen {
    pub fn new(title: impl Into<String>) -> Self {
        Self {
            title: title.into(),
            description: None,
            brand: None,
            logo: None,
            nav: Vec::new(),
            current: None,
            account: None,
            account_actions: Vec::new(),
            actions: Vec::new(),
            children: Vec::new(),
            max_width: size::MAX_WIDE,
            state: None,
            on_init: Vec::new(),
        }
    }
    /// Nome do produto/painel no topo do menu.
    pub fn brand(mut self, label: &str) -> Self {
        self.brand = Some(label.to_string());
        self
    }
    /// Logo (versão para fundo escuro no tema claro) por URL absoluta.
    pub fn logo(mut self, url: &str, semantic_label: &str) -> Self {
        self.logo = Some((url.to_string(), semantic_label.to_string()));
        self
    }
    pub fn nav(mut self, groups: Vec<NavGroup>) -> Self {
        self.nav = groups;
        self
    }
    /// `key` da entrada atual do menu.
    pub fn current(mut self, key: &str) -> Self {
        self.current = Some(key.to_string());
        self
    }
    /// Rodapé do menu: linha forte (pessoa ou contexto) e apoio.
    pub fn account(mut self, name: &str, caption: Option<&str>) -> Self {
        self.account = Some((name.to_string(), caption.map(str::to_string)));
        self
    }
    /// Botões do rodapé, feitos com `side_action` (trocar contexto, sair).
    pub fn account_actions(mut self, actions: impl IntoIterator<Item = Widget>) -> Self {
        self.account_actions = actions.into_iter().collect();
        self
    }
    pub fn description(mut self, description: &str) -> Self {
        self.description = Some(description.to_string());
        self
    }
    /// Ações do cabeçalho da página (a primária fica aqui).
    pub fn actions(mut self, actions: impl IntoIterator<Item = Widget>) -> Self {
        self.actions = actions.into_iter().collect();
        self
    }
    pub fn children(mut self, children: impl IntoIterator<Item = Widget>) -> Self {
        self.children = children.into_iter().collect();
        self
    }
    /// `size::MAX_WIDE` (padrão, tabela/painel) ou `size::MAX_READ` (formulário/leitura).
    pub fn max_width(mut self, max_width: f64) -> Self {
        self.max_width = max_width;
        self
    }
    pub fn state(mut self, state: StateBlock) -> Self {
        self.state = Some(state);
        self
    }
    pub fn on_init(mut self, actions: impl IntoIterator<Item = Action>) -> Self {
        self.on_init = actions.into_iter().collect();
        self
    }
}

impl From<WideScreen> for Widget {
    fn from(s: WideScreen) -> Self {
        let rule = || {
            Widget::from(
                container()
                    .height(1.0)
                    .color(Color::new(c::ON_INVERSE_SURFACE).with_opacity(0.12)),
            )
        };
        // Marca
        let mut brand = Vec::new();
        if let Some((url, label)) = s.logo {
            brand.push(Widget::from(
                image(url)
                    .height(40.0)
                    .fit(BoxFit::Contain)
                    .semantic_label(label),
            ));
        }
        if let Some(label) = s.brand {
            brand.push(Widget::from(
                text(label.to_uppercase()).style(
                    CustomTextStyle::new()
                        .font_size(12.0)
                        .font_weight(FontWeight::W700)
                        .letter_spacing(1.6)
                        .color(Color::new(c::INVERSE_PRIMARY)),
                ),
            ));
        }
        let mut side = Vec::new();
        if !brand.is_empty() {
            side.push(Widget::from(
                padding()
                    .padding(EdgeInsets::only(
                        space::XL,
                        space::XL2,
                        space::XL,
                        space::LG,
                    ))
                    .child(
                        column()
                            .cross_axis_alignment(CrossAxisAlignment::Start)
                            .spacing(space::SM)
                            .children(brand),
                    ),
            ));
            side.push(rule());
        }
        // Grupos
        let mut groups = Vec::new();
        for group in s.nav.iter().filter(|g| !g.entries.is_empty()) {
            let mut items = Vec::new();
            if let Some(title) = &group.title {
                items.push(Widget::from(
                    padding()
                        .padding(EdgeInsets::only(space::XL, space::SM, space::XL, space::SM))
                        .child(side_label(title)),
                ));
            }
            for entry in &group.entries {
                items.push(side_entry(
                    entry,
                    s.current.as_deref() == Some(entry.key.as_str()),
                ));
            }
            groups.push(Widget::from(
                column()
                    .cross_axis_alignment(CrossAxisAlignment::Stretch)
                    .children(items),
            ));
        }
        side.push(Widget::from(
            expanded().child(
                single_child_scroll_view().child(
                    padding()
                        .padding(EdgeInsets::symmetric(space::MD, 0.0))
                        .child(
                            column()
                                .cross_axis_alignment(CrossAxisAlignment::Stretch)
                                .spacing(space::MD)
                                .children(groups),
                        ),
                ),
            ),
        ));
        // Conta
        if let Some((name, caption)) = s.account {
            let mut who = vec![Widget::from(
                text(name)
                    .style(on_inverse(MaterialTextStyle::TitleSmall, 1.0))
                    .max_lines(1)
                    .overflow(TextOverflow::Ellipsis),
            )];
            if let Some(caption) = caption {
                who.push(Widget::from(
                    text(caption)
                        .style(on_inverse(MaterialTextStyle::BodySmall, 0.7))
                        .max_lines(1)
                        .overflow(TextOverflow::Ellipsis),
                ));
            }
            let mut foot = vec![Widget::from(
                expanded().child(
                    column()
                        .cross_axis_alignment(CrossAxisAlignment::Start)
                        .children(who),
                ),
            )];
            foot.extend(s.account_actions);
            side.push(rule());
            side.push(Widget::from(
                padding()
                    .padding(EdgeInsets::only(space::XL, space::MD, space::SM, space::MD))
                    .child(
                        row()
                            .cross_axis_alignment(CrossAxisAlignment::Center)
                            .children(foot),
                    ),
            ));
        }
        let sidebar = container()
            .width(size::SIDEBAR)
            .color(Color::new(c::INVERSE_SURFACE))
            .child(
                column()
                    .cross_axis_alignment(CrossAxisAlignment::Stretch)
                    .children(side),
            );
        // Conteúdo
        let mut content = vec![page_header(&s.title, s.description.as_deref(), s.actions)];
        content.extend(s.children);
        let main = single_child_scroll_view().child(
            padding().padding(EdgeInsets::all(space::XL3)).child(
                align().alignment(AlignmentDirectional::TopCenter).child(
                    container()
                        .constraints(BoxConstraints::new().max_width(s.max_width))
                        .child(
                            column()
                                .cross_axis_alignment(CrossAxisAlignment::Stretch)
                                .spacing(space::SECTION)
                                .children(content),
                        ),
                ),
            ),
        );
        let body = safe_area().child(
            row()
                .cross_axis_alignment(CrossAxisAlignment::Stretch)
                .children([Widget::from(sidebar), Widget::from(expanded().child(main))]),
        );
        let mut sc = scaffold().body(body);
        if let Some(st) = s.state {
            sc = sc.state(st);
        }
        if !s.on_init.is_empty() {
            sc = sc.on_init(s.on_init);
        }
        Widget::from(sc)
    }
}

/// Coluna da tabela: rótulo, peso de largura (`flex`) e alinhamento à direita para números.
#[derive(Clone)]
pub struct TableColumn {
    label: String,
    flex: i64,
    end: bool,
}

impl TableColumn {
    pub fn new(label: &str, flex: i64) -> Self {
        Self {
            label: label.to_string(),
            flex: flex.max(1),
            end: false,
        }
    }
    /// Alinha à direita (dinheiro, contagem, ações).
    pub fn end(mut self) -> Self {
        self.end = true;
        self
    }
}

/// Linha da tabela: uma célula por coluna; `on_tap` abre o detalhe.
pub struct TableLine {
    cells: Vec<Widget>,
    on_tap: Option<Action>,
}

impl TableLine {
    pub fn new(cells: Vec<Widget>) -> Self {
        Self {
            cells,
            on_tap: None,
        }
    }
    pub fn on_tap(mut self, action: impl Into<Action>) -> Self {
        self.on_tap = Some(action.into());
        self
    }
}

/// Tabela de listagem em tela larga: um único cartão, cabeçalho em eyebrow sobre camada tonal,
/// linhas de 52 separadas por divisor (sem cartão por linha). As linhas vêm montadas do BFF:
/// envolva em `remote_section` para os 4 estados e troque por `state_view` quando vazia.
pub fn data_table(columns: &[TableColumn], lines: Vec<TableLine>) -> Widget {
    let cell = |column: &TableColumn, child: Widget| {
        Widget::from(
            expanded().flex(column.flex).child(
                align()
                    .alignment(if column.end {
                        AlignmentDirectional::CenterEnd
                    } else {
                        AlignmentDirectional::CenterStart
                    })
                    .child(child),
            ),
        )
    };
    let header = container()
        .color(Color::new(c::SURFACE_LOW))
        .padding(EdgeInsets::symmetric(space::MD, space::LG))
        .child(
            row().spacing(space::LG).children(
                columns
                    .iter()
                    .map(|column| cell(column, Widget::from(eyebrow(&column.label))))
                    .collect::<Vec<_>>(),
            ),
        );
    let mut body = vec![Widget::from(header)];
    for line in lines {
        body.push(Widget::from(divider()));
        let content = container()
            .constraints(BoxConstraints::new().min_height(size::TABLE_ROW))
            .padding(EdgeInsets::symmetric(space::SM, space::LG))
            .child(
                row()
                    .cross_axis_alignment(CrossAxisAlignment::Center)
                    .spacing(space::LG)
                    .children(
                        columns
                            .iter()
                            .zip(line.cells)
                            .map(|(column, child)| cell(column, child))
                            .collect::<Vec<_>>(),
                    ),
            );
        body.push(match line.on_tap {
            Some(action) => Widget::from(ink_well().on_tap(action).child(content)),
            None => Widget::from(content),
        });
    }
    Widget::from(
        container()
            .decoration(
                BoxDecoration::new()
                    .color(Color::new(c::SURFACE))
                    .border_radius(br(radius::CARD))
                    .border(
                        Border::new()
                            .color(Color::new(c::OUTLINE_VARIANT))
                            .width(1.0),
                    )
                    .box_shadow(shadow_card()),
            )
            .child(
                clip_r_rect().border_radius(br(radius::CARD)).child(
                    column()
                        .cross_axis_alignment(CrossAxisAlignment::Stretch)
                        .children(body),
                ),
            ),
    )
}

/// Barra de listagem: busca que ocupa o espaço + filtros + ações de ícone (recarregar).
pub fn filter_bar(search: Option<Widget>, filters: Vec<Widget>, trailing: Vec<Widget>) -> Widget {
    let mut children = Vec::new();
    match search {
        Some(field) => children.push(Widget::from(expanded().child(field))),
        None => children.push(Widget::from(spacer())),
    }
    children.extend(filters);
    children.extend(trailing);
    Widget::from(
        row()
            .cross_axis_alignment(CrossAxisAlignment::Center)
            .spacing(space::SM)
            .children(children),
    )
}

/// Abas de visão sublinhadas (tela larga): texto w600, traço de 2 na cor de ação na aba atual,
/// régua fina embaixo. Mesma semântica do `filter_chips` de visão: troca a chave de estado.
pub fn view_tabs(state_key: &str, options: &[(&str, &str)], on_change: Option<Action>) -> Widget {
    let tabs = options.iter().map(|(value, label)| {
        let selected = Expr::from(StatePath::key(state_key)).eq_(Expr::text(*value));
        let mut actions = vec![Action::from(set_state(state_key, *value))];
        if let Some(a) = &on_change {
            actions.push(a.clone());
        }
        Widget::from(
            ink_well()
                .on_tap(MultiAction::new().sync(true).actions(actions))
                .child(
                    column().main_axis_size(MainAxisSize::Min).children([
                        Widget::from(
                            padding()
                                .padding(EdgeInsets::symmetric(space::MD, space::LG))
                                .child(text(*label).style(
                                    ts(MaterialTextStyle::LabelLarge).color(Expr::cond(
                                        selected.clone(),
                                        Expr::text(c::ON_SURFACE),
                                        Expr::text(c::ON_SURFACE_VARIANT),
                                    )),
                                )),
                        ),
                        Widget::from(
                            container()
                                .height(2.0)
                                .width(48.0)
                                .color(Color::new(c::PRIMARY))
                                .visible(selected),
                        ),
                    ]),
                ),
        )
    });
    Widget::from(
        column()
            .cross_axis_alignment(CrossAxisAlignment::Stretch)
            .children([
                Widget::from(row().children(tabs.collect::<Vec<_>>())),
                Widget::from(divider()),
            ]),
    )
}
