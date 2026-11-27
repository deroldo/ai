import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/app_failure.dart';
import '../data/items_repository.dart';
import '../domain/item.dart';

/// Estado imutável da lista já carregada. Loading e erro da primeira carga
/// ficam no `AsyncValue`.
class ItemsState {
  const ItemsState({
    required this.items,
    required this.page,
    required this.hasMore,
    this.loadingMore = false,
    this.busyIds = const {},
  });

  final List<Item> items;
  final int page;
  final bool hasMore;
  final bool loadingMore;

  /// Itens com escrita em andamento.
  final Set<String> busyIds;

  ItemsState copyWith({
    List<Item>? items,
    int? page,
    bool? hasMore,
    bool? loadingMore,
    Set<String>? busyIds,
  }) => ItemsState(
    items: items ?? this.items,
    page: page ?? this.page,
    hasMore: hasMore ?? this.hasMore,
    loadingMore: loadingMore ?? this.loadingMore,
    busyIds: busyIds ?? this.busyIds,
  );
}

/// Uma instância por filtro: um filtro nunca mostra dados de outro.
class ItemsViewModel extends AsyncNotifier<ItemsState> {
  ItemsViewModel(this.filter);
  final ItemsFilter filter;

  ItemsRepository get _repository => ref.read(itemsRepositoryProvider);

  @override
  Future<ItemsState> build() async {
    final first = await ref.watch(itemsRepositoryProvider).list(filter);
    return ItemsState(items: first.items, page: first.page, hasMore: first.hasMore);
  }

  /// Recarrega sem apagar o conteúdo. O erro fica no estado.
  Future<void> refresh() async {
    ref.invalidateSelf();
    await future.then<void>((_) {}, onError: (Object _) {});
  }

  /// Devolve a falha para a página avisar; a lista visível não muda.
  Future<AppFailure?> loadMore() async {
    final current = state.value;
    if (current == null || state.isLoading || !current.hasMore || current.loadingMore) return null;
    // `alive` fica falso se o provider for descartado ou recarregado no meio.
    final alive = ref;
    state = AsyncData(current.copyWith(loadingMore: true));
    try {
      final next = await _repository.list(filter, page: current.page + 1);
      if (!alive.mounted) return null;
      _update(
        (s) => s.copyWith(
          items: [...s.items, ...next.items],
          page: next.page,
          hasMore: next.hasMore,
          loadingMore: false,
        ),
      );
      return null;
    } on AppFailure catch (failure) {
      if (!alive.mounted) return null;
      _update((s) => s.copyWith(loadingMore: false));
      return failure;
    }
  }

  Future<AppFailure?> setStatus(String id, ItemStatus status) async {
    final current = state.value;
    if (current == null || current.busyIds.contains(id)) return null;
    final alive = ref;
    _update((s) => s.copyWith(busyIds: {...s.busyIds, id}));
    try {
      final updated = await _repository.setStatus(id, status);
      if (!alive.mounted) return null;
      _update(
        (s) => s.copyWith(
          items: [for (final item in s.items) item.id == id ? updated : item],
          busyIds: {...s.busyIds}..remove(id),
        ),
      );
      return null;
    } on AppFailure catch (failure) {
      if (!alive.mounted) return failure;
      _update((s) => s.copyWith(busyIds: {...s.busyIds}..remove(id)));
      return failure;
    }
  }

  /// Parte sempre do estado atual, não do que existia antes do `await`.
  void _update(ItemsState Function(ItemsState) change) {
    final current = state.value;
    if (current != null) state = AsyncData(change(current));
  }
}

final itemsViewModelProvider = AsyncNotifierProvider.autoDispose
    .family<ItemsViewModel, ItemsState, ItemsFilter>(ItemsViewModel.new);
