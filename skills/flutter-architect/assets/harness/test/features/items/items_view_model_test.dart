import 'dart:async';

import 'package:arch_harness/core/config/retry.dart';
import 'package:arch_harness/core/error/app_failure.dart';
import 'package:arch_harness/core/ui/async_region_state.dart';
import 'package:arch_harness/features/items/data/items_repository.dart';
import 'package:arch_harness/features/items/domain/item.dart';
import 'package:arch_harness/features/items/ui/item_form_view_model.dart';
import 'package:arch_harness/features/items/ui/items_view_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kit_harness/kit/kit.dart';

import 'fake_items_repository.dart';

const ItemsFilter all = (query: '', status: null);
const ItemsFilter paused = (query: '', status: ItemStatus.paused);

ItemPage page(List<Item> items, {int number = 0, bool more = false}) =>
    ItemPage(items: items, page: number, hasMore: more);

Future<void> tick() => Future<void>.delayed(Duration.zero);

void main() {
  late FakeItemsRepository repository;
  late ProviderContainer container;

  setUp(() {
    repository = FakeItemsRepository();
    container = ProviderContainer.test(
      retry: noRetry,
      overrides: [itemsRepositoryProvider.overrideWithValue(repository)],
    );
  });

  /// Mantém o provider vivo, como uma tela observando.
  RegionState<ItemsState> region(ItemsFilter filter) =>
      container.read(itemsViewModelProvider(filter)).toRegion();
  void watch(ItemsFilter filter) => container.listen(itemsViewModelProvider(filter), (_, _) {});
  ItemsViewModel viewModel([ItemsFilter filter = all]) =>
      container.read(itemsViewModelProvider(filter).notifier);
  List<String> titles([ItemsFilter filter = all]) =>
      container.read(itemsViewModelProvider(filter)).requireValue.items.map((i) => i.title).toList();

  test('primeira carga: loading e depois dados', () async {
    watch(all);
    expect(region(all), isA<RegionLoading<ItemsState>>());
    await container.read(itemsViewModelProvider(all).future);
    expect(region(all), isA<RegionData<ItemsState>>());
  });

  test('erro aparece na hora, sem repetição automática', () async {
    repository.onList = (_, _) async => throw const NetworkFailure();
    watch(all);
    await tick();
    final state = region(all);
    expect(state, isA<RegionError<ItemsState>>());
    expect((state as RegionError<ItemsState>).message, contains('Sem conexão'));
    expect(repository.listCalls, 1);
  });

  test('com o retry padrão do Riverpod 3 o erro não aparece na hora', () async {
    final defaults = ProviderContainer.test(
      overrides: [itemsRepositoryProvider.overrideWithValue(repository)],
    );
    repository.onList = (_, _) async => throw const NetworkFailure();
    defaults.listen(itemsViewModelProvider(all), (_, _) {});
    await tick();
    expect(defaults.read(itemsViewModelProvider(all)).toRegion(), isA<RegionLoading<ItemsState>>());
  });

  test('tentar de novo depois do erro mostra loading e depois dados', () async {
    repository.onList = (_, _) async => throw const NetworkFailure();
    watch(all);
    await tick();
    final gate = Completer<ItemPage>();
    repository.onList = (_, _) => gate.future;
    container.invalidate(itemsViewModelProvider(all));
    await tick();
    expect(region(all), isA<RegionLoading<ItemsState>>());
    gate.complete(page([a]));
    await tick();
    expect(region(all), isA<RegionData<ItemsState>>());
  });

  test('filtro novo que falha não mostra dados do filtro anterior', () async {
    repository.onList = (filter, _) async => filter == all ? page([a]) : throw const NetworkFailure();
    watch(all);
    await tick();
    watch(paused);
    await tick();
    expect(region(paused), isA<RegionError<ItemsState>>());
  });

  // Documenta o motivo do `family`: recarregar por `ref.watch` guarda o valor antigo.
  test('anti-padrão: ref.watch do filtro conserva os dados antigos no erro', () async {
    final filter = NotifierProvider<_Query, String>(_Query.new);
    final naive = FutureProvider<String>((ref) async {
      final query = ref.watch(filter);
      if (query == 'b') throw const NetworkFailure();
      return 'dados de $query';
    });
    container.listen(naive, (_, _) {});
    await tick();
    container.read(filter.notifier).set('b');
    await tick();
    final value = container.read(naive);
    expect(value.hasError, isTrue);
    expect(value.value, 'dados de a');
  });

  test('refresh que falha mantém a lista', () async {
    watch(all);
    await tick();
    repository.onList = (_, _) async => throw const NetworkFailure();
    await viewModel().refresh();
    expect(region(all), isA<RegionData<ItemsState>>());
    expect(container.read(itemsViewModelProvider(all)).hasError, isTrue);
    expect(titles(), ['Alfa']);
  });

  test('paginação acumula, e a falha mantém a lista e devolve o erro', () async {
    repository.onList = (_, number) async =>
        number == 0 ? page([a], more: true) : throw const NetworkFailure();
    watch(all);
    await tick();
    expect(await viewModel().loadMore(), isA<NetworkFailure>());
    expect(titles(), ['Alfa']);
    repository.onList = (_, number) async => page([b], number: number);
    expect(await viewModel().loadMore(), isNull);
    expect(titles(), ['Alfa', 'Beta']);
    final calls = repository.listCalls;
    await viewModel().loadMore();
    expect(repository.listCalls, calls, reason: 'não há mais páginas');
  });

  test('refresh no meio do loadMore descarta a página antiga', () async {
    final slow = Completer<ItemPage>();
    repository.onList = (_, number) => number == 0 ? Future.value(page([a], more: true)) : slow.future;
    watch(all);
    await tick();
    final loading = viewModel().loadMore();
    await viewModel().refresh();
    slow.complete(page([b], number: 1));
    await loading;
    expect(titles(), ['Alfa']);
  });

  test('item em escrita fica travado e o estado muda só no fim', () async {
    watch(all);
    await tick();
    final gate = Completer<Item>();
    repository.onSetStatus = (_, _) => gate.future;
    final first = viewModel().setStatus('1', ItemStatus.paused);
    await viewModel().setStatus('1', ItemStatus.paused);
    expect(repository.statusCalls, 1);
    expect(container.read(itemsViewModelProvider(all)).requireValue.busyIds, {'1'});
    gate.complete(const Item(id: '1', title: 'Alfa', status: ItemStatus.paused));
    expect(await first, isNull);
    final state = container.read(itemsViewModelProvider(all)).requireValue;
    expect(state.busyIds, isEmpty);
    expect(state.items.single.status, ItemStatus.paused);
  });

  test('escrita que falha destrava o item e devolve o erro', () async {
    watch(all);
    await tick();
    repository.onSetStatus = (_, _) async => throw const ForbiddenFailure();
    expect(await viewModel().setStatus('1', ItemStatus.paused), isA<ForbiddenFailure>());
    final state = container.read(itemsViewModelProvider(all)).requireValue;
    expect(state.busyIds, isEmpty);
    expect(state.items.single.status, ItemStatus.active);
  });

  test('formulário: sem duplo envio, erro no estado e lista recarregada no sucesso', () async {
    container.listen(itemFormViewModelProvider, (_, _) {});
    watch(all);
    await tick();
    final form = container.read(itemFormViewModelProvider.notifier);
    final gate = Completer<Item>();
    repository.onCreate = (_) => gate.future;
    final first = form.submit(' Novo ');
    expect(await form.submit('Novo'), isFalse);
    expect(repository.createCalls, 1);
    gate.completeError(const ValidationFailure({'title': 'Já existe'}));
    expect(await first, isFalse);
    expect(container.read(itemFormViewModelProvider).failure, isA<ValidationFailure>());

    repository.onCreate = (_) async => b;
    final before = repository.listCalls;
    expect(await form.submit('Outro'), isTrue);
    await tick();
    expect(repository.listCalls, before + 1);
  });
}

class _Query extends Notifier<String> {
  @override
  String build() => 'a';
  void set(String value) => state = value;
}
