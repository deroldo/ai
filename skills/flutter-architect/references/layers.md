# Camadas

Caminhos relativos a `assets/harness/lib/`.

| Peça | Código de referência | Pontos de atenção |
|---|---|---|
| Entrada | `main.dart`, `app/app.dart` | `ProviderScope(retry: noRetry)` |
| Rotas | `app/router.dart`, `app/routes.dart` | `routes.dart` não importa nada; só o router importa páginas |
| Rede | `core/network/api_client.dart` | único lugar com `dio`; converte tudo em `AppFailure` |
| Erro | `core/error/app_failure.dart`, `core/ui/failure_message.dart` | falha é dado; texto é da UI |
| Domínio | `features/items/domain/item.dart` | Dart puro; enum com `unknown` para valor novo do backend |
| Service | `features/items/data/items_service.dart` | monta caminho e query; codifica ids |
| Repository | `features/items/data/items_repository.dart` | patterns estritos; enum ↔ contrato num mapa só |
| View model | `features/items/ui/*_view_model.dart` | estado imutável + comandos |
| Page / View | `features/items/ui/*_page.dart`, `*_view.dart` | container / pura |

## Rede

- Sessão: um interceptor no `dioProvider` anexa o token e renova no 401. A renovação usa um segundo `Dio` sem o interceptor (evita recursão) e várias chamadas simultâneas esperam a mesma renovação. Token em `flutter_secure_storage`.
- Log só em `kDebugMode`, sem cabeçalho de autorização nem corpo com dado pessoal.
- Ajuste `_fieldErrors` e o mapa de status ao contrato real. Código de negócio (`errorCode`) vira subtipo ou campo de `AppFailure`, e o texto continua em `failureMessage`.
- Segredo não vai em `--dart-define`: tudo que está no app pode ser extraído.

## Modelos

Campo obrigatório: no pattern (ausente ou tipo errado → `ContractFailure`). Campo opcional: leia à parte, como nulo; a UI esconde o bloco. Nulo nunca vira zero. Separe DTO de domínio só quando os formatos divergirem de verdade.

## Rotas

- Id na URL; objeto ou dado sensível nunca (vazam em log e deep link). A tela de destino carrega pelo id (`family`).
- Abas: `StatefulShellRoute.indexedStack`, com a `FloatingNav` da `flutter-layout` recebendo `currentIndex` e chamando `goBranch(i, initialLocation: i == currentIndex)`.
- Login: `redirect` no `GoRouter`, com `refreshListenable` alimentado por `ref.listen` do provider de sessão. Não recrie o router a cada mudança de sessão.
- O redirect é navegação, não segurança: quem autoriza é o backend.

## Use case

Crie em `domain/` quando a mesma regra serve a mais de um view model ou combina repositórios. Nesse caso o use case recebe as interfaces. Como `domain/` é Dart puro, o provider dele fica no `data/` ou no arquivo do view model que o usa, e a interface do repositório precisa morar em `domain/`.
