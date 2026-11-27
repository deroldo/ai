//! Telas de exemplo compiladas e validadas contra `assets/design_kit.rs` (derust 0.7).
//! O domínio (reservas) é só ilustração: troque pelos dados do contrato do projeto.
//! No BFF, troque `crate::kit` pelo caminho do kit. Teste: ver `references/screen-patterns.md`.
use crate::kit::*;
use derust::sduix::stacx::v1::prelude::*;
use std::collections::BTreeMap;

fn go(route: &str, params: Option<(&str, Data)>) -> Action {
    let mut nav = navigate()
        .route_name(route)
        .navigation_style(NavigationStyle::PushNamed);
    if let Some((k, v)) = params {
        nav = nav.params(BTreeMap::from([(k.to_string(), v)]));
    }
    Action::from(nav)
}

// ── 1. Lista com abas de visão, status mapeado e 4 estados ───────────────────

/// Status do contrato → texto + tom + ícone (nunca só cor). Fato (cancelado, concluído) é neutro.
const BOOKING_STATUSES: &[StatusCase] = &[
    StatusCase {
        value: "scheduled",
        label: "Agendado",
        tone: Tone::Success,
        icon: Some("check"),
    },
    StatusCase {
        value: "pending_response",
        label: "Aguardando resposta",
        tone: Tone::Warning,
        icon: Some("schedule"),
    },
    StatusCase {
        value: "finished",
        label: "Concluído",
        tone: Tone::Neutral,
        icon: None,
    },
    StatusCase {
        value: "cancelled",
        label: "Cancelado",
        tone: Tone::Neutral,
        icon: None,
    },
    StatusCase {
        value: "no_show",
        label: "Não compareceu",
        tone: Tone::Neutral,
        icon: None,
    },
];

pub fn list_screen(base: &str) -> Widget {
    let list = AsyncKeys::new("bookings");
    let url = Expr::text(format!("{base}/bookings?status=")) + StatePath::key("view");
    let load = list.load(url.clone(), "items");
    // Ao voltar do detalhe, recarrega sem skeleton (o item pode ter mudado).
    let refresh = list.refresh(url, "items");
    let is_view = |v: &str| Expr::from(StatePath::key("view")).eq_(Expr::text(v));

    let item = |vars: &ItemVars| -> Widget {
        let open_detail = navigate()
            .route_name("/bookings/detail")
            .navigation_style(NavigationStyle::PushNamed)
            .params(BTreeMap::from([(
                "id".to_string(),
                Data::from(vars.item_field("id")),
            )]))
            .on_result(refresh.clone())
            .on_cancel(refresh.clone());
        Widget::from(
            app_card(
                column()
                    .cross_axis_alignment(CrossAxisAlignment::Stretch)
                    .spacing(space::MD)
                    .children([
                        Widget::from(
                            row().spacing(space::MD).children([
                                icon_avatar("content_cut", Tone::Primary),
                                Widget::from(
                                    expanded().child(
                                        column()
                                            .cross_axis_alignment(CrossAxisAlignment::Start)
                                            .spacing(space::XXS)
                                            .children([
                                                Widget::from(
                                                    txt(
                                                        vars.item_field("service_name"),
                                                        MaterialTextStyle::TitleSmall,
                                                    )
                                                    .max_lines(2)
                                                    .overflow(TextOverflow::Ellipsis),
                                                ),
                                                Widget::from(
                                                    muted(
                                                        Expr::text("com ")
                                                            + vars.item_field("professional_name"),
                                                        MaterialTextStyle::BodySmall,
                                                    )
                                                    .max_lines(1),
                                                ),
                                            ]),
                                    ),
                                ),
                                status_chip_for(vars.item_field("status"), BOOKING_STATUSES),
                            ]),
                        ),
                        Widget::from(
                            row().children([
                                Widget::from(
                                    expanded()
                                        .child(meta_row("schedule", vars.item_field("starts_at"))),
                                ),
                                Widget::from(money(
                                    vars.item_field("price"),
                                    MaterialTextStyle::TitleSmall,
                                )),
                            ]),
                        ),
                    ]),
            )
            .on_tap(open_detail),
        )
    };

    // Abas de visão (Próximas/Anteriores) não são filtro: cada uma tem o próprio vazio.
    let empty = Widget::from(
        column().children([
            Widget::from(
                sized_box()
                    .child(state_view(
                        StateKind::Empty,
                        "Nenhuma reserva marcada",
                        Some("Quando você reservar, ela aparece aqui."),
                        Some(("Reservar horário", go("/booking/new", None))),
                    ))
                    .visible(is_view("upcoming")),
            ),
            Widget::from(
                sized_box()
                    .child(state_view(
                        StateKind::Empty,
                        "Nenhuma reserva anterior",
                        Some("As reservas concluídas e canceladas ficam aqui."),
                        None,
                    ))
                    .visible(is_view("past")),
            ),
        ]),
    );

    Widget::from(
        Screen::new("Minhas reservas")
            .state(list.declare(StateBlock::new().with("view", "upcoming")))
            .on_init([load.clone()])
            .children([
                filter_chips(
                    "view",
                    &[("upcoming", "Próximas"), ("past", "Anteriores")],
                    Some(load.clone()),
                ),
                list.states(
                    skeleton_cards(3),
                    state_view(
                        StateKind::Error,
                        "Não foi possível carregar",
                        Some("Confira a conexão e tente de novo."),
                        Some(("Tentar de novo", load.clone())),
                    ),
                    empty,
                    Widget::from(
                        list_view()
                            .shrink_wrap(true)
                            .physics(ScrollPhysics::Never)
                            .template(
                                ItemTemplate::new(list.items_path()).item_as("booking"),
                                |vars| {
                                    Widget::from(
                                        padding()
                                            .padding(EdgeInsets::only(0.0, 0.0, 0.0, space::MD))
                                            .child(item(&vars)),
                                    )
                                },
                            ),
                    ),
                ),
            ]),
    )
}

