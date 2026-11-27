# Tokens

Use os tokens do projeto quando existirem; esta página é o vocabulário e o **fallback**. Os nomes seguem os papéis do Material 3 porque quase toda stack mapeia neles (Flutter `ColorScheme`, CSS vars, Stac `ColorScheme`).

## Papéis de cor

| Papel | Uso |
|---|---|
| `primary` / `on_primary` | CTA primário sólido, seleção, foco, nav ativa. Pouca área |
| `primary_container` / `on_primary_container` | Fundo de seleção, chip selecionado, destaque suave |
| `secondary` (+ `on_`, `container`) | Apoio: link, foco de campo, selos informativos |
| `background` | Fundo do app (neutro, levemente fora do branco) |
| `surface` | Cartões, sheets, app bar (branco no claro) |
| `surface_container_lowest … highest` | Camadas tonais: input preenchido, trilho de segmented, skeleton, divisórias de bloco |
| `on_surface` | Texto principal |
| `on_surface_variant` | Texto de apoio, metadado, ícone secundário, placeholder |
| `outline` / `outline_variant` | Borda de controle / borda sutil de cartão e divisor |
| `inverse_surface` / `on_inverse_surface` | Snackbar neutro, tooltip e a **âncora invertida** da vista (menu lateral, cartão herói, barra flutuante) |
| `inverse_primary` | Cor de ação sobre `inverse_surface` (item ativo do menu, botão do herói, aba atual) |
| `scrim` | Fundo de modal (preto 50%) |
| `error` (+ `on_`, `container`) | Erro, destrutivo |
| `success`, `warning`, `info` | Status (extensão semântica; sempre com texto/ícone) |

## Paleta fallback CLARA (padrão)

Neutra, duas cores de marca (ardósia + verde-azulado) sobre neutros quentes. Contraste de texto conferido (≥ 4.5:1 contra `surface`).

| Token | Valor | | Token | Valor |
|---|---|---|---|---|
| `primary` | `#2F4B7C` | | `background` | `#F6F6F4` |
| `on_primary` | `#FFFFFF` | | `surface` | `#FFFFFF` |
| `primary_container` | `#E3EAF6` | | `surface_container_lowest` | `#FFFFFF` |
| `on_primary_container` | `#142A4D` | | `surface_container_low` | `#F6F6F4` |
| `secondary` | `#0F7F74` | | `surface_container` | `#EFEFEC` |
| `on_secondary` | `#FFFFFF` | | `surface_container_high` | `#E6E6E2` |
| `secondary_container` | `#D5F0EC` | | `surface_container_highest` | `#DCDCD7` |
| `on_secondary_container` | `#063F39` | | `on_surface` | `#1C1E21` |
| `error` | `#B82B41` | | `on_surface_variant` | `#5E6369` |
| `on_error` | `#FFFFFF` | | `outline` | `#C9CCCF` |
| `error_container` | `#FCE8EB` | | `outline_variant` | `#E3E5E7` |
| `on_error_container` | `#7A1424` | | `inverse_surface` | `#2A2D31` |
| `success` | `#1A7443` | | `on_inverse_surface` | `#F1F1EF` |
| `warning` | `#9A5B00` | | `scrim` | `#000000` a 50% |
| `info` | `#2A65A3` | | `inverse_primary` | `#9DB8E8` |

## Paleta fallback ESCURA (mesmas chaves)

| Token | Valor | | Token | Valor |
|---|---|---|---|---|
| `primary` | `#9DB8E8` | | `background` | `#121315` |
| `on_primary` | `#10284F` | | `surface` | `#1A1C1F` |
| `primary_container` | `#26406B` | | `surface_container_lowest` | `#0E0F11` |
| `on_primary_container` | `#DCE6F8` | | `surface_container_low` | `#1A1C1F` |
| `secondary` | `#5FD0C2` | | `surface_container` | `#212428` |
| `on_secondary` | `#003731` | | `surface_container_high` | `#2A2D32` |
| `secondary_container` | `#0F4F48` | | `surface_container_highest` | `#34383D` |
| `on_secondary_container` | `#C9F2EC` | | `on_surface` | `#ECEDEE` |
| `error` | `#F08C9B` | | `on_surface_variant` | `#A6ABB2` |
| `on_error` | `#4D0A15` | | `outline` | `#4A4F56` |
| `error_container` | `#6B1B28` | | `outline_variant` | `#30343A` |
| `on_error_container` | `#FDDDE2` | | `inverse_surface` | `#ECEDEE` |
| `success` | `#6CCB93` | | `on_inverse_surface` | `#1C1E21` |
| `warning` | `#F2B65C` | | `scrim` | `#000000` a 60% |
| `info` | `#8CB8E8` | | `inverse_primary` | `#2F4B7C` |

