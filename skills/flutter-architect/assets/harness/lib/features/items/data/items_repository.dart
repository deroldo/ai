import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/error/app_failure.dart';
import '../domain/item.dart';
import 'items_service.dart';

/// Contrato que o view model conhece. Nos testes entra um fake.
abstract interface class ItemsRepository {
  Future<ItemPage> list(ItemsFilter filter, {int page = 0});
  Future<Item> create(String title);
  Future<Item> setStatus(String id, ItemStatus status);
}

/// Fonte da verdade dos itens: converte o contrato da API em domínio. A
/// leitura é estrita: campo obrigatório ausente é [ContractFailure].
class ApiItemsRepository implements ItemsRepository {
  const ApiItemsRepository(this._service);
  final ItemsService _service;

  static const _statusToApi = {ItemStatus.active: 'ACTIVE', ItemStatus.paused: 'PAUSED'};

  @override
  Future<ItemPage> list(ItemsFilter filter, {int page = 0}) async {
    final json = await _service.list(page: page, query: filter.query, status: _statusToApi[filter.status]);
    return switch (json) {
      {'content': final List<Object?> content, 'page': final int current, 'last': final bool last} =>
        ItemPage(items: content.map(_item).toList(growable: false), page: current, hasMore: !last),
      _ => throw const ContractFailure('items page'),
    };
  }

  @override
  Future<Item> create(String title) async => _item(await _service.create({'title': title}));

  @override
  Future<Item> setStatus(String id, ItemStatus status) async {
    final value = _statusToApi[status];
    if (value == null) throw ArgumentError.value(status, 'status');
    return _item(await _service.setStatus(id, value));
  }

  Item _item(Object? json) => switch (json) {
    {'id': final String id, 'title': final String title, 'status': final String status} => Item(
      id: id,
      title: title,
      status: _statusToApi.entries.where((e) => e.value == status).firstOrNull?.key ?? ItemStatus.unknown,
    ),
    _ => throw const ContractFailure('item'),
  };
}

final itemsRepositoryProvider = Provider<ItemsRepository>(
  (ref) => ApiItemsRepository(ref.watch(itemsServiceProvider)),
);
