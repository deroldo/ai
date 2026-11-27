use kit_harness::kit::tokens::Hex;
use kit_harness::kit::*;

const BRANDS: &[&str] = &[
    "#5B3FD9", "#FFD400", "#C6F24E", "#0B1F3A", "#E11D48", "#FBCFE8", "#0F7F74", "#FFFFFF",
    "#000000", "#777",
];

fn c(a: Hex, b: Hex) -> f64 {
    a.contrast(b)
}

#[test]
fn hex_parses_and_measures() {
    assert_eq!(Hex::parse("#fff"), Some(Hex(0xFFFFFF)));
    assert_eq!(
        Hex::parse("#2F4B7C").map(|h| h.css()),
        Some("#2F4B7C".to_string())
    );
    for bad in ["", "2F4B7C", "#12", "#GGGGGG", "#1234567", "red"] {
        assert_eq!(Hex::parse(bad), None, "{bad}");
    }
    assert!((c(Hex(0xFFFFFF), Hex(0)) - 21.0).abs() < 0.01);
}

#[test]
fn brand_always_lands_readable() {
    for base in [Palette::LIGHT, Palette::DARK] {
        for b in BRANDS {
            for p in [base.with_brand(b), base.with_brand(b).tinted(1.0)] {
                let tag = format!("{b} dark={}", p.dark);
                assert!(c(p.on_primary, p.primary) >= 4.5, "on_primary {tag}");
                assert!(c(p.primary, p.surface) >= 4.5, "primary/surface {tag}");
                assert!(
                    c(p.primary, p.background) >= 4.5,
                    "primary/background {tag}"
                );
                assert!(
                    c(p.on_primary_container, p.primary_container) >= 4.5,
                    "container {tag}"
                );
                assert!(c(p.on_surface, p.background) >= 7.0, "text {tag}");
                assert!(
                    c(p.on_surface_variant, p.surface_container) >= 4.5,
                    "muted {tag}"
                );
                assert!(
                    c(p.on_inverse_surface, p.inverse_surface) >= 7.0,
                    "inverse {tag}"
                );
            }
        }
    }
}

#[test]
fn invalid_brand_keeps_palette_and_zero_tint_is_identity() {
    assert_eq!(Palette::LIGHT.with_brand("nope"), Palette::LIGHT);
    assert_eq!(Palette::DARK.tinted(0.0), Palette::DARK);
    assert_ne!(
        Palette::LIGHT.with_brand("#5B3FD9").tinted(1.0).background,
        Palette::LIGHT.background
    );
}

#[test]
fn theme_takes_fonts_and_role_radii() {
    let t = serde_json::to_string(&app_theme_with(
        &Palette::LIGHT,
        &Fonts::pair("Heading Sans", "Body Sans"),
    ))
    .unwrap();
    assert!(t.contains("Heading Sans") && t.contains("Body Sans"));
    let plain = serde_json::to_string(&app_theme(&Palette::LIGHT)).unwrap();
    assert!(!plain.contains("fontFamily"));
    assert_eq!(
        (radius::CONTROL, radius::CARD, radius::PANEL),
        (12.0, 16.0, 24.0)
    );
    assert!(!shadow_panel().is_empty());
}
