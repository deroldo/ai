import '../error/app_failure.dart';

/// Único lugar onde uma falha vira texto para a pessoa.
String failureMessage(Object error) => switch (error) {
  NetworkFailure() => 'Sem conexão. Confira a internet e tente de novo.',
  UnauthorizedFailure() => 'Sua sessão expirou. Entre novamente.',
  ForbiddenFailure() => 'Você não tem acesso a esta área.',
  NotFoundFailure() => 'Este registro não existe mais.',
  ValidationFailure() => 'Revise os campos destacados.',
  _ => 'Não foi possível concluir. Tente de novo.',
};
