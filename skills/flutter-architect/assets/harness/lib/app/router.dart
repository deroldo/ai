import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/items/ui/item_form_page.dart';
import '../features/items/ui/items_page.dart';
import 'routes.dart';

/// Único lugar que conhece as páginas de todas as features.
final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: Routes.items,
    routes: [
      GoRoute(path: Routes.items, builder: (_, _) => const ItemsPage()),
      GoRoute(path: Routes.newItem, builder: (_, _) => const ItemFormPage()),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
