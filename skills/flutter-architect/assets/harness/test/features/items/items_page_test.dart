import 'package:arch_harness/app/app.dart';
import 'package:arch_harness/core/config/retry.dart';
import 'package:arch_harness/core/error/app_failure.dart';
import 'package:arch_harness/features/items/data/items_repository.dart';
import 'package:arch_harness/features/items/domain/item.dart';
import 'package:arch_harness/features/items/ui/items_filter_view_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fake_items_repository.dart';

Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  testWidgets('fluxo: erro, retry, busca com debounce, criar e voltar', (tester) async {
    final queries = <String>[];
    var fail = true;
    final repository = FakeItemsRepository()
      ..onList = (ItemsFilter filter, int page) async {
        queries.add(filter.query);
        if (fail) throw const NetworkFailure();
        return const ItemPage(items: [a], page: 0, hasMore: false);
      };

    await tester.pumpWidget(
      ProviderScope(
        retry: noRetry,
        overrides: [itemsRepositoryProvider.overrideWithValue(repository)],
        child: const App(),
      ),
    );
    await settle(tester);
    expect(find.text('Tentar de novo'), findsOneWidget);

    fail = false;
    await tester.tap(find.text('Tentar de novo'));
    await settle(tester);
    expect(find.text('Alfa'), findsOneWidget);

    queries.clear();
    await tester.enterText(find.byType(TextFormField), 'al');
    await tester.enterText(find.byType(TextFormField), 'alfa');
    await tester.pump(ItemsFilterViewModel.debounce);
    await settle(tester);
    expect(queries, ['alfa']);

    await tester.tap(find.byTooltip('Novo item'));
    await settle(tester);
    await tester.enterText(find.byType(TextFormField), 'Beta');
    await tester.tap(find.widgetWithText(FilledButton, 'Criar item'));
    await settle(tester);
    expect(repository.createCalls, 1);
    expect(find.text('Item criado'), findsOneWidget);
    expect(find.text('Alfa'), findsOneWidget);
  });

  testWidgets('refresh que falha avisa e mantém a lista', (tester) async {
    final repository = FakeItemsRepository();
    await tester.pumpWidget(
      ProviderScope(
        retry: noRetry,
        overrides: [itemsRepositoryProvider.overrideWithValue(repository)],
        child: const App(),
      ),
    );
    await settle(tester);
    repository.onList = (_, _) async => throw const NetworkFailure();
    await tester.fling(find.text('Alfa'), const Offset(0, 400), 1000);
    await settle(tester);
    expect(find.text('Alfa'), findsOneWidget);
    expect(find.textContaining('Sem conexão'), findsOneWidget);
  });
}
