import 'dart:async';

import 'package:arch_harness/features/items/data/items_repository.dart';
import 'package:arch_harness/features/items/domain/item.dart';

const a = Item(id: '1', title: 'Alfa', status: ItemStatus.active);
const b = Item(id: '2', title: 'Beta', status: ItemStatus.paused);

/// Fake: cada operação é uma função que o teste troca.
class FakeItemsRepository implements ItemsRepository {
  Future<ItemPage> Function(ItemsFilter filter, int page) onList = (_, _) async =>
      const ItemPage(items: [a], page: 0, hasMore: false);
  Future<Item> Function(String title) onCreate = (title) async => b;
  Future<Item> Function(String id, ItemStatus status) onSetStatus = (id, status) async =>
      Item(id: id, title: 'Alfa', status: status);

  int listCalls = 0, createCalls = 0, statusCalls = 0;

  @override
  Future<ItemPage> list(ItemsFilter filter, {int page = 0}) {
    listCalls++;
    return onList(filter, page);
  }

  @override
  Future<Item> create(String title) {
    createCalls++;
    return onCreate(title);
  }

  @override
  Future<Item> setStatus(String id, ItemStatus status) {
    statusCalls++;
    return onSetStatus(id, status);
  }
}
