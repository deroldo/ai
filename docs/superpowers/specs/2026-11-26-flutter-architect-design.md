# Design: skill `flutter-architect`

Data: 2026-11-26 · Status: implementado (criação pedida pelo usuário; decisões abaixo não foram revisadas uma a uma)

## Intenção

Padronizar como a IA escreve apps Flutter: camadas, estado reativo, lógica, repositórios e HTTP. Complementa a `flutter-layout`.

## Abordagens consideradas (estado)

| Opção | Ganho | Custo |
|---|---|---|
| **Riverpod 3 (adotada)** | estado assíncrono, injeção e testes na mesma ferramenta | muda o padrão `StateNotifier` anterior |
| Bloc | fluxo mais rígido | mais código repetitivo |
| `ChangeNotifier` | igual ao exemplo oficial, sem dependência | mais coisas para padronizar à mão |

## Decisões

- App existente mantém a arquitetura que tem; a stack só é imposta em app novo.
- MVVM em camadas do guia oficial: view, page, view model, repository, service, ApiClient.
- Organização por feature. Difere do guia oficial, que separa `data/` por tipo.
- Sem geração de código. O guia oficial recomenda (não exige) `freezed`.
- `AppFailure` selado; leitura estrita do contrato.
- Retry automático desligado; filtro como chave de `family`; sem mutations.
- Regras de camada conferidas por `architecture_test.dart`.

## Validação

App de referência com analyze limpo e testes, repetidos num app criado do zero com o kit da `flutter-layout`. Testes da skill com subagentes não rodados (sem autorização).
