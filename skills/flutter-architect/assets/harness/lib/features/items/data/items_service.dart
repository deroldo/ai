import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';

/// Um service por fonte de dados. Sem estado; devolve o JSON cru.
class ItemsService {
  const ItemsService(this._api);
  final ApiClient _api;

  Future<Object?> list({required int page, required String query, String? status}) =>
      _api.get('/v1/items', query: {'page': page, if (query.isNotEmpty) 'query': query, 'status': ?status});

  Future<Object?> create(Map<String, Object?> body) => _api.post('/v1/items', body: body);

  Future<Object?> setStatus(String id, String status) =>
      _api.patch('/v1/items/${Uri.encodeComponent(id)}/status', body: {'status': status});
}

final itemsServiceProvider = Provider((ref) => ItemsService(ref.watch(apiClientProvider)));
