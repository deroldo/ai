# Testes

Exemplos em `assets/harness/test/`.

| Alvo | Como | Prove |
|---|---|---|
| Arquitetura | `architecture_test.dart` | nenhum import proibido |
| ApiClient + repository | `HttpClientAdapter` fake no `dio` | contrato → domínio; query enviada; resposta fora do contrato falha; cada status vira a `AppFailure` certa; sem rede |
| View model | `ProviderContainer.test(retry: noRetry, overrides: [...])` + fake do repository | carga, erro, retry, refresh que falha, paginação, escrita travada, duplo envio |
| View | `flutter_test` sem Riverpod | matriz de tamanhos e estados (`flutter-layout`) |
| Page | `ProviderScope` com o repository fake | fluxo: erro → retry → conteúdo; envio → aviso → volta |

- Prefira **fake** (classe que implementa a interface) a mock.
- Controle a ordem das respostas com `Completer` para testar duplo envio e corrida.
- Nenhum teste acessa a rede.
- Skeleton anima para sempre: use `pump(duração)`, não `pumpAndSettle`.
- Bug corrigido ganha primeiro um teste que falha.
