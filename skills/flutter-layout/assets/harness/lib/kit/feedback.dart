import 'package:material_ui/material_ui.dart';

import 'actions.dart';
import 'surfaces.dart';
import 'theme.dart';
import 'tokens.dart';

/// Toast. Sucesso no particípio, sem exclamação ("Perfil salvo").
void showFeedback(
  BuildContext context,
  String message, {
  AppTone tone = AppTone.success,
  String? actionLabel,
  VoidCallback? onAction,
}) {
  final onTone = Theme.of(context).extension<AppSemanticColors>()!.onTone;
  final s = Theme.of(context).colorScheme;
  final neutral = tone == AppTone.neutral;
  final foreground = neutral ? s.onInverseSurface : onTone;
  final icon = switch (tone) {
    AppTone.success => Icons.check_circle_outline,
    AppTone.error => Icons.error_outline,
    AppTone.warning => Icons.warning_amber,
    _ => Icons.info_outline,
  };
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        backgroundColor: neutral ? s.inverseSurface : tone.color(context),
        content: Row(
          spacing: AppSpace.md,
          children: [
            Icon(icon, size: AppSize.iconSm, color: foreground),
            Expanded(
              child: Text(
                message,
                style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: foreground),
              ),
            ),
          ],
        ),
        action: actionLabel == null
            ? null
            : SnackBarAction(label: actionLabel, textColor: foreground, onPressed: onAction ?? () {}),
      ),
    );
}

/// Confirmação destrutiva. O diálogo é dono do envio: mostra loading, não
/// fecha no meio e exibe o erro dentro dele. Devolve `true` se executou.
Future<bool> confirmDestructive(
  BuildContext context, {
  required String title,
  required String consequence,
  required String confirmLabel,
  required Future<void> Function() onConfirm,
  String errorMessage = 'Não foi possível concluir. Tente de novo.',
}) async {
  final done = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _ConfirmDialog(title, consequence, confirmLabel, onConfirm, errorMessage),
  );
  return done ?? false;
}

class _ConfirmDialog extends StatefulWidget {
  const _ConfirmDialog(this.title, this.consequence, this.confirmLabel, this.onConfirm, this.errorMessage);

  final String title, consequence, confirmLabel, errorMessage;
  final Future<void> Function() onConfirm;

  @override
  State<_ConfirmDialog> createState() => _ConfirmDialogState();
}

class _ConfirmDialogState extends State<_ConfirmDialog> {
  bool _busy = false;
  bool _failed = false;

  Future<void> _run() async {
    setState(() {
      _busy = true;
      _failed = false;
    });
    try {
      await widget.onConfirm();
      if (mounted) Navigator.pop(context, true);
    } catch (error, stack) {
      FlutterError.reportError(FlutterErrorDetails(exception: error, stack: stack, library: 'kit'));
      if (mounted) {
        setState(() {
          _busy = false;
          _failed = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_busy,
    child: AlertDialog(
      scrollable: true,
      title: Text(widget.title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpace.md,
        children: [
          Text(widget.consequence),
          if (_failed) AppBanner(message: widget.errorMessage, tone: AppTone.error),
        ],
      ),
      actions: [
        TextButton(
          onPressed: _busy ? null : () => Navigator.pop(context, false),
          child: const Text('Voltar'),
        ),
        AppButton(
          label: widget.confirmLabel,
          onPressed: _run,
          loading: _busy,
          variant: AppButtonVariant.danger,
          size: AppButtonSize.medium,
          expanded: false,
        ),
      ],
    ),
  );
}

/// Bottom sheet por cima da navegação, com alça, título e fechar.
Future<T?> showAppSheet<T>(BuildContext context, {required String title, required WidgetBuilder builder}) {
  return showModalBottomSheet<T>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    constraints: const BoxConstraints(maxWidth: AppSize.narrow),
    builder: (context) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.lg),
            child: Row(
              children: [
                Expanded(child: Text(title, style: Theme.of(context).textTheme.headlineSmall)),
                AppIconAction(icon: Icons.close, label: 'Fechar', onPressed: () => Navigator.pop(context)),
              ],
            ),
          ),
          const Divider(),
          Flexible(
            child: SingleChildScrollView(padding: const EdgeInsets.all(AppSpace.lg), child: builder(context)),
          ),
        ],
      ),
    ),
  );
}

/// Barra fixa para detalhe, etapa e resumo. Use em `AppScreen.bottomBar`.
class BottomActionBar extends StatelessWidget {
  const BottomActionBar({super.key, required this.primary, this.secondary, this.caption});

  final Widget primary;
  final Widget? secondary;
  final String? caption;

  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(color: s.surface, boxShadow: AppShadow.barUp(s)),
      child: SafeArea(
        top: false,
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppSize.narrow),
            child: Padding(
              padding: const EdgeInsets.all(AppSpace.lg),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpace.sm,
                children: [
                  if (caption != null) Text(caption!, style: Theme.of(context).textTheme.titleSmall),
                  Row(
                    spacing: AppSpace.sm,
                    children: [
                      if (secondary != null)
                        ConstrainedBox(constraints: const BoxConstraints(maxWidth: 150), child: secondary),
                      Expanded(child: primary),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
