# Receitas em Flutter

Blocos e porquês: `ui-screen-craft/references/screen-recipes.md`. Código completo, compilado e testado: `assets/harness/lib/examples/`.

| # | Receita | Arquivo (widget) | O que observar |
|---|---|---|---|
| 1 | Lista | `list_screen.dart` (`ListExample`) | `ViewTabs` com um vazio por aba; `AsyncRegion`; chip e valor em `Wrap` |
| 2 | Detalhe | `detail_screen.dart` (`DetailExample`) | barra fixa só com dados; `confirmDestructive` → `showFeedback` |
| 3 | Formulário | `form_screen.dart` (`FormExample`) | controllers no `State`; erro por campo que some ao editar; `blockExit` |
| 4 | Etapas | `flow_screens.dart` (`StepExample`) | `AppCard(selected:)`; `onPressed: null` até escolher |
| 5 | Resumo | `flow_screens.dart` (`SummaryExample`) | total na legenda da barra; `loading` no botão |
| 6 | Home de consumo | `home_screens.dart` (`ConsumerHomeExample`) | `HeroCard` some sem motivo; `FloatingNav`; seção com estado compacto |
| 7 | Home operacional | `home_screens.dart` (`OpsHomeExample`) | `StatCard` em `AppGrid`; skeleton na altura do bloco |
| 8 | Perfil | `settings_screen.dart` (`SettingsExample`) | `GroupedList`; destrutivos sem chevron |
| 9 | Admin em tela larga | `admin_screen.dart` (`AdminExample`) | `AppDataTable(placeholder:)`; vazio de busca ≠ inicial; `showSidePanel` |
| 10 | Gates | `gate_screens.dart` | atualização obrigatória, onboarding, `AuthScreen` |

As telas recebem estado e callbacks. Quem liga isso ao controller/view model é o container da tela (ver `flutter-architect`).

Ao usar painel com formulário e envio, o conteúdo do painel precisa ser um widget com estado próprio (ou observar o view model), para o `busy` e os erros atualizarem com o painel aberto.

## Teste de matriz (obrigatório para tela nova)

Renderiza cada estado da tela em celular e desktop, claro e escuro, com texto em 1× e 2×. Estouro vira exceção no teste.

```dart
final screens = <String, Widget Function()>{
  'lista carregando': () => list(const RegionLoading()),
  'lista erro': () => list(const RegionError('Sem conexão.')),
  'lista vazia': () => list(const RegionData([])),
  'lista conteúdo': () => list(const RegionData(sample)), // use nomes e valores longos
};

for (final MapEntry(key: name, value: build) in screens.entries) {
  testWidgets('$name não estoura', (tester) async {
    for (final size in const [Size(360, 800), Size(1280, 800)]) {
      for (final brightness in Brightness.values) {
        for (final scale in [1.0, 2.0]) {
          await tester.pumpWidget(const SizedBox());
          await pumpApp(tester, build(), size: size, brightness: brightness, textScale: scale);
          expect(tester.takeException(), isNull, reason: '$size $brightness $scale');
        }
      }
    }
  });
}
```

`pumpApp` e `settle` estão em `assets/harness/test/support.dart`; troque o tema pelo do projeto.

A matriz pega estouro, não pega layout feio (valor desalinhado, botão que não preenche, palavra quebrada no meio). Para isso, rode o app ou gere imagens com as fontes reais carregadas por `FontLoader` e olhe. Alinhamento que importa ganha teste de geometria (`tester.getTopRight`), como em `components_test.dart`.
