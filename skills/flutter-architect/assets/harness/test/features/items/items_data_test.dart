import 'dart:convert';
import 'dart:typed_data';

import 'package:arch_harness/core/error/app_failure.dart';
import 'package:arch_harness/core/network/api_client.dart';
import 'package:arch_harness/features/items/data/items_repository.dart';
import 'package:arch_harness/features/items/data/items_service.dart';
import 'package:arch_harness/features/items/domain/item.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

/// Adaptador fake do dio: nada sai para a rede.
class FakeHttpAdapter implements HttpClientAdapter {
  FakeHttpAdapter(this.status, this.body, {this.offline = false});
  final int status;
  final Object? body;
  final bool offline;
  RequestOptions? last;

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<Uint8List>? stream, Future<void>? cancel) async {
    last = options;
    if (offline) throw DioException.connectionError(requestOptions: options, reason: 'offline');
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

ApiItemsRepository repository(FakeHttpAdapter adapter) {
  final dio = Dio(BaseOptions(baseUrl: 'http://test'))..httpClientAdapter = adapter;
  return ApiItemsRepository(ItemsService(ApiClient(dio)));
}

const ItemsFilter filter = (query: 'al', status: ItemStatus.active);

void main() {
  test('converte o contrato em domínio e envia o filtro', () async {
    final adapter = FakeHttpAdapter(200, {
      'content': [
        {'id': '1', 'title': 'Alfa', 'status': 'ACTIVE'},
        {'id': '2', 'title': 'Beta', 'status': 'ARCHIVED'},
      ],
      'page': 0,
      'last': false,
    });
    final result = await repository(adapter).list(filter);
    expect(result.items.map((i) => i.status), [ItemStatus.active, ItemStatus.unknown]);
    expect(result.hasMore, isTrue);
    expect(adapter.last!.queryParameters, {'page': 0, 'query': 'al', 'status': 'ACTIVE'});
  });

  test('resposta fora do contrato nunca vira lista vazia', () {
    for (final body in [
      <String, Object?>{},
      {
        'content': [
          {'id': '1'},
        ],
        'page': 0,
        'last': true,
      },
    ]) {
      expect(repository(FakeHttpAdapter(200, body)).list(filter), throwsA(isA<ContractFailure>()));
    }
  });

  final cases = <int, TypeMatcher<AppFailure>>{
    401: isA<UnauthorizedFailure>(),
    403: isA<ForbiddenFailure>(),
    404: isA<NotFoundFailure>(),
    500: isA<ServerFailure>(),
    422: isA<ValidationFailure>().having((f) => f.fields, 'fields', {'title': 'Já existe'}),
  };
  for (final MapEntry(:key, :value) in cases.entries) {
    test('HTTP $key vira falha tipada', () {
      final adapter = FakeHttpAdapter(key, {
        'errors': {'title': 'Já existe'},
      });
      expect(repository(adapter).create('x'), throwsA(value));
    });
  }

  test('sem rede vira NetworkFailure', () {
    expect(repository(FakeHttpAdapter(0, null, offline: true)).list(filter), throwsA(isA<NetworkFailure>()));
  });
}
