import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/app_failure.dart';
import '../data/items_repository.dart';
import 'items_view_model.dart';

class ItemFormState {
  const ItemFormState({this.submitting = false, this.failure});
  final bool submitting;
  final AppFailure? failure;
}

class ItemFormViewModel extends Notifier<ItemFormState> {
  @override
  ItemFormState build() => const ItemFormState();

  /// `true` = salvo. Navegação e aviso são da página.
  Future<bool> submit(String title) async {
    if (state.submitting) return false;
    final alive = ref;
    state = const ItemFormState(submitting: true);
    try {
      await ref.read(itemsRepositoryProvider).create(title.trim());
      if (!alive.mounted) return false;
      ref.invalidate(itemsViewModelProvider);
      state = const ItemFormState();
      return true;
    } on AppFailure catch (failure) {
      if (alive.mounted) state = ItemFormState(failure: failure);
      return false;
    }
  }
}

final itemFormViewModelProvider = NotifierProvider.autoDispose<ItemFormViewModel, ItemFormState>(
  ItemFormViewModel.new,
);
