import 'package:kit_harness/kit/kit.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/item.dart';
import 'items_view_model.dart';

/// View pura: só valores e callbacks, sem Riverpod. Layout pela skill
/// `flutter-layout`.
class ItemsView extends StatelessWidget {
  const ItemsView({
    super.key,
    required this.state,
    required this.filter,
    required this.onSearch,
    required this.onStatus,
    required this.onRetry,
    required this.onRefresh,
    required this.onEndReached,
    required this.onToggle,
    required this.onCreate,
  });

  final RegionState<ItemsState> state;
  final ItemsFilter filter;
  final ValueChanged<String> onSearch;
  final ValueChanged<ItemStatus?> onStatus;
  final VoidCallback onRetry;
  final Future<void> Function() onRefresh;
  final VoidCallback onEndReached;
  final ValueChanged<Item> onToggle;
  final VoidCallback onCreate;

  bool get _filtered => filter.query.isNotEmpty || filter.status != null;

  @override
  Widget build(BuildContext context) => AppScreen(
    title: 'Itens',
    actions: [AppIconAction(icon: Icons.add, label: 'Novo item', onPressed: onCreate)],
    onRefresh: onRefresh,
    onEndReached: onEndReached,
    children: [
      AppTextField(label: 'Buscar por nome', icon: Icons.search, onChanged: onSearch),
      FilterChips<ItemStatus?>(
        options: const [
          AppOption(null, 'Todos'),
          AppOption(ItemStatus.active, 'Ativos'),
          AppOption(ItemStatus.paused, 'Pausados'),
        ],
        selected: filter.status,
        onSelected: onStatus,
      ),
      AsyncRegion<ItemsState>(
        state: state,
        skeleton: Skeletons.tiles(),
        onRetry: onRetry,
        isEmpty: (s) => s.items.isEmpty,
        empty: _filtered
            // Para "Limpar filtro" funcionar com a busca, o campo precisa de controller.
            ? const StateView(
                kind: StateKind.emptyFiltered,
                title: 'Nenhum resultado',
                message: 'Ajuste a busca ou o filtro.',
              )
            : StateView(
                kind: StateKind.empty,
                title: 'Você ainda não criou nenhum item',
                actionLabel: 'Criar item',
                onAction: onCreate,
              ),
        builder: (context, s) => Column(
          spacing: AppSpace.lg,
          children: [
            GroupedList(children: [for (final item in s.items) _tile(item, s)]),
            if (s.loadingMore) Skeletons.tiles(1),
            if (s.hasMore && !s.loadingMore)
              AppButton(
                label: 'Carregar mais',
                variant: AppButtonVariant.ghost,
                onPressed: onEndReached,
                expanded: false,
              ),
          ],
        ),
      ),
    ],
  );

  Widget _tile(Item item, ItemsState s) => AppListItem(
    key: ValueKey(item.id),
    title: item.title,
    leading: const IconAvatar(Icons.inventory_2_outlined),
    trailing: item.status == ItemStatus.unknown
        ? null
        : Switch(
            value: item.status == ItemStatus.active,
            onChanged: s.busyIds.contains(item.id) ? null : (_) => onToggle(item),
          ),
  );
}
