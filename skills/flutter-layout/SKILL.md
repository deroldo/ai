---
name: flutter-layout
description: Use when criar, refatorar ou revisar telas, layout ou componentes de um app Flutter escrito em Dart (mobile, web, desktop, tablet) — "montar tela", "design system Flutter", tema, ThemeData, paleta, cor da marca por tenant/white-label, fontes, listas, formulários, login, painel admin responsivo (menu lateral, tabela), bottom navigation, estados de loading/vazio/erro, RenderFlex overflow, "deixar mais bonito/moderno". Não use para app Flutter renderizado por SDUI com DSL Rust (isso é derust-sdui-layout); para camadas, estado e rede use flutter-architect.
---

# Flutter layout

## Visão geral

A tela só compõe o kit (`assets/harness/lib/kit/`); o kit só usa tokens; o tema (`buildAppTheme`) estiliza os controles nativos. Componentes recebem **valores e callbacks**: o kit não conhece lib de estado, router nem HTTP.

**REQUIRED SUB-SKILL:** `ui-screen-craft` define o quê e o porquê (regras, tokens, componentes, receitas, textos, checklist). Esta skill é o como em Flutter. Carregue as duas. Se a tarefa também cria estado, repositório ou rede, carregue `flutter-architect`.

## Procedimento

1. **Inspecionar.** `CLAUDE.md`, `pubspec.yaml`, tema e widgets existentes. Convenções do projeto (raio, nomes, pastas) têm prioridade sobre esta skill.
2. **Kit.**
   - Sem design system: copie `assets/harness/lib/kit/` para `lib/ui/kit/`, rode `flutter pub add material_ui` e importe só `kit.dart`.
   - Com design system: use o dele. Crie nele só o componente que falta, usando o do kit como referência. Não crie um segundo tema.
   - Projeto que ainda importa `package:flutter/material.dart`: não misture os dois (os tipos são diferentes). Ao copiar o kit, troque o import para o do projeto e avise sobre a depreciação. Migrar o app é outra tarefa; ver `references/flutter-pitfalls.md`.
3. **Identidade.** Com marca: `buildAppTheme(AppPalette.fromBrand(cor, brightness: ..), titleFont: .., bodyFont: ..)`, com as fontes empacotadas no app; por tenant, a mesma chamada em runtime. Sem marca: `AppPalette.light` ou `.dark`, e diga que é o fallback.
4. **Brief da tela** (5 linhas, antes do código; ver `ui-screen-craft`).
5. **Shell e receita.** `AppScreen` (estreita), `WideScreen` (larga, responsiva) ou `AuthScreen` (acesso). Receita em `references/screen-patterns.md`, código em `assets/harness/lib/examples/`.
6. **Compor só com o kit.** Faltou componente? Crie no kit, nunca dentro da tela.
7. **Verificar.** `dart format .`, `flutter analyze` sem avisos novos, `flutter test` com o teste de matriz de `references/screen-patterns.md`, e o checklist da `ui-screen-craft`. Teste de widget não prova que a tela está bonita: se você não rodou o app nem viu uma imagem, diga que a checagem visual não foi feita.

**Revisão de tela existente:** passe o checklist e liste os problemas (arquivo e linha, regra, correção) antes de alterar.

## Kit