// ── 3. Formulário: erro por campo (422) ≠ falha de rede, envio com loading ───

pub fn signup_screen(base: &str) -> Widget {
    let fields = ["name", "cpf", "phone", "email", "password"];
    let mut state = StateBlock::new()
        .with("submitting", false)
        .with("formError", "")
        .with("showPassword", false);
    for f in fields {
        state = state.with(f, "").with(format!("{f}Error").as_str(), "");
    }
    let clear_errors = fields.iter().fold(set_state("formError", ""), |a, f| {
        a.and(format!("{f}Error").as_str(), "")
    });

    // `response` = {body, statusCode, headers}; statusCode é nulo em falha de rede.
    let status = || Expr::from(StatePath::response().field("statusCode"));
    let is_422 = status().eq_(422);
    let errors_from_body = fields[1..].iter().fold(
        set_state(
            "nameError",
            StatePath::response()
                .field("body")
                .field("errors")
                .field("name"),
        ),
        |a, f| {
            a.and(
                format!("{f}Error").as_str(),
                StatePath::response()
                    .field("body")
                    .field("errors")
                    .field(*f),
            )
        },
    );

    let submit = NetworkRequest::new(format!("{base}/signup"))
        .method(Method::Post)
        .request_key("signup")
        .body(Data::object(
            fields.map(|f| (f, Data::from(StatePath::key(f)))),
        ))
        .on_start(Action::from(MultiAction::new().sync(true).actions(vec![
            Action::from(set_state("submitting", true)),
            Action::from(clear_errors),
        ])))
        .on_success(Action::from(MultiAction::new().sync(true).actions(vec![
                feedback(Tone::Success, "Conta criada"),
                Action::from(
                    navigate()
                        .route_name("/home")
                        .navigation_style(NavigationStyle::PushReplacementNamed),
                ),
            ])))
        .on_error(Action::from(MultiAction::new().sync(true).actions(vec![
                Action::from(errors_from_body.condition(is_422.clone())),
                Action::from(
                    set_state("formError", "Revise os campos destacados.")
                        .condition(is_422.clone()),
                ),
                Action::from(
                    set_state(
                        "formError",
                        "Não foi possível criar a conta. Confira a conexão e tente de novo.",
                    )
                    .condition(!is_422),
                ),
            ])))
        .on_finally(Action::from(set_state("submitting", false)));

    let required_filled = Expr::length(Expr::trim(StatePath::key("name")))
        .gt(0)
        .and(Expr::length(StatePath::key("cpf")).gt(0))
        .and(Expr::length(StatePath::key("phone")).gt(0))
        .and(Expr::length(StatePath::key("password")).gt(7));

    Widget::from(
        Screen::new("Criar conta").state(state).children([
            Widget::from(muted(
                "Você vai entrar com CPF e senha. Leva menos de um minuto.",
                MaterialTextStyle::BodyMedium,
            )),
            Widget::from(
                sized_box()
                    .child(banner(Tone::Error, StatePath::key("formError"), None))
                    .visible(Expr::length(StatePath::key("formError")).gt(0)),
            ),
            // ≤ 5 campos: sem rótulos de grupo, 16 entre campos.
            Widget::from(
                column()
                    .cross_axis_alignment(CrossAxisAlignment::Stretch)
                    .spacing(space::LG)
                    .children([
                        Widget::from(
                            field("name", "Nome completo")
                                .icon("person_outline")
                                .keyboard(TextInputType::Name)
                                .error_key("nameError"),
                        ),
                        Widget::from(
                            field("cpf", "CPF")
                                .icon("badge")
                                .keyboard(TextInputType::Number)
                                .help("11 dígitos, só números")
                                .error_key("cpfError"),
                        ),
                        Widget::from(
                            field("phone", "Celular")
                                .icon("phone_iphone")
                                .keyboard(TextInputType::Phone)
                                .help("Com DDD")
                                .error_key("phoneError"),
                        ),
                        Widget::from(
                            field("email", "E-mail")
                                .icon("mail_outline")
                                .keyboard(TextInputType::EmailAddress)
                                .optional()
                                .error_key("emailError"),
                        ),
                        Widget::from(
                            field("password", "Senha")
                                .icon("lock_outline")
                                .reveal_toggle("showPassword")
                                .help("Mínimo de 8 caracteres")
                                .error_key("passwordError"),
                        ),
                    ]),
            ),
            // Botão no corpo (não na barra fixa): a barra fica atrás do teclado.
            form_actions(
                app_button("Criar conta", submit)
                    .loading("submitting", "Criando conta…")
                    .enabled_when(required_filled),
                Some(Widget::from(
                    app_button("Já tenho conta", go("/login", None))
                        .variant(Variant::Ghost)
                        .enabled_when(!Expr::from(StatePath::key("submitting"))),
                )),
            ),
        ]),
    )
}

