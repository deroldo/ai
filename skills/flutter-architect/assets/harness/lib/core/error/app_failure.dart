/// Toda falha que sai da camada de dados. Sem texto de tela e sem tipo de HTTP.
sealed class AppFailure implements Exception {
  const AppFailure();
}

final class NetworkFailure extends AppFailure {
  const NetworkFailure();
}

final class UnauthorizedFailure extends AppFailure {
  const UnauthorizedFailure();
}

final class ForbiddenFailure extends AppFailure {
  const ForbiddenFailure();
}

final class NotFoundFailure extends AppFailure {
  const NotFoundFailure();
}

/// Erro por campo (422). As chaves são os nomes dos campos no contrato.
final class ValidationFailure extends AppFailure {
  const ValidationFailure(this.fields);
  final Map<String, String> fields;
}

final class ServerFailure extends AppFailure {
  const ServerFailure(this.statusCode);
  final int? statusCode;
}

/// Resposta fora do contrato. Nunca vira lista vazia nem valor zero.
final class ContractFailure extends AppFailure {
  const ContractFailure(this.detail);
  final String detail;
}
