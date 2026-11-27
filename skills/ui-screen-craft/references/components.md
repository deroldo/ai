# Catálogo de componentes

Cada componente: **API** (parâmetros tipados, sem pilha de booleanos), **receita** (valores de `tokens.md`) e **estados**. Crie no kit compartilhado; a tela só chama. Nomes são sugestão; mantenha a API equivalente em qualquer stack.

## Estrutura

### Shell de tela — `screen(title, body, {actions, bottom_bar})`
App bar (`surface`, sem elevação, título `title_large` à esquerda, ações à direita com tooltip) → safe area → rolagem → padding horizontal `screen_h`, vertical 16 → coluna com `spacing section` → conteúdo com largura máx. 560 centralizado. Com `bottom_bar`, o conteúdo rola e a barra fica fixa (ver bottom action bar). Uma única definição; nunca monte scaffold à mão.

### Seção — `section(title, {action_label, on_action, count}, content)`
`section_header` + conteúdo com `spacing md`. Se a seção é assíncrona, ela é dona dos 4 estados (ver "Estados").

### Cabeçalho de seção — `section_header(title, {count, action_label, on_action})`
Linha: título `title_medium` w600 · contagem opcional (`label_medium` em chip de tinta neutra) · espaço · ação `text button` ("Ver tudo"). Contagem só se o total é real e completo.

### Rótulo de grupo — `group_label(text)`
CAIXA ALTA, 12, w700, espaçamento 0.8, `on_surface_variant`, padding esquerdo 4, abaixo 6.

## Ações

### Botão — `app_button(label, on_press, {variant, size, icon, trailing_icon, loading, expanded})`
| Variante | Fundo | Texto | Borda | Uso |
|---|---|---|---|---|
| `primary` | `primary` | `on_primary` | — | A ação da vista (uma) |
| `secondary` | `secondary_container` | `on_secondary_container` | — | Alternativa forte |
| `outline` | transparente | `on_surface` | `outline` 1 | Secundária ("Recusar", "Voltar") |
| `ghost` | transparente | `primary`/`secondary` | — | Terciária, "Ver tudo", link |
| `danger` | `error` | `on_error` | — | Confirmação destrutiva (só dentro do diálogo) |

Tamanhos: `large 52` (CTA), `medium 48`, `small 40` (linha densa). Raio `md`. Rótulo `label_large`, 1 linha + reticências; ícone 20 + gap 8. `expanded` = largura total.
Estados: desabilitado = opacidade 0.5 e sem toque; **loading** = desabilitado + spinner 18–20 (traço 2) na cor do texto, ou rótulo no gerúndio ("Salvando…"); pressionado = feedback de pressão da plataforma (ripple no Material, `:active` no web); web: `:hover` com camada `on_surface` 8% e foco visível (anel 2 `primary`, afastado 2).

### Ícone com rótulo — `icon_action(icon, label, on_press)`
Botão só de ícone: alvo 48, ícone 24, tooltip/rótulo de acessibilidade obrigatório.

### Ação rápida — `quick_action(icon, label, on_press)`
Cartão pequeno em grade de 3–4: ícone 24 em `primary` em círculo de tinta 0.08 (40), gap 6, `body_small` w600 centralizado, 2 linhas máx.

## Superfícies

### Cartão — `app_card(child, {on_tap, selected, padding, tone})`
`surface`, raio `card`, borda `outline_variant` 1, padding `card_pad`, `shadow_card` opcional. Tocável: ripple com o mesmo raio. **Selecionado**: borda 2 `primary` + `shadow_selected` + ícone check/radio no canto. Nem toda seção precisa de cartão.

### Grupo agrupado — `grouped_list(label, items)`
`group_label` + um cartão (recorte arredondado) com `list_item`s separados por divisor `outline_variant` recuado 56 (alinha com o texto, não com o ícone). Grupo vazio some, inclusive o rótulo.

### Item de lista — `list_item(title, {subtitle, leading, trailing, on_tap, destructive})`
Padding h16 v12, altura mín. 56. `leading` = `icon_avatar` (40) ou `avatar`; título `title_small` (máx. 2 linhas), subtítulo `body_small` `on_surface_variant`; `trailing` = chevron (navega), valor, chip ou switch. `destructive` = ícone e texto em `error`, sem chevron. Ação do item fica **abaixo** do subtítulo em tela estreita, não espremendo o título.

