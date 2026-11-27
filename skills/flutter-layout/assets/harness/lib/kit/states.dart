import 'package:material_ui/material_ui.dart';

import 'actions.dart';
import 'theme.dart';
import 'tokens.dart';

/// Estado de uma região assíncrona. O projeto converte o estado da própria
/// lib (AsyncValue, Bloc, setState) para este tipo.
sealed class RegionState<T> {
  const RegionState();
}

final class RegionLoading<T> extends RegionState<T> {
  const RegionLoading();
}

final class RegionError<T> extends RegionState<T> {
  const RegionError(this.message);

  /// Mensagem já traduzida para a pessoa, nunca `e.toString()`.
  final String message;
}

final class RegionData<T> extends RegionState<T> {
  const RegionData(this.data);
  final T data;
}

/// Mostra exatamente um dos quatro estados. Erro nunca cai no vazio.
class AsyncRegion<T> extends StatelessWidget {
  const AsyncRegion({
    super.key,
    required this.state,
    required this.skeleton,
    required this.onRetry,
    required this.builder,
    this.isEmpty,
    this.empty,
    this.compact = false,
  }) : assert((isEmpty == null) == (empty == null), 'isEmpty e empty andam juntos');

  final RegionState<T> state;
  final Widget skeleton;
  final VoidCallback onRetry;
  final Widget Function(BuildContext, T) builder;
  final bool Function(T)? isEmpty;
  final Widget? empty;

  /// Erro em linha, para uma seção dentro de uma tela maior.
  final bool compact;

  @override
  Widget build(BuildContext context) => switch (state) {
    RegionLoading() => Semantics(label: 'Carregando', child: skeleton),
    RegionError(:final message) =>
      compact
          ? CompactState(message: message, actionLabel: 'Tentar de novo', onAction: onRetry)
          : StateView.error(message: message, onRetry: onRetry),
    RegionData(:final data) => (isEmpty?.call(data) ?? false) ? empty! : builder(context, data),
  };
}

enum StateKind {
  empty(Icons.inbox_outlined, AppTone.primary),
  emptyFiltered(Icons.search_off, AppTone.primary),
  error(Icons.error_outline, AppTone.error),
  offline(Icons.wifi_off, AppTone.warning),
  forbidden(Icons.lock_outline, AppTone.neutral);

  const StateKind(this.icon, this.tone);
  final IconData icon;
  final AppTone tone;
}

class StateView extends StatelessWidget {
  const StateView({
    super.key,
    required this.kind,
    required this.title,
    this.message,
    this.icon,
    this.actionLabel,
    this.onAction,
  });

  const StateView.error({
    super.key,
    this.title = 'Não foi possível carregar',
    this.message,
    required VoidCallback onRetry,
  }) : kind = StateKind.error,
       icon = null,
       actionLabel = 'Tentar de novo',
       onAction = onRetry;

  final StateKind kind;
  final String title;
  final String? message;
  final IconData? icon;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpace.xl2),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(color: kind.tone.tint(context), shape: BoxShape.circle),
              child: Icon(icon ?? kind.icon, size: 34, color: kind.tone.color(context)),
            ),
            const SizedBox(height: AppSpace.xl),
            Text(title, textAlign: TextAlign.center, style: theme.textTheme.titleMedium),
            if (message != null) ...[
              const SizedBox(height: AppSpace.sm),
              Text(
                message!,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium!.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            ],
            if (actionLabel != null) ...[
              const SizedBox(height: AppSpace.xl2),
              AppButton(
                label: actionLabel!,
                onPressed: onAction,
                size: AppButtonSize.medium,
                variant: AppButtonVariant.outline,
                expanded: false,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class CompactState extends StatelessWidget {
  const CompactState({super.key, required this.message, this.actionLabel, this.onAction});

  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    return Wrap(
      spacing: AppSpace.sm,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Icon(Icons.info_outline, size: AppSize.iconSm, color: muted),
        Text(message, style: theme.textTheme.bodyMedium!.copyWith(color: muted)),
        if (actionLabel != null) TextButton(onPressed: onAction, child: Text(actionLabel!)),
      ],
    );
  }
}

/// Bloco de skeleton. Pulsa, ou fica estático com "reduzir movimento".
class SkeletonBox extends StatefulWidget {
  const SkeletonBox({super.key, this.width, this.height = 12, this.radius = AppRadius.control});
  const SkeletonBox.circle(double size, {super.key}) : width = size, height = size, radius = AppRadius.pill;

  final double? width;
  final double height;
  final double radius;

  @override
  State<SkeletonBox> createState() => _SkeletonBoxState();
}

class _SkeletonBoxState extends State<SkeletonBox> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppMotion.pulse,
    value: 1,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (AppMotion.reduced(context)) {
      _controller
        ..stop()
        ..value = 1;
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: _controller.drive(Tween(begin: .45, end: 1)),
    child: Container(
      width: widget.width,
      height: widget.height,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(widget.radius),
      ),
    ),
  );
}

/// Skeletons com o formato do conteúdo final.
abstract final class Skeletons {
  static Widget tiles([int count = 6]) => _list(count, (i) {
    return Row(
      spacing: AppSpace.md,
      children: [
        const SkeletonBox.circle(AppSize.avatar),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpace.sm,
            children: [
              FractionallySizedBox(widthFactor: i.isEven ? .6 : .45, child: const SkeletonBox()),
              FractionallySizedBox(widthFactor: i.isEven ? .8 : .7, child: const SkeletonBox()),
            ],
          ),
        ),
      ],
    );
  });

  static Widget cards([int count = 3]) => _list(
    count,
    (_) => Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpace.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpace.md,
          children: const [
            Row(
              spacing: AppSpace.md,
              children: [
                SkeletonBox.circle(AppSize.avatar),
                Expanded(child: SkeletonBox(height: 16)),
              ],
            ),
            SkeletonBox(),
            SkeletonBox(width: 64, height: 20, radius: AppRadius.pill),
          ],
        ),
      ),
    ),
  );

  static Widget form([int fields = 3]) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpace.lg,
    children: [
      for (var i = 0; i < fields; i++)
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpace.sm,
          children: [SkeletonBox(width: 96), SkeletonBox(height: 52)],
        ),
      const SkeletonBox(height: AppSize.buttonLg),
    ],
  );

  static Widget detail() => const Column(
    spacing: AppSpace.md,
    children: [
      SkeletonBox.circle(72),
      SkeletonBox(width: 180, height: 18),
      SkeletonBox(width: 120, height: 14),
      SkeletonBox(height: 96, radius: AppRadius.card),
      SkeletonBox(height: 96, radius: AppRadius.card),
    ],
  );

  static Widget _list(int count, Widget Function(int) item) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpace.md,
    children: [for (var i = 0; i < count; i++) item(i)],
  );
}
