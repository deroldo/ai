---
name: flutter-architect
description: Use when criar, estruturar, implementar ou revisar código de um app Flutter além do visual — arquitetura, camadas, estrutura de pastas, gerenciamento de estado (Riverpod, Notifier, AsyncNotifier, StateNotifier, Bloc, ChangeNotifier), view model, repository, service, chamadas HTTP (dio), tratamento de erro, injeção de dependência, rotas (go_router), tela reativa, paginação, busca com debounce, formulário com envio, testes e fakes, "nova feature", "organizar o projeto", "padronizar o código", "refatorar a lógica da tela". Para o visual da tela use flutter-layout; não use para app renderizado por SDUI.
---

# Flutter architect

## Visão geral

MVVM em camadas, como no [guia oficial](https://docs.flutter.dev/app-architecture/guide), com **um só jeito** de fazer cada coisa e regras que um comando confere.

```
view → page → view model → repository → service → ApiClient
(pura) (container)  (estado)    (domínio)    (JSON)     (dio, AppFailure)
```

O app de referência em `assets/harness/` compila e é testado. Copie dele em vez de escrever de memória.

## Primeiro: o projeto já tem arquitetura?

Leia `CLAUDE.md`, `pubspec.yaml` e a árvore de `lib/`.

- **App existente:** siga o padrão dele (Bloc, `ChangeNotifier`, `StateNotifier`, services + `setState`). Não troque lib de estado, pastas nem cliente HTTP dentro de uma tarefa de feature. Aplique o que não depende da lib: telas sem HTTP, erro tipado, estado imutável, sem duplo envio, testes com fake. Proponha migração à parte, se valer.
- **App novo:** siga esta skill inteira. Outra escolha só se a pessoa pedir.

## Stack (app novo)

| Papel | Escolha |
|---|---|
| Estado e injeção | `flutter_riverpod` 3, providers escritos à mão |
| Rotas | `go_router` |
| HTTP | `dio`, um `ApiClient` |
| Modelos | classes imutáveis à mão, leitura estrita com patterns |
| UI | `material_ui` + kit da `flutter-layout` |
| Testes | `flutter_test` + fakes |

Sem `build_runner` (nada de `riverpod_generator`, `freezed`, `json_serializable`): não há arquivo gerado para a IA manter em sincronia. O guia oficial recomenda `freezed` para modelos; se o projeto já usa geração de código, mantenha. Domain layer (use case) só quando uma regra se repete entre view models ou combina repositórios.

## Estrutura

```
lib/
  main.dart                     ProviderScope(retry: noRetry)
  app/        app.dart  router.dart  routes.dart
  core/       config/  error/  network/  ui/ (ponte de estado, mensagem de falha)
  ui/kit/     kit da flutter-layout
  features/<feature>/
    data/     <feature>_service.dart  <feature>_repository.dart
    domain/   modelos (Dart puro)
    ui/       <tela>_page.dart  <tela>_view.dart  <tela>_view_model.dart  widgets/
test/         architecture_test.dart  features/<feature>/ (espelha lib/)
```

Organização por feature (o guia oficial separa `data/` por tipo; aqui a feature inteira fica junta, para carregar pouco contexto por tarefa).

| Arquivo | Classe | Provider |
|---|---|---|
| `items_view_model.dart` | `ItemsViewModel`, `ItemsState` | `itemsViewModelProvider` |
| `items_repository.dart` | `ItemsRepository` (interface), `ApiItemsRepository` | `itemsRepositoryProvider` |
| `items_service.dart` | `ItemsService` | `itemsServiceProvider` |
| `items_page.dart` / `items_view.dart` | `ItemsPage` / `ItemsView` | |

O provider fica no mesmo arquivo da classe que ele cria.

## Regras

1. **View** recebe valores e callbacks; não importa Riverpod nem `go_router`. Estado efêmero de widget (controller, foco, aba local) fica no `State` dela.
2. **Page** observa o view model, converte para `RegionState` e cuida de navegação, diálogo e aviso. Sem regra de negócio.
3. **View model** guarda estado imutável e comandos. Não conhece widget, `BuildContext`, rota nem texto de feedback. Comando de escrita **devolve** o resultado (`bool` ou `AppFailure?`); a page reage.
4. **Repository** é a fonte da verdade: interface + implementação, devolve domínio. Não conhece outro repositório.
5. **Service** é sem estado, um por fonte de dados, e devolve JSON cru. Transporte (`dio`) só em `core/network`.
6. **Erro** sai da camada de dados como `AppFailure` selado. Vira texto só em `failureMessage`. Resposta fora do contrato é `ContractFailure`, nunca `''`, `0` ou `[]`.
7. **Retry automático desligado** (`retry: noRetry`), no app e nos testes.
8. **Filtro, busca e id são chave de `family`**, nunca `ref.watch` dentro do `build` do provider que carrega os dados: no erro, os dados do filtro anterior continuariam na tela.
9. **Escrita sem duplo disparo:** `submitting` no estado, ou `busyIds` por item.
10. **Depois de todo `await` no view model:** capture `final alive = ref;` antes e confira `alive.mounted`. Atualize a partir do `state` atual, não da cópia anterior ao `await`.
11. **Não use** `StateNotifier`, `StateProvider`, `ChangeNotifierProvider`, `legacy.dart` nem mutations (experimentais).
12. Dependência entra por provider; nada de singleton ou `Dio()` no meio do código.

## Fluxo para uma feature nova

1. Contrato da API (rotas, campos, erros). Faltou informação que muda comportamento visível: pergunte.
2. `domain/` → `data/` com teste do repositório (contrato e erros).
3. View model com teste usando fake do repositório.
4. View com a skill `flutter-layout` (**carregue-a**) → page → rota.
5. Verifique: `dart format .`, `flutter analyze`, `flutter test` (inclui `architecture_test.dart`). Só diga que passou depois de ler a saída.

Em app novo, copie `test/architecture_test.dart` logo no começo. Se uma regra falhar, mude o código, não a regra. Em app existente, só adapte e adicione o teste se a pessoa pedir.

## Erros comuns

| Erro | Correção |
|---|---|
| Page ou widget chamando `ref.read(xRepositoryProvider)` | Comando no view model |
| `isLoading`, `error` e `data` soltos para a primeira carga | `AsyncNotifier` + `AsyncValue` |
| `AsyncValue.when` espalhado pelas telas | `toRegion()` + `AsyncRegion` |
| `catch (_) { return []; }` | Deixe a `AppFailure` subir |
| `catch (e)` genérico no view model | `on AppFailure`: defeito de código não vira "sem conexão" |
| `showSnackBar` ou `context.go` no view model | Devolva o resultado; a page reage |
| `fromJson` que preenche campo obrigatório ausente | Pattern estrito + `ContractFailure` |
| `ref.watch` em callback | `ref.read` em callback, `ref.watch` no `build` |
| Repetir a chamada na mão após criar | `ref.invalidate(xViewModelProvider)` |
| Use case que só repassa ao repositório | Apague; o view model chama o repositório |

## Referências

- `references/layers.md`: cada camada com o código de referência, rede, erros, rotas.
- `references/state.md`: receitas de estado reativo com Riverpod 3 e armadilhas.
- `references/testing.md`: o que testar em cada camada.
- `assets/harness/`: app de referência (feature `items`: lista com busca, filtro, paginação e escrita; formulário). Ao mudar a skill, rode nele `dart format .`, `flutter analyze` e `flutter test`. Validado com Flutter 3.50.0, `flutter_riverpod` 3.5.0, `go_router` 18.1.4, `dio` 5.11.1 e `material_ui` 1.11.1. Confira as versões atuais no pub.dev antes de iniciar um app.
- No harness, o kit vem de `package:kit_harness/kit/`; no app, de `lib/ui/kit/`.
