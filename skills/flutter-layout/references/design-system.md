# Design system

Vocabulário e valores: `ui-screen-craft/references/tokens.md`. No kit:

| Arquivo | Conteúdo | Quando editar |
|---|---|---|
| `tokens.dart` | `AppSpace`, `AppRadius`, `AppSize`, `AppBreakpoint`, `AppMotion`, `AppShadow` | mudar a escala do produto |
| `palette.dart` | `AppPalette.light`, `.dark`, `.fromBrand`, `contrastRatio`, `mix` | único lugar com hex |
| `theme.dart` | `buildAppTheme`, `AppSemanticColors`, `AppTone`, estilos `eyebrow`/`groupLabel`/`money` | mudar a aparência de um controle |

## Marca

```dart
MaterialApp(
  theme: buildAppTheme(AppPalette.fromBrand(brandColor), titleFont: 'Sora', bodyFont: 'Inter'),
  darkTheme: buildAppTheme(
    AppPalette.fromBrand(brandColor, brightness: Brightness.dark),
    titleFont: 'Sora', bodyFont: 'Inter',
  ),
);
```

- Só declare `darkTheme` se o produto tiver tema escuro.
- `fromBrand` ajusta a cor no próprio matiz até dar 4.5:1, inclusive sobre a tinta de 12%. Por isso `primary` pode ficar diferente do hex da marca: o logo continua com o hex original.
- Marca sem matiz (quase branca, cinza) gera uma ação acinzentada. Peça uma cor de ação.
- Marca com mais de uma cor: `fromBrand(acao)` e `scheme.copyWith(secondary: ..)`, conferindo com `contrastRatio`.
- White-label: guarde só o hex por tenant e chame `fromBrand` em runtime.
- Ao mudar a paleta, rode `test/palette_test.dart` com as cores do produto.

## Fontes

Declare as famílias em `pubspec.yaml` (`flutter: fonts:`) com os pesos 400, 600, 700 e 800. A família de título vale para `display*`, `headline*` e `titleLarge`. Sem fontes da marca, não passe nada. `google_fonts` só se o projeto já usa, e nesse caso ele monta o `TextTheme` dentro do tema, nunca na tela.
