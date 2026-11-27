import 'package:material_ui/material_ui.dart';

import 'actions.dart';
import 'surfaces.dart';
import 'theme.dart';
import 'tokens.dart';

/// Apresentação de um valor de status do contrato. Mapeie valor → [StatusStyle]
/// num único lugar; valor desconhecido não mostra chip.
class StatusStyle {
  const StatusStyle(this.label, this.tone, this.icon, {required this.meaning, required this.nextStep});

  final String label;
  final AppTone tone;
  final IconData icon;
  final String meaning;
  final String nextStep;
}

class StatusChip extends StatelessWidget {
  const StatusChip(this.style, {super.key});
  final StatusStyle style;

  @override
  Widget build(BuildContext context) {
    final color = style.tone.color(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.md, vertical: AppSpace.xs),
      decoration: BoxDecoration(color: style.tone.tint(context), borderRadius: AppRadius.brPill),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpace.xs,
        children: [
          Icon(style.icon, size: 14, color: color),
          Flexible(
            child: Text(
              style.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelMedium!.copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }
}

/// "?" que explica o status. Use no detalhe, não dentro de cartão tocável.
class StatusHelp extends StatelessWidget {
  const StatusHelp(this.style, {super.key});
  final StatusStyle style;

  @override
  Widget build(BuildContext context) => AppIconAction(
    icon: Icons.help_outline,
    label: 'O que significa ${style.label}',
    onPressed: () => showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(style.label),
        content: Text('${style.meaning}\n\n${style.nextStep}'),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Entendi'))],
      ),
    ),
  );
}

class MetricDelta {
  const MetricDelta(this.label, {required this.positive, required this.period});

  /// Já formatado, ex.: "+8%".
  final String label;
  final bool positive;
  final String period;
}

/// Indicador. Sem dado real o cartão não é montado; sem período anterior,
/// [delta] fica nulo.
class StatCard extends StatelessWidget {
  const StatCard({super.key, required this.label, required this.value, this.icon, this.delta});

  final String label;
  final String value;
  final IconData? icon;
  final MetricDelta? delta;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpace.sm,
        children: [
          if (icon != null)
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppTone.primary.tint(context),
                borderRadius: AppRadius.brControl,
              ),
              child: Icon(icon, size: AppSize.iconSm, color: theme.colorScheme.primary),
            ),
          Eyebrow(label),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              maxLines: 1,
              style: theme.textTheme.displaySmall!.copyWith(fontWeight: FontWeight.w800),
            ),
          ),
          if (delta != null) ...[
            StatusChip(
              StatusStyle(
                delta!.label,
                delta!.positive ? AppTone.success : AppTone.error,
                delta!.positive ? Icons.arrow_upward : Icons.arrow_downward,
                meaning: '',
                nextStep: '',
              ),
            ),
            Text(
              delta!.period,
              style: theme.textTheme.bodySmall!.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
        ],
      ),
    );
  }
}

/// A âncora invertida da vista: no máximo uma, e só para o que pede atenção.
class HeroCard extends StatelessWidget {
  const HeroCard({super.key, required this.title, this.eyebrow, this.body, this.actionLabel, this.onAction});

  final String title;
  final String? eyebrow;
  final String? body;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(AppSpace.xl2),
      decoration: BoxDecoration(
        color: s.inverseSurface,
        borderRadius: AppRadius.brPanel,
        boxShadow: AppShadow.panel(s),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpace.sm,
        children: [
          if (eyebrow != null) Eyebrow(eyebrow!, color: s.inversePrimary),
          Text(title, style: theme.textTheme.headlineSmall!.copyWith(color: s.onInverseSurface)),
          if (body != null)
            Text(body!, style: theme.textTheme.bodyMedium!.copyWith(color: s.onInverseSurface)),
          if (actionLabel != null)
            Padding(
              padding: const EdgeInsets.only(top: AppSpace.sm),
              child: FilledButton(
                onPressed: onAction,
                style: FilledButton.styleFrom(
                  backgroundColor: s.inversePrimary,
                  foregroundColor: s.inverseSurface,
                ),
                child: Text(actionLabel!),
              ),
            ),
        ],
      ),
    );
  }
}