| Precisa de | Use |
|---|---|
| Tela estreita | `AppScreen(title, children, actions, bottomBar, onRefresh, onEndReached, blockExit)`; lista longa: `body:` com `ListView.builder` |
| Tela larga | `WideScreen(brand, groups: [NavGroup(.., [NavEntry(id, icon, label)])], currentId, onSelect, header: PageHeader(..), children)` |
| Acesso | `AuthScreen(title, badge, subtitle, logo, footer, blockExit, children)` |
| Navegação inferior | `FloatingNav(destinations: [AppDestination(..)], currentIndex, onSelect)` em `bottomBar` |
| Painel lateral | `showSidePanel(context, builder: (_) => SidePanel(title, child, primary, secondary, busy))` |
| Seção e texto | `AppSection(header: SectionHeader(..))`, `GroupLabel`, `Eyebrow`, `textTheme.money` |
| Botão | `AppButton(label, onPressed, variant, size, icon, loading, loadingLabel, expanded)`; `AppIconAction`, `QuickAction` |
| Superfície e lista | `AppCard(onTap, selected)`, `AppListItem`, `GroupedList`, `AppGrid` |
| Pessoa e metadado | `AppAvatar`, `IdentityCell`, `IconAvatar`, `MetaRow`, `FieldPair` |
| Resumo e aviso | `SummaryBlock(rows, total)`, `AppBanner(message, tone)` |
| Status | `StatusStyle` num mapa único valor → texto + tom + ícone; `StatusChip`, `StatusHelp` |
| Indicador e herói | `StatCard(label, value, icon, delta)` em `AppGrid`; `HeroCard` |
| Entrada | `AppForm`, `AppTextField(.. errorText, optional)`, `PasswordField`, `FilterChips`, `ViewTabs`, `StepProgress`, `FormActions` |
| Tabela | `AppDataTable(columns, rows, placeholder)`, `FilterBar`, `Pagination` |
| Região assíncrona | `AsyncRegion(state: RegionState<T>, skeleton, onRetry, builder, isEmpty, empty, compact)` |
| Estados | `StateView`, `CompactState`, `Skeletons.{tiles,cards,form,detail}`, `SkeletonBox` |
| Feedback | `showFeedback`, `confirmDestructive`, `showAppSheet`, `BottomActionBar` |
| Cor | `AppTone.x.color(context)` / `.tint(context)` ou `colorScheme` |
| Medidas | `AppSpace`, `AppRadius`, `AppSize`, `AppBreakpoint`, `AppMotion`, `AppShadow` |

## Regras específicas de Flutter

- Cor, medida, raio, duração e estilo de texto vêm de token ou do tema. Zero `Color(0x..)`, `Colors.x` (exceto `transparent`), `TextStyle(fontSize:)` ou número solto de espaçamento na tela.
- O tema estiliza o controle; a tela não passa `styleFrom`.
- Espaço entre filhos com `spacing:` de `Column`/`Row`/`Wrap`.
- Layout responde à largura disponível (`LayoutBuilder`), não ao tipo de aparelho. Breakpoints: 600 e 1024.
- Texto em `Row` vai em `Expanded`/`Flexible` com `maxLines` e `overflow`. Grupo que pode não caber usa `Wrap`.
- Nada de altura fixa em contêiner de texto nem de `GridView` com `childAspectRatio` para cartão de texto: use `AppGrid`.
- Uma região assíncrona por `AsyncRegion`. Não escreva `if (loading) .. else if (error)` na tela.
- Formulário: controllers no `State` com `dispose`; envio no corpo (`FormActions`), não na barra fixa; `blockExit: true` durante o envio; erro do servidor em `errorText` por campo.
- Depois de `await`, confira `context.mounted` antes de usar o `context`.
- Widget que cresce vira classe (`class _Header extends StatelessWidget`), não método `_buildHeader`.
- Uma superfície invertida por vista: `HeroCard`, `FloatingNav` ou o menu do `WideScreen` (em `AppScreen`, a `FloatingNav` é parte do shell e convive com um herói).

## Erros comuns

| Erro | Correção |
|---|---|
| `Scaffold` montado à mão na tela | `AppScreen`, `WideScreen` ou `AuthScreen` |
| `Container` com `BoxDecoration` imitando cartão | `AppCard` |
| `CircularProgressIndicator` no meio da tela | `AsyncRegion` com skeleton no formato |
| `catch` que devolve lista vazia | `RegionError` com mensagem traduzida |
| `Text(e.toString())` | Mensagem pronta vinda da camada de dados |
| Largura decidida por `Platform.isIOS` ou `kIsWeb` | `LayoutBuilder` e `AppBreakpoint` |
| `MediaQuery.of(context).size` para um componente interno | `LayoutBuilder` |
| Fixar `textScaler` para a tela caber | Corrigir o layout (`Wrap`, `Flexible`) |
| `AppButton` expandido dentro de `Row` sem flex | `expanded: false` ou `Expanded` em volta |
| `pumpAndSettle` com skeleton ou spinner | `pump(duração)`: a animação nunca termina |

## Referências

- `references/translation.md`: conceito da `ui-screen-craft` → Flutter e kit; como converter o estado do projeto em `RegionState`.
- `references/screen-patterns.md`: as 10 receitas e o teste de matriz.
- `references/design-system.md`: tokens, paleta derivada, tema, fontes.
- `references/flutter-pitfalls.md`: armadilhas, incluindo a migração para `material_ui`.
- `assets/harness/`: projeto que compila e testa kit e exemplos. Ao mudar o kit desta skill, rode nele `dart format .`, `flutter analyze` e `flutter test`. Validado com Flutter 3.50.0, Dart 3.14.0 e `material_ui` 1.11.1.
