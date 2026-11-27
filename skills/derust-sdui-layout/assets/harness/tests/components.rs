use derust::sduix::stacx::v1::prelude::*;
use derust::sduix::stacx::v1::state::check_screen;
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
fn json(w: &Widget) -> String {
    serde_json::to_string(w).unwrap()
}
fn go() -> Action {
    Action::from(
        navigate()
            .route_name("/x")
            .navigation_style(NavigationStyle::PushNamed),
    )
}

#[test]
fn expressive_components_are_valid() {
    let stat = stat_card("Receita do mês", "R$ 12.480,00", Some("payments"));
    assert!(json(&stat).contains("RECEITA DO MÊS"));
    let hero: Widget = hero_card("Seu plano vence em 3 dias")
        .eyebrow("Assinatura")
        .body("Renove para manter os relatórios.")
        .action("Renovar", go())
        .into();
    assert!(json(&hero).contains("inverseSurface"));
    let grid = stat_grid(2, vec![stat.clone(), stat.clone(), stat.clone()]);
    for (n, w) in [
        ("stat", stat),
        ("hero", hero),
        ("grid", grid),
        ("eyebrow", Widget::from(eyebrow("Hoje"))),
        (
            "metric",
            metric_card("Vendas", "42", "sell", Some(("+8%", true))),
        ),
        (
            "pairs",
            field_grid(
                2,
                &[
                    ("Documento", "123"),
                    ("Cidade", "Recife"),
                    ("Plano", "Anual"),
                ],
            ),
        ),
        (
            "identity",
            identity_cell("Ana Souza", Some("ana@example.com")),
        ),
    ] {
        assert_valid(n, &w);
    }
}

#[test]
fn avatar_tone_is_stable_per_name() {
    assert_eq!(
        json(&avatar("Ana Souza", None, 40.0)),
        json(&avatar("Ana Souza", None, 40.0))
    );
    let distinct: std::collections::BTreeSet<String> = [
        "Ana Souza",
        "Bruno Lima",
        "Carla Dias",
        "Davi Reis",
        "Eva Luz",
        "Fábio Sá",
    ]
    .iter()
    .map(|n| json(&avatar(n, None, 40.0)).replace(|c: char| c.is_uppercase(), ""))
    .collect();
    assert!(distinct.len() > 1, "todos os nomes caíram no mesmo tom");
}

#[test]
fn auth_screen_is_valid() {
    let w: Widget = AuthScreen::new("Entrar")
        .badge("Painel")
        .subtitle("Use seu e-mail e senha.")
        .logo("https://x/logo.png", "Marca")
        .footer("Acesso restrito.")
        .state(StateBlock::new().with("email", ""))
        .children([
            Widget::from(field("email", "E-mail")),
            app_button("Entrar", go()).into(),
        ])
        .into();
    assert_valid("auth", &w);
    let j = json(&w);
    assert!(j.contains("gradient") && !j.contains("appBar"));
}

#[test]
fn floating_nav_marks_current() {
    let tabs = [
        NavTab::new("home_outlined", "home", "Início", go()),
        NavTab::new("event_outlined", "event", "Agenda", go()),
        NavTab::new("person_outline", "person", "Perfil", go()),
    ];
    let w = floating_nav(&tabs, 1);
    assert_valid("nav", &w);
    let j = json(&w);
    assert!(j.contains("\"event\"") && j.contains("home_outlined") && !j.contains("\"home\""));
    let screen: Widget = Screen::new("Início")
        .bottom_bar(floating_nav(&tabs, 0))
        .children([Widget::from(eyebrow("x"))])
        .into();
    assert_valid("screen+nav", &screen);
}

#[test]
fn wide_screen_with_table_is_valid() {
    let nav = vec![
        NavGroup::new(
            None,
            vec![NavEntry::new(
                "home",
                "dashboard_outlined",
                "Visão geral",
                go(),
            )],
        ),
        NavGroup::new(
            Some("Cadastros"),
            vec![
                NavEntry::new("people", "group_outlined", "Pessoas", go()).count(3),
                NavEntry::new("plans", "sell_outlined", "Planos", go()),
            ],
        ),
        NavGroup::new(Some("Vazio"), vec![]),
    ];
    let table = data_table(
        &[
            TableColumn::new("Pessoa", 3),
            TableColumn::new("Situação", 2),
            TableColumn::new("Valor", 1).end(),
        ],
        vec![
            TableLine::new(vec![
                identity_cell("Ana Souza", Some("ana@example.com")),
                status_chip("Ativa", Tone::Success, Some("check_circle")),
                Widget::from(money("R$ 120,00", MaterialTextStyle::BodyMedium)),
            ])
            .on_tap(go()),
            TableLine::new(vec![
                identity_cell("Bruno Lima", None),
                status_chip("Pendente", Tone::Warning, Some("schedule")),
                Widget::from(money("R$ 80,00", MaterialTextStyle::BodyMedium)),
            ]),
        ],
    );
    let w: Widget = WideScreen::new("Pessoas")
        .brand("Painel")
        .nav(nav)
        .current("people")
        .account("Ana Souza", Some("Loja Centro"))
        .account_actions([side_action("logout", "Sair", go())])
        .description("Quem tem acesso ao painel.")
        .actions([app_button("Convidar", go()).compact().into()])
        .state(StateBlock::new().with("q", "").with("tab", "all"))
        .children([
            filter_bar(
                Some(Widget::from(field("q", "Buscar pessoa").icon("search"))),
                vec![],
                vec![icon_action("refresh", "Recarregar", go())],
            ),
            view_tabs("tab", &[("all", "Todas"), ("active", "Ativas")], None),
            table,
        ])
        .into();
    assert_valid("wide", &w);
    let j = json(&w);
    assert!(
        j.contains("CADASTROS") && !j.contains("VAZIO"),
        "grupo vazio some"
    );
    assert!(j.contains("inversePrimary"));
}

#[test]
fn inverse_primary_is_readable_on_inverse_surface() {
    for base in [Palette::LIGHT, Palette::DARK] {
        for b in ["#5B3FD9", "#FFD400", "#0B1F3A", "#FBCFE8"] {
            for p in [base, base.with_brand(b), base.with_brand(b).tinted(1.0)] {
                assert!(
                    p.inverse_primary.contrast(p.inverse_surface) >= 4.5,
                    "{b} dark={}",
                    p.dark
                );
            }
        }
    }
}
