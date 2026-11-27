import 'package:material_ui/material_ui.dart';

import 'theme.dart';
import 'tokens.dart';

enum AppButtonVariant { primary, secondary, outline, ghost, danger }

enum AppButtonSize {
  small(AppSize.buttonSm),
  medium(AppSize.buttonMd),
  large(AppSize.buttonLg);

  const AppButtonSize(this.height);
  final double height;
}

/// Botão do kit sobre os botões nativos. Com [loading] fica desabilitado, o
/// que bloqueia o duplo envio.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.size = AppButtonSize.large,
    this.icon,
    this.loading = false,
    this.loadingLabel,
    this.expanded = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final IconData? icon;
  final bool loading;

  /// Gerúndio exibido durante o envio ("Salvando…"). Sem ele, só o spinner.
  final String? loadingLabel;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    final onTap = loading ? null : onPressed;
    final minimum = Size(expanded ? double.infinity : AppSize.target, size.height);
    var style = ButtonStyle(minimumSize: WidgetStatePropertyAll(minimum));

    final child = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (loading)
          Padding(
            padding: EdgeInsets.only(right: loadingLabel == null ? 0 : AppSpace.sm),
            child: SizedBox.square(
              dimension: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: s.onSurfaceVariant,
                semanticsLabel: label,
              ),
            ),
          )
        else if (icon != null)
          Padding(
            padding: const EdgeInsets.only(right: AppSpace.sm),
            child: Icon(icon, size: AppSize.iconSm),
          ),
        if (!loading || loadingLabel != null)
          Flexible(
            child: Text(loading ? loadingLabel! : label, maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
      ],
    );

    return switch (variant) {
      AppButtonVariant.primary => FilledButton(onPressed: onTap, style: style, child: child),
      AppButtonVariant.secondary => FilledButton(
        onPressed: onTap,
        style: style.merge(
          FilledButton.styleFrom(
            backgroundColor: s.secondaryContainer,
            foregroundColor: s.onSecondaryContainer,
          ),
        ),
        child: child,
      ),
      AppButtonVariant.danger => FilledButton(
        onPressed: onTap,
        style: style.merge(FilledButton.styleFrom(backgroundColor: s.error, foregroundColor: s.onError)),
        child: child,
      ),
      AppButtonVariant.outline => OutlinedButton(onPressed: onTap, style: style, child: child),
      AppButtonVariant.ghost => TextButton(onPressed: onTap, style: style, child: child),
    };
  }
}

/// Botão só de ícone. O rótulo é obrigatório (tooltip e leitor de tela).
class AppIconAction extends StatelessWidget {
  const AppIconAction({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.color,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final Color? color;

  @override
  Widget build(BuildContext context) =>
      IconButton(icon: Icon(icon), tooltip: label, onPressed: onPressed, color: color);
}

/// Atalho em grade na home (3 a 4 por linha).
class QuickAction extends StatelessWidget {
  const QuickAction({super.key, required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpace.sm),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: AppSize.avatar / 2,
                backgroundColor: AppTone.primary.tint(context, .08),
                child: Icon(icon, color: AppTone.primary.color(context)),
              ),
              const SizedBox(height: AppSpace.meta),
              Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall!.copyWith(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