No escuro a elevação vem do tom da superfície (`surface_container_*`), não da sombra.

## Identidade a partir da marca

O que faz uma tela parecer "de um produto" e não um template é a marca aparecer **em tudo um pouco**, não em um lugar muito. Três passos, nesta ordem; o resultado é uma paleta com as mesmas chaves.

1. **Cor de ação com contraste por conta, não a olho.** A cor da marca vira `primary` só se der ≥ 4.5:1 como texto sobre `surface` e `background`; se não der, caminhe no próprio matiz (escurecendo no claro, clareando no escuro) até dar. `on_primary` é o melhor entre branco e tinta escura. `primary_container` = `surface` misturado com 12% da cor (28% no escuro); `on_primary_container` = a cor aprofundada até 4.5:1 sobre o container. `inverse_primary` = a cor ajustada até 4.5:1 sobre `inverse_surface`. Assim nenhuma marca é recusada (útil em multi-tenant/white-label: cada tenant manda só um hex).
2. **Neutros tingidos.** Misture a cor de ação nos neutros: fundo 5%, camadas 4–11%, bordas 14–18%, texto 24–25%, superfície inversa 35%; a sombra passa a usar a cor do texto. `surface` (cartão) fica intacto para destacar do fundo. Depois reconfira: texto principal ≥ 7:1, texto de apoio ≥ 4.5:1 sobre a camada mais escura. Cinza puro + uma primária é o que dá cara de template.
3. **Par de fontes.** Uma família com personalidade nos títulos e números (display, headline, `title_large`, app bar) e uma neutra e legível no corpo. A família de título leva peso 700–800, altura 1.15–1.3 e espaçamento levemente negativo nos tamanhos grandes. Sem fontes da marca, a do sistema nas duas.

Confira ainda ≥ 3:1 para ícone/borda de controle e o contraste do texto sobre a própria tinta de 12% (chip/banner). Não force escuro numa marca clara nem o contrário.

`on_tone` (texto sobre fundo sólido de status, ex.: toast): `#FFFFFF` no claro, `#1C1E21` no escuro (os tons escuros são claros).

## Tinta (como a cor entra na tela)

`tint(cor, alpha)` = a cor do tom com opacidade, atrás de ícone/texto na cor cheia.

| Alpha | Uso |
|---|---|
| 0.08 | Skeleton, avatar de ícone neutro, hover |
| 0.12 | Chip de status, círculo do state view, banner |
| 0.15–0.20 | Avatar de categoria, tag de destaque ("Recomendado") |

Sólido só no CTA primário, na nav e no snackbar. Status: `success`, `warning` (pendente/aguardando), `info`, `error`; estado neutro (cancelado, expirado, recusado) usa `on_surface_variant`.

## Tipografia

Par título/corpo (ver "Identidade a partir da marca"); sem fontes da marca, uma família sans legível do sistema nas duas. Os papéis de `display_*` a `title_large` usam a família de título.

| Papel | Tamanho | Peso | Altura | Espaçamento | Uso |
|---|---|---|---|---|---|
| `display_medium` | 32 | 800 | 1.15 | -0.5 | Título de página de entrada, número único da tela |
| `display_small` | 28 | 700 | 1.2 | -0.3 | Número de indicador, título de onboarding |
| `headline_medium` | 24 | 700 | 1.25 | -0.2 | Título de página grande |
| `headline_small` | 20 | 700 | 1.3 | 0 | Título de sheet, cabeçalho de etapa |
| `title_large` | 18 | 700 | 1.3 | 0 | App bar, título de detalhe |
| `title_medium` | 16 | 600 | 1.35 | 0 | Título de cartão/seção |
| `title_small` | 14 | 600 | 1.4 | 0 | Título de item de lista |
| `body_large` | 16 | 400 | 1.5 | 0 | Texto corrido, campo |
| `body_medium` | 14 | 400 | 1.5 | 0 | Corpo padrão |
| `body_small` | 12 | 400 | 1.45 | 0 | Metadado, ajuda |
| `label_large` | 14 | 600 | 1.2 | 0.1 | Botão |
| `label_medium` | 12 | 600 | 1.2 | 0.2 | Chip, tag |
| `label_small` | 11 | 600 | 1.2 | 0.4 | Selo pequeno |
| rótulo de grupo | 12 | 700 | 1.2 | 0.8, CAIXA ALTA | Cabeçalho de grupo de configurações |
| eyebrow | 11 | 700 | 1.2 | 1.0, CAIXA ALTA | Rótulo de indicador, cabeçalho de tabela, par rótulo/valor, acima de título grande |
| dinheiro | 16–22 | 800 | 1.2 | 0 | Preço, total |

