import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/env.dart';
import '../error/app_failure.dart';

/// Cliente HTTP único. Só ele e os `*_service.dart` conhecem o transporte, e
/// todo erro de transporte sai daqui como [AppFailure].
class ApiClient {
  ApiClient(this._dio);
  final Dio _dio;

  Future<Object?> get(String path, {Map<String, Object?>? query}) =>
      _run(() => _dio.get<Object?>(path, queryParameters: query));

  Future<Object?> post(String path, {Object? body}) => _run(() => _dio.post<Object?>(path, data: body));

  Future<Object?> patch(String path, {Object? body}) => _run(() => _dio.patch<Object?>(path, data: body));

  Future<Object?> _run(Future<Response<Object?>> Function() call) async {
    try {
      return (await call()).data;
    } on DioException catch (e) {
      throw _toFailure(e);
    }
  }

  AppFailure _toFailure(DioException e) {
    final response = e.response;
    if (response == null) {
      return switch (e.type) {
        DioExceptionType.connectionError ||
        DioExceptionType.connectionTimeout ||
        DioExceptionType.sendTimeout ||
        DioExceptionType.receiveTimeout ||
        DioExceptionType.unknown => const NetworkFailure(),
        _ => const ServerFailure(null),
      };
    }
    return switch (response.statusCode) {
      401 => const UnauthorizedFailure(),
      403 => const ForbiddenFailure(),
      404 => const NotFoundFailure(),
      422 => ValidationFailure(_fieldErrors(response.data)),
      final status => ServerFailure(status),
    };
  }

  /// Contrato deste exemplo: `{"errors": {"campo": "mensagem"}}`. Ajuste ao do
  /// seu backend.
  Map<String, String> _fieldErrors(Object? data) => switch (data) {
    {'errors': final Map<String, Object?> errors} => {
      for (final MapEntry(:key, :value) in errors.entries) key: '$value',
    },
    _ => const {},
  };
}

Dio createDio() => Dio(
  BaseOptions(
    baseUrl: Env.apiBaseUrl,
    connectTimeout: const Duration(seconds: 15),
    receiveTimeout: const Duration(seconds: 20),
  ),
);

final dioProvider = Provider<Dio>((ref) {
  final dio = createDio();
  ref.onDispose(dio.close);
  return dio;
});

final apiClientProvider = Provider<ApiClient>((ref) => ApiClient(ref.watch(dioProvider)));