// ── 4. Etapa de fluxo com seleção e barra inferior ──────────────────────────

pub fn step_screen() -> Widget {
    let option = |id: &str, title: &str, sub: &str| -> Widget {
        let selected = Expr::from(StatePath::key("choice")).eq_(Expr::text(id));
        Widget::from(
            app_card(
                row().spacing(space::MD).children([
                    icon_avatar("content_cut", Tone::Primary),
                    Widget::from(
                        expanded().child(
                            column()
                                .cross_axis_alignment(CrossAxisAlignment::Start)
                                .children([
                                    Widget::from(txt(title, MaterialTextStyle::TitleSmall)),
                                    Widget::from(muted(sub, MaterialTextStyle::BodySmall)),
                                ]),
                        ),
                    ),
                    Widget::from(
                        sized_box()
                            .child(icon("check_circle").color(Tone::Primary.name()))
                            .visible(selected.clone()),
                    ),
                ]),
            )
            .selected(selected)
            .on_tap(set_state("choice", id)),
        )
    };
    let has_choice = Expr::length(StatePath::key("choice")).gt(0);
    Widget::from(
        Screen::new("Novo agendamento")
            .state(StateBlock::new().with("choice", ""))
            .bottom_bar(bottom_action_bar(
                app_button(
                    "Continuar",
                    go(
                        "/booking/time",
                        Some(("service", Data::from(StatePath::key("choice")))),
                    ),
                )
                .enabled_when(has_choice),
                None,
                None,
            ))
            .children([
                step_progress(1, 3, "Serviço"),
                Widget::from(
                    column()
                        .cross_axis_alignment(CrossAxisAlignment::Start)
                        .spacing(space::XS)
                        .children([
                            Widget::from(txt(
                                "Qual serviço você quer?",
                                MaterialTextStyle::HeadlineSmall,
                            )),
                            Widget::from(muted(
                                "Você escolhe o profissional e o horário em seguida.",
                                MaterialTextStyle::BodyMedium,
                            )),
                        ]),
                ),
                Widget::from(
                    column()
                        .cross_axis_alignment(CrossAxisAlignment::Stretch)
                        .spacing(space::MD)
                        .children([
                            option("cut", "Corte", "40 min"),
                            option("beard", "Barba", "30 min"),
                        ]),
                ),
            ]),
    )
}

