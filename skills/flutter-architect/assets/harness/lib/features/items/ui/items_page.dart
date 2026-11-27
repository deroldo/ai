import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kit_harness/kit/kit.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../core/error/app_failure.dart';
import '../../../core/ui/async_region_state.dart';
import '../../../core/ui/failure_message.dart';
import '../domain/item.dart';
import 'items_filter_view_model.dart';
import 'items_view.dart';
import 'items_view_model.dart';

/// Container: liga view models à view e cuida de navegação e avisos.
class ItemsPage extends ConsumerWidget {
  const ItemsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(itemsFilterProvider);
    final provider = itemsViewModelProvider(filter);
    final value = ref.watch(provider);

    Future<void> report(Future<AppFailure?> action) async {
      final failure = await action;
      if (failure != null && context.mounted) {
        showFeedback(context, failureMessage(failure), tone: AppTone.error);
      }
    }

    // Falha de refresh com a lista na tela: mantém o conteúdo e avisa.
    ref.listen(provider, (previous, next) {
      if (next.hasError && next.hasValue && !next.isLoading) {
        showFeedback(context, failureMessage(next.error!), tone: AppTone.error);
      }
    });

    return ItemsView(
      state: value.toRegion(),
      filter: filter,
      onSearch: ref.read(itemsFilterProvider.notifier).search,
      onStatus: ref.read(itemsFilterProvider.notifier).selectStatus,
      onRetry: () => ref.invalidate(provider),
      onRefresh: () => ref.read(provider.notifier).refresh(),
      onEndReached: () => report(ref.read(provider.notifier).loadMore()),
      onToggle: (item) => report(
        ref
            .read(provider.notifier)
            .setStatus(item.id, item.status == ItemStatus.active ? ItemStatus.paused : ItemStatus.active),
      ),
      onCreate: () => context.push(Routes.newItem),
    );
  }
}
