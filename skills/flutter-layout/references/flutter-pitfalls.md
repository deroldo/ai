# Armadilhas

## Material fora do SDK (Flutter 3.50+)

`package:flutter/material.dart` e `cupertino.dart` estão depreciados; o código passa a vir de `material_ui` e `cupertino_ui`. Guia oficial: https://docs.flutter.dev/release/breaking-changes/material-ui-and-cupertino-ui

- Os tipos dos dois pacotes são **diferentes**: não importe os dois no mesmo app.
- Migração: `flutter pub add material_ui` e `dart fix --apply --code=migrate_design_widgets`. É uma tarefa própria, com a aprovação de quem cuida do app.
- Dependência de terceiros que ainda usa o import antigo pode precisar da ponte de compatibilidade do `material_ui` (ver o guia).
- `flutter/widgets.dart`, `services.dart` e `rendering.dart` continuam no SDK.

## Código

- `setState(() => _future = load())` devolve um `Future` e falha. Use bloco `{ }`.
- Depois de `await`: `if (!context.mounted) return;` (ou `mounted` no `State`).
- Controllers de texto, rolagem e animação criados no `State` têm `dispose`.
- `color.withValues(alpha:)`, não `withOpacity`. `PopScope`, não `WillPopScope`. `RadioGroup`, não `groupValue` em cada rádio.
- `catch (_) {}` vazio esconde defeito. Use `debugPrint`/`log`, nunca `print`.

## Layout

- `DropdownButton` em `Expanded` dentro de `Row`: `isExpanded: true` e itens com reticências.
- Botão com `minimumSize` de largura infinita (`AppButton` expandido) em `Row` precisa de `Expanded` ou de um limite de largura.
- `Expanded` dentro de rolagem vertical quebra: a altura é ilimitada.
- `ListView` dentro de `Column` precisa de `Expanded`; `shrinkWrap: true` só em lista curta.
- `GridView` com `childAspectRatio` estoura com texto grande.
- Puxar para atualizar com conteúdo curto exige `AlwaysScrollableScrollPhysics`.

## Navegação

- Abas vivas ao mesmo tempo: cada `FloatingActionButton` com `heroTag` próprio.
- Diálogo ou sheet aberto de uma aba: feche com o `context` do builder; senão fecha a tela raiz.
- Sheet de dentro de uma aba: `useRootNavigator: true`, ou fica sob a navegação.
- Toast fica atrás de modal: com diálogo ou painel aberto, mostre o erro em `AppBanner` dentro dele.

## Teste

- Skeleton e spinner animam para sempre: `pumpAndSettle` estoura o tempo.
- A fonte de teste é bem mais larga que a real: serve para achar estouro, não para julgar quebra de linha.
- `tester.view.physicalSize` precisa de `addTearDown(tester.view.reset)`.