// ── 5. Resumo / confirmação ──────────────────────────────────────────────────

pub fn summary_screen(base: &str) -> Widget {
    let confirm = NetworkRequest::new(format!("{base}/bookings"))
        .method(Method::Post)
        .request_key("confirm")
        .on_start(Action::from(set_state("submitting", true)))
        .on_success(Action::from(MultiAction::new().sync(true).actions(vec![
                feedback(Tone::Success, "Agendamento confirmado"),
                Action::from(
                    navigate()
                        .route_name("/bookings")
                        .navigation_style(NavigationStyle::PushReplacementNamed),
                ),
            ])))
        .on_error(feedback(
            Tone::Error,
            "Esse horário acabou de ser ocupado. Escolha outro.",
        ))
        .on_finally(Action::from(set_state("submitting", false)));
    Widget::from(
        Screen::new("Revisar e confirmar")
            .state(StateBlock::new().with("submitting", false))
            .bottom_bar(bottom_action_bar(
                app_button("Confirmar agendamento", confirm).loading("submitting", "Confirmando…"),
                None,
                Some(Widget::from(
                    muted(
                        "Nada é reservado antes de confirmar.",
                        MaterialTextStyle::BodySmall,
                    )
                    .text_align(TextAlign::Center),
                )),
            ))
            .children([
                Widget::from(app_card(
                    column()
                        .cross_axis_alignment(CrossAxisAlignment::Stretch)
                        .spacing(space::SM)
                        .children([
                            Widget::from(
                                row().children([
                                    Widget::from(
                                        expanded()
                                            .child(txt("Corte", MaterialTextStyle::TitleMedium)),
                                    ),
                                    Widget::from(
                                        text_button()
                                            .on_pressed(go("/booking/service", None))
                                            .child(text("Alterar")),
                                    ),
                                ]),
                            ),
                            meta_row("person_outline", "com Ana Souza"),
                            meta_row("schedule", "Sex, 20 nov · 14:30"),
                        ]),
                )),
                summary_block(
                    &[("Corte", "R$ 45,00"), ("Barba", "R$ 30,00")],
                    Some(("Total", "R$ 75,00")),
                ),
                banner(
                    Tone::Info,
                    "Você pode cancelar sem custo até 2 h antes.",
                    None,
                ),
            ]),
    )
}

// ── 2. Detalhe com ação destrutiva ───────────────────────────────────────────

pub fn detail_screen(base: &str) -> Widget {
    let cancel = NetworkRequest::new(format!("{base}/bookings/42/cancel"))
        .method(Method::Post)
        .on_success(Action::from(MultiAction::new().sync(true).actions(vec![
            feedback(Tone::Success, "Agendamento cancelado"),
            Action::from(navigate().navigation_style(NavigationStyle::Pop)),
        ])))
        .on_error(feedback(
            Tone::Error,
            "Não foi possível cancelar. Tente de novo.",
        ));
    Widget::from(
        Screen::new("Agendamento")
            .bottom_bar(bottom_action_bar(
                app_button("Remarcar", go("/booking/reschedule", None)),
                Some(Widget::from(
                    app_button(
                        "Cancelar",
                        confirm_destructive(
                            "Cancelar agendamento?",
                            "O horário fica livre para outra pessoa. Não dá para desfazer.",
                            "Cancelar agendamento",
                            cancel,
                        ),
                    )
                    .variant(Variant::Outline),
                )),
                None,
            ))
            .children([
                Widget::from(
                    row().spacing(space::LG).children([
                        avatar("Ana Souza", None, 56.0),
                        Widget::from(
                            expanded().child(
                                column()
                                    .cross_axis_alignment(CrossAxisAlignment::Start)
                                    .spacing(space::XS)
                                    .children([
                                        Widget::from(txt(
                                            "Corte + Barba",
                                            MaterialTextStyle::TitleLarge,
                                        )),
                                        Widget::from(row().spacing(space::XS).children([
                                            status_chip("Agendado", Tone::Success, Some("check")),
                                            status_help(
                                                "Agendado",
                                                "O estabelecimento confirmou o seu horário.",
                                                "Chegue alguns minutos antes.",
                                            ),
                                        ])),
                                    ]),
                            ),
                        ),
                    ]),
                ),
                section(
                    section_header("Quando e onde", None),
                    [Widget::from(app_card(
                        column()
                            .cross_axis_alignment(CrossAxisAlignment::Stretch)
                            .spacing(space::SM)
                            .children([
                                meta_row("schedule", "Sex, 20 nov · 14:30 às 15:40"),
                                meta_row("person_outline", "com Ana Souza"),
                                meta_row("place", "Rua das Flores, 120"),
                            ]),
                    ))],
                ),
                summary_block(
                    &[("Corte", "R$ 45,00"), ("Barba", "R$ 30,00")],
                    Some(("Total", "R$ 75,00")),
                ),
            ]),
    )
}

