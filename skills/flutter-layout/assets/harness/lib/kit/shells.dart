import 'package:material_ui/material_ui.dart';

import 'actions.dart';
import 'surfaces.dart';
import 'theme.dart';
import 'tokens.dart';

/// Centraliza o conteúdo com largura máxima.
class ContentBounds extends StatelessWidget {
  const ContentBounds({super.key, required this.child, this.maxWidth = AppSize.narrow});
  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: child,
    ),
  );
}

/// Coluna rolável com seções a 24 e gutter 16. [onRefresh] liga o puxar para
/// atualizar; [onEndReached] avisa quando falta uma tela para o fim.
class AppScrollBody extends StatelessWidget {
  const AppScrollBody({
    super.key,
    required this.children,
    this.maxWidth = AppSize.narrow,
    this.padding = const EdgeInsets.all(AppSpace.screenH),
    this.onRefresh,
    this.onEndReached,
  });

  final List<Widget> children;
  final double maxWidth;
  final EdgeInsets padding;
  final Future<void> Function()? onRefresh;
  final VoidCallback? onEndReached;

  @override
  Widget build(BuildContext context) {
    Widget scroll = SingleChildScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      physics: onRefresh == null ? null : const AlwaysScrollableScrollPhysics(),
      padding: padding,
      child: ContentBounds(
        maxWidth: maxWidth,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpace.section,
          children: children,
        ),
      ),
    );
    if (onEndReached != null) {
      scroll = NotificationListener<ScrollUpdateNotification>(
        onNotification: (n) {
          if (n.depth == 0 && n.metrics.extentAfter < n.metrics.viewportDimension) onEndReached!();
          return false;
        },
        child: scroll,
      );
    }
    return onRefresh == null ? scroll : RefreshIndicator(onRefresh: onRefresh!, child: scroll);
  }
}

/// Shell de tela estreita. Listas longas (mais de ~50 itens) passam [body]
/// com um `ListView.builder` em vez de [children].
class AppScreen extends StatelessWidget {
  const AppScreen({
    super.key,
    this.title,
    this.children = const [],
    this.body,
    this.actions,
    this.bottomBar,
    this.floatingActionButton,
    this.onRefresh,
    this.onEndReached,
    this.blockExit = false,
  });

  final String? title;
  final List<Widget> children;
  final Widget? body;
  final List<Widget>? actions;
  final Widget? bottomBar;
  final Widget? floatingActionButton;
  final Future<void> Function()? onRefresh;
  final VoidCallback? onEndReached;

  /// `true` durante um envio: voltar fica bloqueado.
  final bool blockExit;

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !blockExit,
    child: Scaffold(
      appBar: title == null ? null : AppBar(title: Text(title!), actions: actions),
      floatingActionButton: floatingActionButton,
      bottomNavigationBar: bottomBar,
      body: SafeArea(
        child: body != null
            ? ContentBounds(child: body!)
            : AppScrollBody(onRefresh: onRefresh, onEndReached: onEndReached, children: children),
      ),
    ),
  );
}

class AppDestination {
  const AppDestination(this.icon, this.selectedIcon, this.label);
  final IconData icon;
  final IconData selectedIcon;
  final String label;
}

/// Navegação inferior em pílula (3 a 5 destinos). Não conhece o router:
/// recebe o índice atual e avisa o toque (inclusive o toque na aba atual,
/// para voltar à raiz). Repita o nome da seção na app bar.
class FloatingNav extends StatelessWidget {
  const FloatingNav({
    super.key,
    required this.destinations,
    required this.currentIndex,
    required this.onSelect,
  });

