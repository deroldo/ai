import 'package:material_ui/material_ui.dart';

import 'actions.dart';
import 'theme.dart';
import 'tokens.dart';

/// Colunas de largura igual cuja altura segue o conteúdo (sem proporção fixa,
/// então texto ampliado não estoura).
class AppGrid extends StatelessWidget {
  const AppGrid({super.key, required this.children, this.minItemWidth = 150, this.maxColumns = 4});

  final List<Widget> children;
  final double minItemWidth;
  final int maxColumns;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final scaled = MediaQuery.textScalerOf(context).scale(minItemWidth);
        final columns = ((constraints.maxWidth + AppSpace.md) / (scaled + AppSpace.md)).floor().clamp(
          1,
          maxColumns,
        );
        final width = (constraints.maxWidth - AppSpace.md * (columns - 1)) / columns;
        return Wrap(
          spacing: AppSpace.md,
          runSpacing: AppSpace.md,
          children: [for (final c in children) SizedBox(width: width, child: c)],
        );
      },
    );
  }
}

/// Cartão base. [selected] muda borda, sombra e mostra o check: a seleção
/// nunca depende só de cor.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.onTap,
    this.selected,
    this.padding = const EdgeInsets.all(AppSpace.lg),
  });

  final Widget child;
  final VoidCallback? onTap;

  /// `null` = cartão não selecionável.
  final bool? selected;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    final isSelected = selected ?? false;
    final content = selected == null
        ? child
        : Row(
            children: [
              Expanded(child: child),
              const SizedBox(width: AppSpace.sm),
              Icon(
                isSelected ? Icons.check_circle : Icons.radio_button_unchecked,
                color: isSelected ? s.primary : s.outline,
              ),
            ],
          );
    return Semantics(
      selected: selected,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: AppRadius.brCard,
          boxShadow: isSelected ? AppShadow.selected(s) : AppShadow.card(s),
        ),
        child: Material(
          color: s.surface,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: AppRadius.brCard,
            side: BorderSide(color: isSelected ? s.primary : s.outlineVariant, width: isSelected ? 2 : 1),
          ),
          child: InkWell(
            onTap: onTap,
            child: Padding(padding: padding, child: content),
          ),
        ),
      ),
    );
  }
}

class Eyebrow extends StatelessWidget {
  const Eyebrow(this.text, {super.key, this.color});
  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      text.toUpperCase(),
      semanticsLabel: text,
      style: theme.textTheme.eyebrow.copyWith(color: color ?? theme.colorScheme.onSurfaceVariant),
    );
  }
}

class GroupLabel extends StatelessWidget {
  const GroupLabel(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(left: AppSpace.xs, bottom: AppSpace.meta),
      child: Text(
        text.toUpperCase(),
        semanticsLabel: text,
        style: theme.textTheme.groupLabel.copyWith(color: theme.colorScheme.onSurfaceVariant),
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  const SectionHeader(this.title, {super.key, this.count, this.actionLabel, this.onAction});

  final String title;

  /// Só quando o total é real e completo.
  final int? count;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Expanded(
          child: Text.rich(
            TextSpan(
              text: title,
              children: [
                if (count != null)
                  TextSpan(
                    text: '  $count',
                    style: theme.textTheme.labelMedium!.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  ),
              ],
            ),
            style: theme.textTheme.titleMedium,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (actionLabel != null)
          AppButton(
            label: actionLabel!,
            onPressed: onAction,
            variant: AppButtonVariant.ghost,
            size: AppButtonSize.small,
            expanded: false,
          ),
      ],
    );
  }
}

/// Cabeçalho + conteúdo com espaçamento padrão.
class AppSection extends StatelessWidget {
  const AppSection({super.key, required this.header, required this.children});

  final SectionHeader header;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: AppSpace.md,
    children: [header, ...children],
  );
}

/// Círculo com tinta atrás do ícone: a principal forma de a cor entrar.
class IconAvatar extends StatelessWidget {
  const IconAvatar(this.icon, {super.key, this.tone = AppTone.primary, this.size = AppSize.avatar});

  final IconData icon;
  final AppTone tone;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(color: tone.tint(context), shape: BoxShape.circle),
    child: Icon(icon, size: size / 2, color: tone.color(context)),
  );
}

/// Foto ou iniciais sobre um tom estável por nome.
class AppAvatar extends StatelessWidget {
  const AppAvatar(this.name, {super.key, this.image, this.size = AppSize.avatar});

  final String name;
  final ImageProvider? image;
  final double size;

  static const _tones = [AppTone.primary, AppTone.secondary, AppTone.info, AppTone.success, AppTone.warning];

  static AppTone toneFor(String name) =>
      _tones[name.runes.fold(0, (a, r) => (a * 31 + r) & 0x7fffffff) % _tones.length];

  static String initials(String name) {
    final words = name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    if (words.isEmpty) return '?';
    final picked = words.length == 1 ? [words.first] : [words.first, words.last];
    return picked.map((w) => String.fromCharCode(w.runes.first).toUpperCase()).join();
  }