// ── 8. Perfil / configurações ────────────────────────────────────────────────

pub fn profile_screen() -> Widget {
    let mut children = vec![Widget::from(
        app_card(
            row().spacing(space::LG).children([
                avatar("Ana Souza", None, 56.0),
                Widget::from(
                    expanded().child(
                        column()
                            .cross_axis_alignment(CrossAxisAlignment::Start)
                            .children([
                                Widget::from(txt("Ana Souza", MaterialTextStyle::TitleLarge)),
                                Widget::from(muted(
                                    "Cliente desde 2026",
                                    MaterialTextStyle::BodySmall,
                                )),
                            ]),
                    ),
                ),
                Widget::from(icon("chevron_right").color("onSurfaceVariant")),
            ]),
        )
        .on_tap(go("/profile/edit", None)),
    )];
    children.extend(grouped_list(
        "Conta",
        vec![
            Widget::from(
                list_item("Dados pessoais")
                    .leading(icon_avatar("person_outline", Tone::Primary))
                    .on_tap(go("/profile/edit", None)),
            ),
            Widget::from(
                list_item("Senha")
                    .subtitle("Alterada há 3 meses")
                    .leading(icon_avatar("lock_outline", Tone::Primary))
                    .on_tap(go("/profile/password", None)),
            ),
        ],
    ));
    children.extend(grouped_list(
        "Sessão",
        vec![Widget::from(
            list_item("Sair")
                .leading(icon_avatar("logout", Tone::Error))
                .destructive()
                .on_tap(confirm_destructive(
                    "Sair da conta?",
                    "Você vai precisar do CPF e da senha para entrar de novo.",
                    "Sair",
                    navigate()
                        .route_name("/login")
                        .navigation_style(NavigationStyle::PushNamedAndRemoveAll),
                )),
        )],
    ));
    children.extend(grouped_list("Vazio some", vec![]));
    Widget::from(Screen::new("Perfil").children(children))
}

// ── 7. Home operacional: seções remotas com estado próprio ───────────────────

pub fn ops_home_screen(base: &str) -> Widget {
    Widget::from(
        Screen::new("Início").children([
            Widget::from(
                column()
                    .cross_axis_alignment(CrossAxisAlignment::Start)
                    .children([
                        Widget::from(txt("Olá, Ana", MaterialTextStyle::TitleLarge)),
                        Widget::from(muted(
                            "Unidade Centro · sexta, 20 nov",
                            MaterialTextStyle::BodyMedium,
                        )),
                    ]),
            ),
            section(
                section_header("Hoje", None),
                [remote_section(
                    NetworkRequest::new(format!("{base}/sections/today-metrics"))
                        .method(Method::Get),
                    skeleton_cards(1),
                    "Não foi possível carregar os números de hoje.",
                )],
            ),
            section(
                section_header("Atalhos", None),
                [Widget::from(row().spacing(space::SM).children([
                    Widget::from(expanded().child(quick_action(
                        "add",
                        "Encaixe",
                        go("/booking/walk-in", None),
                    ))),
                    Widget::from(expanded().child(quick_action(
                        "point_of_sale",
                        "Venda",
                        go("/sales/new", None),
                    ))),
                    Widget::from(expanded().child(quick_action(
                        "block",
                        "Bloquear horário",
                        go("/agenda/block", None),
                    ))),
                ]))],
            ),
            section(
                section_header("Fila do dia", Some(("Ver agenda", go("/agenda", None)))),
                [remote_section(
                    NetworkRequest::new(format!("{base}/sections/today-queue")).method(Method::Get),
                    skeleton_tiles(4),
                    "Não foi possível carregar a fila.",
                )],
            ),
        ]),
    )
}