  final List<AppDestination> destinations;
  final int currentIndex;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: AppSpace.md),
      child: Center(
        heightFactor: 1,
        child: Container(
          height: AppSize.navBar,
          margin: const EdgeInsets.symmetric(horizontal: AppSpace.lg),
          constraints: const BoxConstraints(maxWidth: AppSize.auth),
          decoration: BoxDecoration(
            color: s.inverseSurface,
            borderRadius: AppRadius.brPill,
            boxShadow: AppShadow.panel(s),
          ),
          child: Row(
            children: [
              for (final (i, d) in destinations.indexed)
                Expanded(
                  child: Semantics(
                    selected: i == currentIndex,
                    button: true,
                    label: d.label,
                    child: Tooltip(
                      message: d.label,
                      excludeFromSemantics: true,
                      child: InkResponse(
                        onTap: () => onSelect(i),
                        child: SizedBox(
                          height: AppSize.navBar,
                          child: Center(
                            child: AnimatedContainer(
                              duration: AppMotion.of(context, AppMotion.fast),
                              width: AppSize.navItem,
                              height: AppSize.navItem,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: i == currentIndex ? s.inversePrimary : Colors.transparent,
                              ),
                              child: Icon(
                                i == currentIndex ? d.selectedIcon : d.icon,
                                color: i == currentIndex ? s.inverseSurface : s.onInverseSurface,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class NavEntry {
  const NavEntry(this.id, this.icon, this.label, {this.count});
  final String id;
  final IconData icon;
  final String label;
  final int? count;
}

class NavGroup {
  const NavGroup(this.label, this.entries);
  final String? label;
  final List<NavEntry> entries;
}

class _Sidebar extends StatelessWidget {
  const _Sidebar({
    required this.brand,
    required this.groups,
    required this.currentId,
    required this.onSelect,
    this.footer,
  });

  final String brand;
  final List<NavGroup> groups;
  final String currentId;
  final ValueChanged<String> onSelect;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = theme.colorScheme;
    return Material(
      color: s.inverseSurface,
      child: SafeArea(
        right: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpace.lg),
              child: Eyebrow(brand, color: s.inversePrimary),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: AppSpace.sm),
                children: [
                  for (final group in groups)
                    if (group.entries.isNotEmpty) ...[
                      if (group.label != null)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpace.md,
                            AppSpace.lg,
                            AppSpace.md,
                            AppSpace.xs,
                          ),
                          child: Eyebrow(group.label!, color: s.onInverseSurface),
                        ),
                      for (final e in group.entries) _entry(context, e),
                    ],
                ],
              ),
            ),
            if (footer != null)
              Padding(
                padding: const EdgeInsets.all(AppSpace.md),
                // Tema local: controles do rodapé continuam legíveis no fundo escuro.
                child: IconTheme(
                  data: IconThemeData(color: s.onInverseSurface),
                  child: DefaultTextStyle.merge(
                    style: TextStyle(color: s.onInverseSurface),
                    child: footer!,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _entry(BuildContext context, NavEntry e) {
    final theme = Theme.of(context);
    final s = theme.colorScheme;
    final current = e.id == currentId;
    final color = current ? s.inversePrimary : s.onInverseSurface;
    return Semantics(
      selected: current,
      button: true,
      child: InkWell(
        onTap: () => onSelect(e.id),
        borderRadius: AppRadius.brControl,
        child: Container(
          constraints: const BoxConstraints(minHeight: AppSize.navItem),
          padding: const EdgeInsets.symmetric(horizontal: AppSpace.sm, vertical: AppSpace.sm),
          decoration: BoxDecoration(
            borderRadius: AppRadius.brControl,
            color: current ? s.onInverseSurface.withValues(alpha: .08) : null,
          ),
          child: Row(
            spacing: AppSpace.md,
            children: [
              Container(
                width: 3,
                height: AppSize.iconSm,
                color: current ? s.inversePrimary : Colors.transparent,
              ),
              Icon(e.icon, size: AppSize.iconSm, color: color),
              Expanded(
                child: Text(
                  e.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium!.copyWith(
                    color: color,
                    fontWeight: current ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ),
              if (e.count != null)
                Text('${e.count}', style: theme.textTheme.labelMedium!.copyWith(color: color)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Cabeçalho de página larga: título, apoio e a ação primária.
class PageHeader extends StatelessWidget {
  const PageHeader(this.title, {super.key, this.description, this.help, this.primary});

  final String title;
  final String? description;
  final String? help;
  final Widget? primary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpace.lg,
      runSpacing: AppSpace.md,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(child: Text(title, style: theme.textTheme.headlineMedium)),
                if (help != null)
                  AppIconAction(
                    icon: Icons.help_outline,
                    label: 'Sobre esta página',
                    onPressed: () => showDialog<void>(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: Text(title),
                        content: Text(help!),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Entendi')),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
            if (description != null)
              Text(
                description!,
                style: theme.textTheme.bodyMedium!.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
          ],
        ),
        ?primary,
      ],
    );
  }
}

/// Shell de tela larga. A partir de 1024 o menu lateral é fixo; abaixo vira
/// drawer. O menu orienta, nunca autoriza.
class WideScreen extends StatelessWidget {
  const WideScreen({
    super.key,
    required this.brand,
    required this.groups,
    required this.currentId,
    required this.onSelect,
    required this.header,
    required this.children,
    this.footer,
    this.maxWidth = AppSize.wide,
  });

  final String brand;
  final List<NavGroup> groups;
  final String currentId;
  final ValueChanged<String> onSelect;
  final PageHeader header;
  final List<Widget> children;
  final Widget? footer;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final fixed = constraints.maxWidth >= AppBreakpoint.expanded;
        final compact = constraints.maxWidth < AppBreakpoint.compact;
        final content = AppScrollBody(
          maxWidth: maxWidth,
          padding: EdgeInsets.all(compact ? AppSpace.screenH : AppSpace.xl3),
          children: [header, ...children],
        );
        _Sidebar sidebar(ValueChanged<String> select) =>
            _Sidebar(brand: brand, groups: groups, currentId: currentId, onSelect: select, footer: footer);
        return Scaffold(
          appBar: fixed ? null : AppBar(title: Text(brand)),
          drawer: fixed
              ? null
              : Drawer(
                  child: Builder(
                    builder: (context) => sidebar((id) {
                      Scaffold.of(context).closeDrawer();
                      onSelect(id);
                    }),
                  ),
                ),
          body: fixed
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(width: AppSize.sidebar, child: sidebar(onSelect)),
                    Expanded(child: SafeArea(child: content)),
                  ],
                )
              : SafeArea(child: content),
        );
      },
    );
  }
}

/// Telas de acesso: painel flutuante sobre um véu da marca.
class AuthScreen extends StatelessWidget {
  const AuthScreen({
    super.key,
    required this.title,
    required this.children,
    this.logo,
    this.badge,
    this.subtitle,
    this.footer,
    this.blockExit = false,
  });

  final String title;
  final List<Widget> children;
  final Widget? logo;
  final String? badge;
  final String? subtitle;
  final String? footer;
  final bool blockExit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = theme.colorScheme;
    final muted = s.onSurfaceVariant;
    return PopScope(
      canPop: !blockExit,
      child: Scaffold(
        body: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                s.primary.withValues(alpha: .18),
                s.primary.withValues(alpha: .03),
                s.secondary.withValues(alpha: .12),
              ],
            ),
          ),
          child: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpace.lg),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: AppSize.auth),
                  child: Container(
                    padding: const EdgeInsets.all(AppSpace.xl3),
                    decoration: BoxDecoration(
                      color: s.surface,
                      borderRadius: AppRadius.brPanel,
                      border: Border.all(color: s.outlineVariant),
                      boxShadow: AppShadow.panel(s),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: AppSpace.lg,
                      children: [
                        if (logo != null) Center(child: logo),
                        if (badge != null)
                          Center(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpace.md,
                                vertical: AppSpace.xs,
                              ),
                              decoration: BoxDecoration(
                                color: AppTone.primary.tint(context),
                                borderRadius: AppRadius.brPill,
                              ),
                              child: Text(
                                badge!,
                                style: theme.textTheme.labelMedium!.copyWith(color: s.primary),
                              ),
                            ),
                          ),
                        Text(title, textAlign: TextAlign.center, style: theme.textTheme.headlineMedium),
                        if (subtitle != null)
                          Text(
                            subtitle!,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyMedium!.copyWith(color: muted),
                          ),
                        ...children,
                        if (footer != null)
                          Text(
                            footer!,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodySmall!.copyWith(color: muted),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Painel lateral (tela cheia abaixo de 600). Esc e clique fora fecham, menos
/// quando o conteúdo bloqueia a saída com `PopScope` durante o envio.
Future<T?> showSidePanel<T>(BuildContext context, {required WidgetBuilder builder}) => showGeneralDialog<T>(
  context: context,
  barrierDismissible: true,
  barrierLabel: 'Fechar painel',
  barrierColor: Theme.of(context).colorScheme.scrim.withValues(alpha: .5),
  transitionDuration: AppMotion.of(context, AppMotion.normal),
  pageBuilder: (context, _, _) {
    final width = MediaQuery.sizeOf(context).width;
    return Align(
      alignment: Alignment.centerRight,
      child: SizedBox(
        width: width < AppBreakpoint.compact ? width : AppSize.sidePanel,
        height: double.infinity,
        child: builder(context),
      ),
    );
  },
  transitionBuilder: (context, animation, _, child) => SlideTransition(
    position: animation
        .drive(CurveTween(curve: AppMotion.standard))
        .drive(Tween(begin: const Offset(1, 0), end: Offset.zero)),
    child: child,
  ),
);

/// Conteúdo do painel lateral: cabeçalho e rodapé fixos.
class SidePanel extends StatelessWidget {
  const SidePanel({
    super.key,
    required this.title,
    required this.child,
    required this.primary,
    this.secondary,
    this.busy = false,
  });

  final String title;
  final Widget child;
  final Widget primary;
  final Widget? secondary;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final compact = MediaQuery.sizeOf(context).width < AppBreakpoint.compact;
    return PopScope(
      canPop: !busy,
      child: Material(
        color: theme.colorScheme.surface,
        clipBehavior: Clip.antiAlias,
        borderRadius: compact ? null : const BorderRadius.horizontal(left: Radius.circular(AppRadius.panel)),
        // O Scaffold interno recebe os avisos abertos com o painel visível.
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(AppSpace.xl2, AppSpace.md, AppSpace.sm, AppSpace.md),
                child: Row(
                  children: [
                    Expanded(child: Text(title, style: theme.textTheme.headlineSmall)),
                    AppIconAction(
                      icon: Icons.close,
                      label: 'Fechar',
                      onPressed: busy ? null : () => Navigator.maybePop(context),
                    ),
                  ],
                ),
              ),
              const Divider(),
              Expanded(
                child: SingleChildScrollView(padding: const EdgeInsets.all(AppSpace.xl2), child: child),
              ),
              const Divider(),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  AppSpace.lg,
                  AppSpace.lg,
                  AppSpace.lg,
                  AppSpace.lg + MediaQuery.viewInsetsOf(context).bottom,
                ),
                child: OverflowBar(
                  alignment: MainAxisAlignment.spaceBetween,
                  overflowAlignment: OverflowBarAlignment.end,
                  spacing: AppSpace.sm,
                  children: [secondary ?? const SizedBox.shrink(), primary],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