### Avatar de ícone — `icon_avatar(icon, tone, {size})`
Círculo `size` (40) em `tint(tone, 0.08–0.15)`, ícone 20 na cor cheia do tom. Principal forma de cor entrar na tela.

### Avatar — `avatar(name, {image_url, size})`
Imagem circular; sem imagem ou falha → iniciais (primeira e última palavra) w700 com tamanho ≈ 0.4 × diâmetro, sobre a tinta 0.16 de um tom **estável por nome** (mesmo nome, mesmo tom, entre 4–5 tons do tema): a lista ganha ritmo de cor sem inventar significado.

### Linha de metadado — `meta_row(icon, text)`
Ícone 16 `on_surface_variant` + gap 6 + `body_small`/13 `on_surface_variant`, 1 linha. Empilhe 1–3 por cartão; nunca invente metadado.

### Bloco de resumo — `summary_block(rows, {total})`
Linhas rótulo (`body_medium` `on_surface_variant`) ↔ valor (`body_medium` w600, à direita), spacing 8; total depois de divisor: rótulo w700, valor `dinheiro` w800. Desconto: valor antigo riscado em apagado + novo em `success`.

### Banner — `banner(tone, text, {title, action_label, on_action})`
Fundo `tint(tone, 0.10–0.12)`, raio `md`, padding 12, ícone 20 no tom + gap 12 + texto `body_medium`; título opcional w600 no tom; ação "Label →" em `ghost`. Tons: `info`, `warning`, `success`, `error`. Só quando a informação muda o que a pessoa faz.

### Status chip — `status_chip(label, tone, {icon})` + `status_help(meaning, who_acts, next_step)`
Padding h12 v4, raio `md` (ou pílula), fundo `tint(tone, 0.12)`, texto `label_medium` w600 no tom, ícone 14 opcional. O contrato manda o **valor** (`pending_response`); o cliente/kit mapeia valor → texto + tom + ícone num lugar só, e valor desconhecido não mostra chip. Ao lado, no detalhe, botão "?" (ícone 18, alvo 48) que abre diálogo: significado, quem age agora, próximo passo; num cartão tocável de lista o "?" fica de fora (dois alvos competindo). Mapa: pendente/aguardando → `warning`; confirmado/ativo → `success`; concluído → `info` ou neutro; cancelado/expirado/recusado → neutro (`on_surface_variant`); bloqueado/suspenso (ação administrativa) → `warning` se reversível e pede atenção, neutro se é só estado. Em tabela, um "?" por linha pesa: use legenda no cabeçalho da coluna ou tooltip no chip.

### Indicador — `stat_card(label, value, {icon})` / `metric_card(label, value, {delta, period, icon})`
Topo: rótulo em **eyebrow** à esquerda · caixa de ícone 36 (raio `control`, tinta 0.12) à direita. Embaixo: valor `display_small` w800 na fonte de título, 1 linha. `metric_card` acrescenta o delta em chip `success`/`error` + "vs período". Delta some sem período anterior; o cartão some sem dado. Em grade de colunas iguais (2 em tela estreita, 3–4 em tela larga).

### Eyebrow — `eyebrow(text)`
CAIXA ALTA 11, w700, espaçamento 1.0, `on_surface_variant`. Rótulo de indicador, cabeçalho de tabela, par rótulo/valor, acima de um título grande. Uma vez por bloco.

### Cartão herói — `hero_card(title, {eyebrow, body, action})`
A âncora da vista (no máx. uma): fundo `inverse_surface`, raio `panel`, padding 24, `shadow_panel`; eyebrow em `inverse_primary`, título `headline_small` e texto em `on_inverse_surface`; ação em botão `inverse_primary` com texto `inverse_surface`. Só para o que pede atenção agora; sem motivo, não existe.

### Par rótulo/valor — `field_pair(label, value)` / `field_grid(columns, pairs)`
Eyebrow + valor `body_medium`; em grade de 2–3 colunas no detalhe de registro.