/// Seção servida por `GET /sections/today-metrics` (o BFF devolve só o widget da seção).
pub fn today_metrics_section() -> Widget {
    Widget::from(row().spacing(space::SM).children([
        Widget::from(expanded().child(metric_card("Agendamentos", "18", "event", None))),
        Widget::from(expanded().child(metric_card(
            "Faturado",
            "R$ 1.240",
            "payments",
            Some(("+12% vs sex. passada", true)),
        ))),
    ]))
}

// ── 9. Acesso: painel flutuante sobre véu da marca ───────────────────────────

pub fn login_screen(base: &str) -> Widget {
    let state = StateBlock::new()
        .with("email", "")
        .with("password", "")
        .with("showPassword", false)
        .with("submitting", false)
        .with("formError", "");
    let status = || Expr::from(StatePath::response().field("statusCode"));
    let refused = status().eq_(401);
    let submit = NetworkRequest::new(format!("{base}/login"))
        .method(Method::Post)
        .request_key("login")
        .body(Data::object([
            ("email", Data::from(StatePath::key("email"))),
            ("password", Data::from(StatePath::key("password"))),
        ]))
        .on_start(Action::from(
            set_state("submitting", true).and("formError", ""),
        ))
        .on_success(Action::from(
            navigate()
                .route_name("/home")
                .navigation_style(NavigationStyle::PushReplacementNamed),
        ))
        .on_error(Action::from(MultiAction::new().sync(true).actions(vec![
            Action::from(
                set_state("formError", "E-mail ou senha incorretos.").condition(refused.clone()),
            ),
            Action::from(
                set_state(
                    "formError",
                    "Não foi possível entrar. Confira a conexão e tente de novo.",
                )
                .condition(!refused),
            ),
        ])))
        .on_finally(Action::from(set_state("submitting", false)));
    let filled = Expr::length(Expr::trim(StatePath::key("email")))
        .gt(0)
        .and(Expr::length(StatePath::key("password")).gt(0));

    Widget::from(
        AuthScreen::new("Entrar")
            .badge("Painel")
            .subtitle("Use o e-mail e a senha da sua conta.")
            .footer("Acesso restrito a pessoas autorizadas.")
            .state(state)
            .children([
                Widget::from(
                    sized_box()
                        .child(banner(Tone::Error, StatePath::key("formError"), None))
                        .visible(Expr::length(StatePath::key("formError")).gt(0)),
                ),
                Widget::from(
                    field("email", "E-mail")
                        .icon("mail_outline")
                        .keyboard(TextInputType::EmailAddress),
                ),
                Widget::from(
                    field("password", "Senha")
                        .icon("lock_outline")
                        .reveal_toggle("showPassword"),
                ),
                form_actions(
                    app_button("Entrar", submit)
                        .loading("submitting", "Entrando…")
                        .enabled_when(filled),
                    Some(Widget::from(
                        app_button("Esqueci minha senha", go("/password-recovery", None))
                            .variant(Variant::Ghost),
                    )),
                ),
            ]),
    )
}

// ── 6. Home de consumo: herói invertido, seções e navegação flutuante ────────

fn home_tabs() -> [NavTab; 4] {
    [
        NavTab::new("home_outlined", "home", "Início", go("/home", None)),
        NavTab::new("search", "search", "Buscar", go("/search", None)),
        NavTab::new("event_outlined", "event", "Reservas", go("/bookings", None)),
        NavTab::new("person_outline", "person", "Perfil", go("/profile", None)),
    ]
}

pub fn consumer_home_screen(base: &str) -> Widget {
    Widget::from(
        Screen::new("Início")
            .bottom_bar(floating_nav(&home_tabs(), 0))
            .children([
                // Uma âncora por tela: o que pede atenção agora, em superfície invertida.
                Widget::from(
                    hero_card("Sua reserva é amanhã às 14h")
                        .eyebrow("Próxima reserva")
                        .body("Unidade Centro · confirme até hoje às 20h.")
                        .action("Confirmar presença", go("/bookings/next", None)),
                ),
                section(
                    section_header("Perto de você", Some(("Ver tudo", go("/search", None)))),
                    [remote_section(
                        NetworkRequest::new(format!("{base}/sections/nearby")).method(Method::Get),
                        skeleton_cards(2),
                        "Não foi possível carregar os lugares perto de você.",
                    )],
                ),
                section(
                    section_header("Últimas reservas", None),
                    [remote_section(
                        NetworkRequest::new(format!("{base}/sections/recent")).method(Method::Get),
                        skeleton_tiles(3),
                        "Não foi possível carregar suas reservas.",
                    )],
                ),
            ]),
    )
}

