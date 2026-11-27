# Do conceito para o Flutter

## Papéis de cor

| `ui-screen-craft` | Flutter |
|---|---|
| `primary`, `*_container`, `surface*`, `outline*`, `inverse_*`, `scrim` | `Theme.of(context).colorScheme` (mesmo nome em camelCase) |
| `background` | `AppPalette.background` → `scaffoldBackgroundColor` |
| `success`, `warning`, `info`, `on_tone` | `ThemeExtension` `AppSemanticColors`; na tela, `AppTone` |
| `tint(cor, a)` | `AppTone.x.tint(context, a)` ou `color.withValues(alpha: a)` |

## Componentes

| Conceito | Kit | Base nativa |
|---|---|---|
| `screen`, `wide_screen`, `auth_screen` | `AppScreen`, `WideScreen`, `AuthScreen` | `Scaffold`, `Drawer`, `PopScope` |
| `app_button`, `icon_action`, `quick_action` | `AppButton`, `AppIconAction`, `QuickAction` | `FilledButton`, `OutlinedButton`, `TextButton`, `IconButton` |
| `app_card`, `list_item`, `grouped_list` | `AppCard`, `AppListItem`, `GroupedList` | `Material`, `ListTile`, `Card` |
| `section`, `section_header`, `group_label`, `eyebrow` | `AppSection`, `SectionHeader`, `GroupLabel`, `Eyebrow` | |
| `icon_avatar`, `avatar`, `identity_cell`, `meta_row` | `IconAvatar`, `AppAvatar`, `IdentityCell`, `MetaRow` | |
| `summary_block`, `banner`, `field_pair`, `field_grid` | `SummaryBlock`, `AppBanner`, `FieldPair`, `AppGrid` de `FieldPair` | |
| `status_chip`, `status_help` | `StatusChip`, `StatusHelp` | |
| `stat_card`, `metric_card`, `hero_card` | `StatCard` (com `delta` = métrica), `HeroCard` | |
| `labeled_field` | `AppTextField`, `PasswordField` | `TextFormField` |
| `filter_chips`, `segmented`, `view_tabs` | `FilterChips`, `SegmentedButton` (nativo), `ViewTabs` | |
| `step_progress` | `StepProgress` | `LinearProgressIndicator` |
| `state_view`, `skeleton_*` | `StateView`, `CompactState`, `Skeletons` | `skeleton_section` = `SkeletonBox` em coluna |
| `feedback`, `confirm_destructive`, `app_dialog`, `app_sheet` | `showFeedback`, `confirmDestructive`, `AlertDialog` (já tematizado), `showAppSheet` | |
| `bottom_action_bar` | `BottomActionBar` | |
| `page_header`, `data_table`, `pagination`, `side_panel` | `PageHeader`, `AppDataTable` + `FilterBar`, `Pagination`, `showSidePanel` + `SidePanel` | |
| pull-to-refresh, rolagem infinita | `AppScreen(onRefresh, onEndReached)` | `RefreshIndicator` |

## Estado do projeto → `RegionState`

Faça a conversão fora do widget visual, numa extensão ou no topo da tela. A mensagem de erro chega traduzida pela camada de dados.

```dart
// Riverpod (AsyncValue). `hasValue` vem primeiro: durante um refresh a lista
// continua visível em vez de voltar ao skeleton.
extension AsyncRegionState<T> on AsyncValue<T> {
  RegionState<T> toRegion(String Function(Object error) message) {
    if (hasValue) return RegionData(requireValue);
    if (hasError) return RegionError(message(error!));
    return const RegionLoading();
  }
}

// Bloc: um estado selado por tela
RegionState<List<Item>> region(ItemsState s) => switch (s) {
      ItemsLoading() => const RegionLoading(),
      ItemsFailure(:final message) => RegionError(message),
      ItemsLoaded(:final items) => RegionData(items),
    };
```

**Cuidado no Riverpod:** a extensão acima só é segura se filtro e id forem chave de `family`. Um provider que recarrega por `ref.watch` do filtro mantém o valor antigo quando a nova carga falha, e a tela mostraria dados do filtro anterior. Detalhes em `flutter-architect`.

Com `setState`/`ChangeNotifier`, guarde um `RegionState<T>` no próprio estado.

Falha de refresh com dados já visíveis: mantenha o conteúdo e avise com `showFeedback(.., tone: AppTone.error)`.

## O que o kit não tem

Paginação virtualizada de tabela (pagine no servidor), campo de moeda e máscaras (use `inputFormatters` com formatter do projeto), carrossel (`CarouselView` nativo), catálogo visual dos componentes. Textos padrão do kit estão em pt-BR; app multilíngue precisa levá-los para o l10n.