### Célula de identidade — `identity_cell(name, {subtitle})`
`avatar` 36 + nome `title_small` + apoio `body_small` apagado, 1 linha cada. Primeira coluna de tabela e de item de lista de pessoas.

## Entrada

### Campo — `labeled_field(label, {hint, prefix_icon, help, error, required, keyboard, obscure})`
Preenchido `surface_container_low`, borda `outline_variant`, foco `secondary` 1.6, erro `error`; raio `md`; padding 16; altura ~52. Rótulo acima ou flutuante; ícone prefixo 20 apagado; ajuda `body_small` apagado **só sem erro**; erro inline `body_small` `error` com texto que diz como corrigir. Opcional marcado "(opcional)", não obrigatório com asterisco.

### Filtro em chips / segmented — `filter_chips(options, selected)` / `segmented(options, selected)`
Chips pílula: neutro `surface_container`, selecionado `primary_container` + texto `on_primary_container` w600 + ícone check; contagem real opcional. Segmented: trilho `surface_container` padding 4 raio `md`; segmento ativo `surface` + `shadow_card` + w700. 2–4 opções.

### Progresso de etapas — `step_progress(current, total, {label})`
"Etapa 2 de 3 · Horário" em `label_medium` apagado + barra linear fina (4) em `primary` sobre `surface_container_high`, ou pontos (ativo largo).

## Estados

### State view — `state_view(kind, title, {message, action_label, on_action, compact})`
Centralizado, padding 24: círculo 72 em `tint(tom, 0.12)` com ícone 34 no tom → 20 → título `title_medium` centralizado → 8 → mensagem `body_medium` apagado → 24 → `app_button(medium, não expandido)`. `kind`: `empty` (tom `primary`, diz a próxima ação), `empty_filtered` ("Nenhum resultado" + "Limpar filtro"), `error` (tom `error`, "Tentar de novo" que refaz só aquela leitura), `offline`, `forbidden`. **Compacto** (dentro de uma seção): linha com ícone 20 + texto `body_medium` apagado + `ghost` "Tentar de novo".

### Skeleton — `skeleton_tiles(n)`, `skeleton_cards(n)`, `skeleton_form(fields)`, `skeleton_detail()`, `skeleton_section(lines)`
Blocos em `tint(primary, 0.08)` (ou `surface_container_high`), raio `md`; círculos para avatar.
- tiles: círculo 40 + linhas 12×160 e 12×220 (larguras alternadas por índice);
- cards: cartão `card_pad` com círculo 40, linha 16, linha 12, pílula 64×20 ("preço");
- form: por campo, rótulo 12×96 + caixa 52; botão 52 no fim;
- detail: círculo 72, linhas 180×18 e 120×14, 2 cartões de 96;
- section: título 16×140 + `lines` linhas.
Mesma altura do conteúdo final para não "pular". Animação (pulse 900 ms opacidade 0.45→1) se a stack tiver; senão estático.

## Feedback

### Toast/snackbar — `feedback(tone, message, {action})`
Flutuante, raio `md`, fundo sólido do tom (`success`/`error`/`warning`/`info`; neutro = `inverse_surface`), ícone 20 + gap 12 + texto `body_medium` em `on_tone` (branco no claro, escuro no escuro); esconde o anterior antes de mostrar. Erro pode ter ação "Tentar de novo". Com modal/painel aberto, o erro vai num banner **dentro** dele (o toast fica atrás da camada modal).

### Confirmação destrutiva — `confirm_destructive(title, consequence, confirm_label)`
Diálogo raio 16: título = a ação ("Cancelar agendamento?"), texto = o que acontece e se volta atrás, botões: "Voltar" (`ghost`) e o verbo repetido em `danger` ("Cancelar agendamento"). Enquanto confirma, botão em loading e diálogo não fecha.

### Diálogo — `app_dialog(title, body, actions)`
Raio 16, padding 24, título `headline_small`, no máx. 2 ações (primária à direita).

### Bottom sheet — `app_sheet(title, content, {primary_action})`
Topo raio 20, alça 40×4 `outline` raio 2 (margem 8 em cima, 16 embaixo), título `headline_small` + fechar, divisor, conteúdo, ação primária 52 no fim dentro da safe area. Abre por cima da navegação.

