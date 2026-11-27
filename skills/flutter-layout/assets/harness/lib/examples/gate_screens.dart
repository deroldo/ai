import 'package:material_ui/material_ui.dart';

import '../kit/kit.dart';

/// Receita 10: gates do app (atualização obrigatória, onboarding, login).
class UpdateRequiredExample extends StatelessWidget {
  const UpdateRequiredExample({super.key, required this.onUpdate});
  final VoidCallback onUpdate;

  @override
  Widget build(BuildContext context) => AppScreen(
    children: [
      StateView(
        kind: StateKind.empty,
        icon: Icons.system_update,
        title: 'Atualize o aplicativo',
        message: 'Esta versão não é mais aceita.',
        actionLabel: 'Atualizar',
        onAction: onUpdate,
      ),
    ],
  );
}

class OnboardingExample extends StatefulWidget {
  const OnboardingExample({super.key, required this.onDone});
  final VoidCallback onDone;

  @override
  State<OnboardingExample> createState() => _OnboardingExampleState();
}

class _OnboardingExampleState extends State<OnboardingExample> {
  static const _pages = [
    (Icons.search, 'Encontre um horário'),
    (Icons.event_available, 'Confirme em segundos'),
    (Icons.notifications_none, 'Receba lembretes'),
  ];
  final _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _next() {
    if (_page == _pages.length - 1) return widget.onDone();
    if (AppMotion.reduced(context)) return _controller.jumpToPage(_page + 1);
    _controller.nextPage(duration: AppMotion.normal, curve: AppMotion.standard);
  }

  @override
  Widget build(BuildContext context) {
    final last = _page == _pages.length - 1;
    return AppScreen(
      bottomBar: BottomActionBar(
        caption: '${_page + 1} de ${_pages.length}',
        primary: AppButton(label: last ? 'Começar' : 'Continuar', onPressed: _next),
      ),
      body: Column(
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(onPressed: widget.onDone, child: const Text('Pular')),
          ),
          Expanded(
            child: PageView(
              controller: _controller,
              onPageChanged: (i) => setState(() => _page = i),
              children: [
                for (final (icon, title) in _pages)
                  SingleChildScrollView(
                    child: StateView(kind: StateKind.empty, icon: icon, title: title),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class LoginExample extends StatelessWidget {
  const LoginExample({
    super.key,
    required this.sending,
    required this.onSubmit,
    required this.onForgot,
    this.error,
  });

  final bool sending;
  final String? error;
  final VoidCallback onSubmit;
  final VoidCallback onForgot;

  @override
  Widget build(BuildContext context) => AuthScreen(
    badge: 'Painel',
    title: 'Entrar',
    subtitle: 'Use seu e-mail e senha.',
    footer: 'Acesso restrito à equipe.',
    blockExit: sending,
    children: [
      AppForm(
        children: [
          // Não diz qual campo errou.
          if (error != null) AppBanner(message: error!, tone: AppTone.error),
          AppTextField(
            label: 'E-mail',
            icon: Icons.mail_outline,
            enabled: !sending,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
          ),
          PasswordField(enabled: !sending, onSubmitted: (_) => onSubmit()),
          FormActions(
            primary: AppButton(
              label: 'Entrar',
              loadingLabel: 'Entrando…',
              loading: sending,
              onPressed: onSubmit,
            ),
            secondary: AppButton(
              label: 'Esqueci a senha',
              variant: AppButtonVariant.ghost,
              onPressed: onForgot,
            ),
          ),
        ],
      ),
    ],
  );
}