  @override
  Widget build(BuildContext context) {
    final tone = toneFor(name);
    final fallback = Center(
      child: Text(
        initials(name),
        textScaler: TextScaler.noScaling,
        style: TextStyle(fontSize: size * .4, fontWeight: FontWeight.w700, color: tone.color(context)),
      ),
    );
    return Semantics(
      label: name,
      excludeSemantics: true,
      child: ClipOval(
        child: Container(
          width: size,
          height: size,
          color: tone.tint(context, .16),
          child: image == null
              ? fallback
              : Image(image: image!, fit: BoxFit.cover, errorBuilder: (_, _, _) => fallback),
        ),
      ),
    );
  }
}

/// Linha de lista. Chevron indica navegação; ação destrutiva usa `error` e
/// não tem chevron.
class AppListItem extends StatelessWidget {
  const AppListItem({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.destructive = false,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = theme.colorScheme;
    return ListTile(
      onTap: onTap,
      minTileHeight: 56,
      contentPadding: const EdgeInsets.symmetric(horizontal: AppSpace.lg, vertical: AppSpace.xs),
      leading: leading,
      title: Text(
        title,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: theme.textTheme.titleSmall!.copyWith(color: destructive ? s.error : null),
      ),
      subtitle: subtitle == null
          ? null
          : Text(
              subtitle!,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall!.copyWith(color: s.onSurfaceVariant),
            ),
      iconColor: destructive ? s.error : s.onSurfaceVariant,
      trailing: trailing ?? (onTap != null && !destructive ? const Icon(Icons.chevron_right) : null),
    );
  }
}

/// Um cartão com itens e divisor recuado. Grupo vazio some, com o rótulo.
class GroupedList extends StatelessWidget {
  const GroupedList({super.key, this.label, required this.children});

  final String? label;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (label != null) GroupLabel(label!),
        Card(
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (final (i, child) in children.indexed) ...[if (i > 0) const Divider(indent: 56), child],
            ],
          ),
        ),
      ],
    );
  }
}

/// Ícone 16 + texto apagado.
class MetaRow extends StatelessWidget {
  const MetaRow(this.icon, this.text, {super.key});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onSurfaceVariant;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpace.meta,
      children: [
        Icon(icon, size: AppSize.iconMeta, color: color),
        Flexible(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall!.copyWith(color: color),
          ),
        ),
      ],
    );
  }
}

class SummaryRow {
  const SummaryRow(this.label, this.value);
  final String label;

  /// Já formatado (moeda, data).
  final String value;
}

class SummaryBlock extends StatelessWidget {
  const SummaryBlock({super.key, required this.rows, this.total});
  final List<SummaryRow> rows;
  final SummaryRow? total;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final muted = text.bodyMedium!.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant);
    // O valor ocupa só o que precisa (até 60%) e encosta à direita.
    Widget line(SummaryRow r, TextStyle label, TextStyle value) => LayoutBuilder(
      builder: (context, c) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpace.md,
        children: [
          Expanded(child: Text(r.label, style: label)),
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: c.maxWidth * .6),
            child: Text(r.value, style: value, textAlign: TextAlign.end),
          ),
        ],
      ),
    );
    return Column(
      spacing: AppSpace.sm,
      children: [
        for (final r in rows) line(r, muted, text.bodyMedium!.copyWith(fontWeight: FontWeight.w600)),
        if (total != null) ...[
          const Divider(),
          line(total!, text.titleSmall!.copyWith(fontWeight: FontWeight.w700), text.money),
        ],
      ],
    );
  }
}

/// Informação que muda o que a pessoa faz.
class AppBanner extends StatelessWidget {
  const AppBanner({
    super.key,
    required this.message,
    this.title,
    this.tone = AppTone.info,
    this.actionLabel,
    this.onAction,
  });

  final String message;
  final String? title;
  final AppTone tone;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final color = tone.color(context);
    final icon = switch (tone) {
      AppTone.success => Icons.check_circle_outline,
      AppTone.warning => Icons.warning_amber,
      AppTone.error => Icons.error_outline,
      _ => Icons.info_outline,
    };
    return Semantics(
      container: true,
      liveRegion: tone == AppTone.error,
      child: Container(
        padding: const EdgeInsets.all(AppSpace.md),
        decoration: BoxDecoration(color: tone.tint(context), borderRadius: AppRadius.brControl),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpace.md,
          children: [
            Icon(icon, size: AppSize.iconSm, color: color),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (title != null) Text(title!, style: text.titleSmall!.copyWith(color: color)),
                  Text(message, style: text.bodyMedium),
                  if (actionLabel != null) TextButton(onPressed: onAction, child: Text('$actionLabel →')),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Par rótulo/valor do detalhe de um registro.
class FieldPair extends StatelessWidget {
  const FieldPair(this.label, this.value, {super.key});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: AppSpace.xs,
    children: [
      Eyebrow(label),
      Text(value, style: Theme.of(context).textTheme.bodyMedium),
    ],
  );
}

/// Avatar + nome + apoio: primeira coluna de tabela de pessoas.
class IdentityCell extends StatelessWidget {
  const IdentityCell(this.name, {super.key, this.subtitle});
  final String name;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      spacing: AppSpace.md,
      children: [
        AppAvatar(name, size: 36),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: theme.textTheme.titleSmall),
              if (subtitle != null)
                Text(
                  subtitle!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall!.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