### Barra de ação inferior — `bottom_action_bar(primary, {secondary, caption})`
Fixa, `surface`, `shadow_bar_up`, padding 16 + safe area; legenda opcional acima ("Total R$ 90,00", "Etapa 2 de 3") e no máx. 2 botões (secundário outline à esquerda, primário expandido). Nunca cobre conteúdo: a rolagem ganha folga inferior igual à altura da barra.

## Web

### Cabeçalho de página — `page_header(title, {subtitle, help, primary})`
Título `headline_medium` + "?" de ajuda opcional (o que é a página e como funciona) · subtítulo apagado · primária à direita (`medium`). Uma por página.

### Tabela — `data_table(columns, rows, {sticky_actions})`
Contêiner `surface` raio `card` borda `outline_variant`; cabeçalho em eyebrow sobre `surface_container_low`; células padding h16 v12, linha 48–56 com divisor `outline_variant`; texto longo 1–2 linhas + reticências (sem largura fixa); números e dinheiro à direita; coluna de ações fixa à direita com `icon_action`/`outline small`; rolagem horizontal com largura mínima. Estados no corpo: skeleton com N linhas **na altura real** imitando cada coluna; vazio e erro como `state_view` centralizado numa linha que ocupa a tabela.

### Paginação — `pagination(page, {has_next, total})`
"Anterior" / "Próxima" outline small + "Página N" (ou "1–20 de 134" só se o total vier do servidor). Busca/filtro volta para a página 1.

### Painel lateral — `side_panel(title, content, {primary, secondary})`
Abre da direita, largura 480–640 (tela cheia abaixo de 600), raio `panel` só na borda interna, `shadow_panel`, scrim 50%; cabeçalho fixo (título `headline_small` + fechar) e rodapé fixo com ações (secundária ghost à esquerda, primária à direita). Esc e clique no scrim fecham, **exceto** durante envio; foco vai para o primeiro campo e volta ao botão que abriu ao fechar; foco preso dentro enquanto aberto.

### Shell lateral — `wide_screen(title, {brand, nav_groups, current, account, actions}, content)`
Menu lateral fixo de 264 em `inverse_surface` (a âncora da vista): marca no topo (logo para fundo escuro + nome em eyebrow `inverse_primary`), grupos com título em eyebrow e itens de 44 (ícone 20 + rótulo + contador em pílula só se real), item atual com fundo `on_inverse_surface` 8%, traço de 3 em `inverse_primary` à esquerda e peso 600; rodapé com a pessoa/contexto e botões de ícone (trocar, sair). Grupo sem item some. Conteúdo: `page_header` + seções a 24, padding 32, largura máx. 1200 (720 em formulário/leitura). O menu é orientação, nunca autorização.

### Abas de visão — `view_tabs(options, selected)`
Texto `label_large`; a atual em `on_surface` com traço de 2 em `primary`, as outras apagadas; régua fina embaixo. Para visões da mesma lista (não é filtro).

### Painel de acesso — `auth_screen(title, {badge, subtitle, logo, footer}, content)`
Sem app bar. Fundo com véu da marca (gradiente de tinta: `primary` 18% → 3% → `secondary` 12%; nunca cor sólida). Painel central `surface`, largura máx. 440, raio `panel`, borda `outline_variant`, `shadow_panel`, padding 32: logo · selo em pílula de tinta (nome do painel) · título `headline_medium` centralizado · apoio apagado · campos · envio · rodapé `body_small`. Login, recuperar senha, convite, escolha de contexto.

### Teclado e foco
Tudo alcançável por Tab em ordem visual; foco visível sempre; Enter envia formulário; Esc fecha diálogo/painel; "bloquear saída durante envio" = desabilitar fechar/voltar e, se houver navegação de rota, guarda de rota ou `beforeunload`.

## Navegação

3–5 destinos principais → barra de navegação inferior (ícone + rótulo; ou **pílula flutuante** só com ícone: barra de 64 em `inverse_surface`, margem 16, `shadow_panel`, botões circulares de 44, o atual preenchido com `inverse_primary` e ícone cheio, rótulo em tooltip/acessibilidade, nome repetido na app bar). Tocar de novo na aba atual volta à raiz. Listas na raiz de aba ganham folga inferior para não ficar atrás da barra.
