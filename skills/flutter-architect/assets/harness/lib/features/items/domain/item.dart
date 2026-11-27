/// Modelo de domínio: Dart puro e imutável.
enum ItemStatus { active, paused, unknown }

class Item {
  const Item({required this.id, required this.title, required this.status});

  final String id;
  final String title;
  final ItemStatus status;
}

class ItemPage {
  const ItemPage({required this.items, required this.page, required this.hasMore});

  final List<Item> items;
  final int page;
  final bool hasMore;
}

/// Chave de `family`: record tem igualdade por valor.
typedef ItemsFilter = ({String query, ItemStatus? status});
