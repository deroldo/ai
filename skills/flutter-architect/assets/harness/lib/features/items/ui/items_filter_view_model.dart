import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/item.dart';

/// Filtro da lista, separado dos dados. A busca tem debounce.
class ItemsFilterViewModel extends Notifier<ItemsFilter> {
  static const debounce = Duration(milliseconds: 400);
  Timer? _timer;

  @override
  ItemsFilter build() {
    ref.onDispose(() => _timer?.cancel());
    return (query: '', status: null);
  }

  void search(String text) {
    _timer?.cancel();
    _timer = Timer(debounce, () => state = (query: text.trim(), status: state.status));
  }

  void selectStatus(ItemStatus? status) => state = (query: state.query, status: status);
}

final itemsFilterProvider = NotifierProvider.autoDispose<ItemsFilterViewModel, ItemsFilter>(
  ItemsFilterViewModel.new,
);