// ── 9b. Listagem em tela larga: menu lateral, indicadores, filtros e tabela ──

fn admin_nav() -> Vec<NavGroup> {
    vec![
        NavGroup::new(
            None,
            vec![NavEntry::new(
                "overview",
                "dashboard_outlined",
                "Visão geral",
                go("/overview", None),
            )],
        ),
        NavGroup::new(
            Some("Operação"),
            vec![
                NavEntry::new(
                    "bookings",
                    "event_outlined",
                    "Reservas",
                    go("/bookings", None),
                )
                .count(4),
                NavEntry::new("people", "group_outlined", "Pessoas", go("/people", None)),
            ],
        ),
        NavGroup::new(
            Some("Conta"),
            vec![NavEntry::new(
                "settings",
                "settings_outlined",
                "Configurações",
                go("/settings", None),
            )],
        ),
    ]
}

pub fn admin_list_screen(base: &str) -> Widget {
    let reload = Action::from(
        navigate()
            .route_name("/bookings")
            .navigation_style(NavigationStyle::PushReplacementNamed),
    );
    Widget::from(
        WideScreen::new("Reservas")
            .brand("Painel")
            .nav(admin_nav())
            .current("bookings")
            .account("Ana Souza", Some("Unidade Centro"))
            .account_actions([
                side_action("swap_horiz", "Trocar de unidade", go("/units", None)),
                side_action("logout", "Sair", go("/logout", None)),
            ])
            .description("Todas as reservas da unidade, da mais próxima para a mais distante.")
            .actions([app_button("Nova reserva", go("/bookings/new", None))
                .icon("add")
                .compact()
                .into()])
            .state(StateBlock::new().with("query", "").with("view", "upcoming"))
            .children([
                remote_section(
                    NetworkRequest::new(format!("{base}/sections/booking-stats"))
                        .method(Method::Get),
                    skeleton_cards(1),
                    "Não foi possível carregar os números.",
                ),
                view_tabs(
                    "view",
                    &[("upcoming", "Próximas"), ("past", "Anteriores")],
                    Some(reload.clone()),
                ),
                filter_bar(
                    Some(Widget::from(
                        field("query", "Buscar por pessoa ou serviço").icon("search"),
                    )),
                    vec![],
                    vec![icon_action("refresh", "Recarregar", reload)],
                ),
                remote_section(
                    NetworkRequest::new(
                        Expr::text(format!("{base}/sections/bookings-table?view="))
                            + StatePath::key("view"),
                    )
                    .method(Method::Get),
                    skeleton_tiles(5),
                    "Não foi possível carregar as reservas.",
                ),
            ]),
    )
}

/// Seção servida por `GET /sections/booking-stats`.
pub fn booking_stats_section() -> Widget {
    stat_grid(
        4,
        vec![
            stat_card("Hoje", "18", Some("event")),
            stat_card("A confirmar", "4", Some("schedule")),
            stat_card("Faturado no mês", "R$ 12.480", Some("payments")),
            stat_card("Cancelamentos", "2", Some("event_busy")),
        ],
    )
}

/// Seção servida por `GET /sections/bookings-table`: a tabela pronta, ou o vazio no lugar dela.
pub fn bookings_table_section(rows: &[(&str, &str, &str, &str, bool)]) -> Widget {
    if rows.is_empty() {
        return state_view(
            StateKind::Empty,
            "Nenhuma reserva por aqui",
            Some("As próximas reservas aparecem nesta lista."),
            None,
        );
    }
    data_table(
        &[
            TableColumn::new("Pessoa", 3),
            TableColumn::new("Serviço", 3),
            TableColumn::new("Situação", 2),
            TableColumn::new("Valor", 1).end(),
        ],
        rows.iter()
            .map(|(person, service, when, price, confirmed)| {
                TableLine::new(vec![
                    identity_cell(person, Some(when)),
                    Widget::from(txt(*service, MaterialTextStyle::BodyMedium)),
                    if *confirmed {
                        status_chip("Confirmada", Tone::Success, Some("check_circle"))
                    } else {
                        status_chip("A confirmar", Tone::Warning, Some("schedule"))
                    },
                    Widget::from(money(*price, MaterialTextStyle::BodyMedium)),
                ])
                .on_tap(go("/bookings/detail", None))
            })
            .collect(),
    )
}
