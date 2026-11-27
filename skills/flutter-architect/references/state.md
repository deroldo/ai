# Estado reativo com Riverpod 3

## Qual provider

| Situação | Use |
|---|---|
| Dependência (client, service, repository) | `Provider` |
| Dados assíncronos com comandos | `AsyncNotifierProvider.autoDispose` (`.family` com filtro ou id) |
| Estado síncrono de tela (filtro, formulário, etapa) | `NotifierProvider.autoDispose` |
| Valor derivado | `Provider` que observa outros |
| Estado do app (sessão, tema) | `NotifierProvider` sem `autoDispose` |
| Controller, foco, animação | `State` do widget, sem provider |

`family`: o argumento entra pelo construtor do notifier. A chave precisa de igualdade por valor (primitivo, record, classe com `==`). Lista ou mapa como chave cria instância nova a cada build.

## Leitura na tela

`core/ui/async_region_state.dart` converte `AsyncValue` em `RegionState`:

| Situação | Tela |
|---|---|
| Sem valor, carregando (inclusive "tentar de novo") | skeleton |
| Sem valor, erro | erro com retry |
| Com valor, em refresh | conteúdo |
| Com valor, refresh falhou | conteúdo + aviso (`ref.listen` na page) |

Reduza rebuild com `ref.watch(provider.select((s) => s.campo))` quando medir necessidade.

## Receitas (código em `features/items/ui/`)

- **Busca e filtro:** `items_filter_view_model.dart` guarda o filtro com debounce; `itemsViewModelProvider(filter)` carrega. Digitar não mostra dado de outra busca; o custo é um skeleton a cada filtro novo.
- **Paginação:** acumule no `ItemsState`; `loadMore` ignora chamada repetida e devolve a falha sem apagar a lista. Mantenha um botão "Carregar mais": conteúdo curto não rola, e o fim da rolagem nunca dispara.
- **Escrita por item:** `busyIds`; o controle do item fica desabilitado.
- **Formulário:** `Notifier` com `submitting` e `failure`; `submit` devolve `bool`. Texto digitado fica nos controllers da view. `ValidationFailure.fields` alimenta `errorText`.
- **Depois de gravar:** `ref.invalidate(itemsViewModelProvider)` recarrega todas as instâncias em uso sem apagar a lista.
- **Ordenação** vem do servidor. Se for no cliente, use chave estável com id de desempate.

## Armadilhas (cobertas por teste no harness)

- **Retry padrão:** provider que falha é repetido sozinho; a tela fica em loading. Desligue em `ProviderScope` e em `ProviderContainer.test`.
- **`ref.watch` do filtro no provider de dados:** com erro, `AsyncValue` mantém o valor antigo.
- **`ref` depois de `await`:** o provider pode ter sido descartado ou recarregado. O `ref` capturado antes diz isso em `mounted`.
- **`autoDispose` em teste:** sem `container.listen`, o provider é descartado entre leituras.
- **`await ref.read(p.future)` com erro** lança: trate no `refresh`.

Mutations (`Mutation<T>`) resolveriam estados de envio, mas são experimentais e podem mudar sem versão major. Reavalie quando estabilizarem.
