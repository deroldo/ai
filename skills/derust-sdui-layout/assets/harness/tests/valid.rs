use derust::sduix::stacx::v1::prelude::*;
use derust::sduix::stacx::v1::state::check_screen;
use kit_harness::example_screens::*;
use kit_harness::kit::*;

fn assert_valid(name: &str, w: &Widget) {
    let issues = w.validate();
    assert!(issues.is_empty(), "{name} typed: {issues:?}");
    let report = check_screen(&serde_json::to_value(w).expect("serializes"));
    assert!(
        report.errors.is_empty(),
        "{name} errors: {:?}",
        report.errors
    );
    assert!(
        report.warnings.is_empty(),
        "{name} warnings: {:?}",
        report.warnings
    );
}

#[test]
fn existing_screens_are_valid() {
    let b = "http://x";
    for (n, w) in [
        ("list", list_screen(b)),
        ("signup", signup_screen(b)),
        ("step", step_screen()),
        ("summary", summary_screen(b)),
        ("detail", detail_screen(b)),
        ("profile", profile_screen()),
        ("ops", ops_home_screen(b)),
        ("metrics", today_metrics_section()),
        ("login", login_screen(b)),
        ("consumer", consumer_home_screen(b)),
        ("admin", admin_list_screen(b)),
        ("stats", booking_stats_section()),
        ("table-empty", bookings_table_section(&[])),
        (
            "table",
            bookings_table_section(&[
                ("Ana Souza", "Corte", "amanhã, 14h", "R$ 60,00", true),
                ("Bruno Lima", "Barba", "sex, 9h", "R$ 40,00", false),
            ]),
        ),
    ] {
        assert_valid(n, &w);
    }
}

#[test]
fn themes_serialize() {
    for p in [Palette::LIGHT, Palette::DARK] {
        serde_json::to_value(app_theme(&p)).expect("theme");
    }
}