No web, escreva tamanhos em `rem` (px ÷ 16) para respeitar o tamanho de fonte da pessoa.

Regras: hierarquia por peso e cor antes de tamanho; texto de apoio em `on_surface_variant`; permita quebra de linha (máx. 2 linhas em título de item + reticências); nunca encolha texto essencial.

## Espaçamento (base 4)

`xxs 2 · xs 4 · sm 8 · md 12 · lg 16 · xl 20 · xl2 24 · xl3 32 · xl4 40 · xl5 48 · xl6 64`

| Alias | Valor | Uso |
|---|---|---|
| `screen_h` | 16 | Gutter horizontal da tela |
| `section` | 24 | Entre seções |
| `card_pad` | 16 | Padding de cartão (12 em cartão denso) |
| `inline` | 8 | Ícone↔texto, botões lado a lado |
| `meta_gap` | 6 | Ícone de metadado ↔ texto |
| `before_submit` | 32 | Acima do botão de envio do formulário |

Gaps vêm de `spacing` do contêiner (coluna/linha/wrap), não de caixas vazias espalhadas.

## Raio

`xs 6 · sm 8 · md 12 · lg 16 · xl 20 · xl2 24 · pill 999`

Use o **papel**, não o número: quanto maior o contêiner, maior o raio (raio igual em tudo achata a hierarquia).

| Papel | Valor | Uso |
|---|---|---|
| `control` | 12 | Botão, campo, banner, chip retangular, skeleton, caixa de ícone |
| `card` | 16 | Cartão, lista agrupada, tabela, diálogo |
| `panel` | 24 | Painel de acesso, cartão herói, painel lateral (borda interna) |
| `pill` | 999 | Chip de filtro, tag, navegação flutuante |

`xl 20` no topo de bottom sheet. Não invente 10, 14.

## Elevação e sombra

| Token | Claro | Escuro |
|---|---|---|
| `shadow_card` | `#0E1B1A` 6%, blur 18, y 8 + `#0E1B1A` 4%, blur 2, y 1 | preto 25%, blur 16, y 6 (ou só tom) |
| `shadow_raised` | `#0E1B1A` 12%, blur 28, y 12 | preto 35%, blur 24, y 10 |
| `shadow_panel` | cor da sombra 18%, blur 40, y 20 + 6%, blur 10, y 6 | preto 45%, blur 32, y 14 |
| `shadow_bar_up` | preto 6%, blur 12, y -4 | preto 30%, blur 12, y -4 |
| `shadow_selected` | `primary` 12%, blur 16, y 6 | `primary` 20%, blur 16, y 6 |

Cartão padrão: `surface` + borda `outline_variant` 1 (0.6 se a stack aceitar) + `shadow_card` opcional. Prefira borda fina + tom a sombra pesada. `shadow_panel` só em quem flutua sobre a tela (painel de acesso, herói, barra flutuante, painel lateral). A cor da sombra é a do texto tingido, não preto puro.

## Movimento

Durações `instant 80 · fast 150 · normal 220 · slow 320`; curvas: padrão ease-out cubic, ênfase ease-in-out emphasized. Seleção e troca de ícone 150–200 ms; página 300 ms. Respeite "reduzir movimento". Animação nunca é o único feedback.

**Stack sem animação** (ex.: SDUI declarativo): troque o estado direto (borda/ícone/cor mudam sem transição), skeleton estático (blocos em `tint(primary, 0.08)`), e garanta que o feedback textual/visual exista mesmo sem movimento.

## Alvos e tamanhos

Alvo de toque ≥ 48 em toque (botão 52 grande / 48 médio); 40 só em linha densa ou desktop com ponteiro (tabela, toolbar). Ícone 20 em botão, 24 em ação, 16 em metadado; avatar 40 em item, 56–72 em cabeçalho.

## Plataforma

| | Mobile | Web |
|---|---|---|
| Shell | app bar + safe area + rolagem | cabeçalho de página (título + ajuda + primária à direita) + conteúdo; navegação lateral em admin |
| Largura de conteúdo | até 560 | formulário/leitura 720; admin/tabela 1200; painel lateral 480–640 |
| Breakpoints | — | 600 (1 coluna), 1024 (2 colunas/painel lado a lado), 1440 |
| Primária | CTA 52 largura total ou barra fixa | botão 40–48 no cabeçalho, no rodapé do painel ou do diálogo |
| Densidade | itens 56+, cartões | linhas de tabela 48–56, sem cartão por linha |
