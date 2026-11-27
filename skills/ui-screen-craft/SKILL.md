---
name: ui-screen-craft
description: Use when criar, refatorar, revisar ou padronizar telas, páginas, layout, componentes de UI, design system, tema, paleta ou tokens em qualquer stack (Flutter, React, SDUI, web, mobile) — inclusive quando a tela "funciona mas está feia", sem hierarquia, com estados de loading/vazio/erro faltando, formulários sem feedback ou visual inconsistente entre telas.
---

# UI screen craft

## Visão geral

Telas bonitas e funcionais vêm de **contenção e consistência**, não de decoração. O padrão é uma cadeia; cada elo só consome o anterior:

```
tokens (1 arquivo) → tema (estiliza os controles nativos) → kit de componentes
  → receitas de tela (só compõem o kit) → contrato de estados e feedback → checklist
```

Uma tela que pula elos (cor solta, botão estilizado na hora, estado esquecido) é onde a qualidade cai. Esta skill é agnóstica: descreve o quê e o porquê com valores concretos. A skill da stack (ex.: `derust-sdui-layout`) diz como.

## Procedimento para uma tela

1. **Inventário.** Ache tokens, tema e kit que o projeto já tem e reuse. Só crie o que falta, no lugar compartilhado, nunca dentro da tela.
2. **Identidade.** Com marca: derive a paleta da cor de ação (contraste garantido), tinja os neutros com ela e escolha o par de fontes título/corpo (`references/tokens.md`, "Identidade a partir da marca"). Sem marca: a paleta fallback (clara por padrão, escura com as mesmas chaves), e avise que é fallback.
3. **Brief da tela** (escreva antes de compor, 5 linhas):
   - tarefa principal (1 frase) e quem usa (consumidor ou operacional);
   - **a** ação primária (uma só) e as secundárias;
   - dados reais do contrato (só o que a API devolve; o resto não aparece);
   - regiões assíncronas e os 4 estados de cada uma;
   - escritas e o feedback de cada uma.
4. **Receita.** Escolha o esqueleto em `references/screen-recipes.md`.
5. **Compor** só com componentes de `references/components.md`. Padrão que aparece 2+ vezes vira componente.
6. **Textos** pelo contrato de `references/ux-writing.md`.
   Contrato incompleto (rota, formato de erro, campo que pode faltar): não invente comportamento visível; registre a suposição num comentário/nota e pergunte.
7. **Checklist** de `references/checklist.md` antes de entregar.

## As regras (aplique todas, sempre)

| # | Regra | Valor |
|---|---|---|
| 1 | Tokens num lugar só; tela sem cor ou número literal | trocar a marca = editar 1 arquivo |
| 2 | Um raio por papel, crescendo com o contêiner | `control 12` (botão, campo, banner, chip retangular) · `card 16` (cartão, lista agrupada, tabela, diálogo) · `panel 24` (painel de acesso, cartão herói, painel lateral); círculo; pílula só em chip/nav; nenhum valor fora disso |
| 3 | Cor entra como **tinta** | cor a 8–15% atrás de ícone/texto na cor cheia; sólido só no CTA primário e na nav; no máx. **uma** superfície invertida por vista como âncora (menu lateral, cartão herói ou barra flutuante) |
| 4 | Ritmo 4/8 | gutter 16; dentro do componente 8/12; entre seções 24; 32 antes do botão de envio |
| 5 | Peso faz hierarquia, não tamanho | faixa 12–18 no corpo; título w600–700; dinheiro e número de destaque w800; apoio em `on_surface_variant`; rótulo de grupo caixa alta 12, w700, espaçamento 0.8. Salto de escala só no par **eyebrow → número/título grande** (11 caixa alta sobre 24–32), uma vez por bloco |
| 6 | 4 estados **por região** assíncrona | skeleton, erro com retry, vazio, conteúdo; uma seção falha sem apagar a tela |
| 7 | Skeleton tem o formato do conteúdo | círculo + 2 linhas para item; caixa de 52 para campo; altura real do cartão; spinner só dentro de botão |
| 8 | Erro nunca vira vazio | nem lista vazia, nem zero, nem "tudo em dia"; vazio filtrado ≠ vazio inicial |
| 9 | Uma ação primária por vista | filled > outlined > text; mobile: CTA largura total 52 ou barra inferior fixa, conteúdo até 560; web: primária no cabeçalho da página ou no rodapé do painel/diálogo |
| 10 | O botão de envio é dono do loading | desabilita, troca por spinner ou gerúndio, bloqueia duplo envio e saída da tela |
| 11 | Toda escrita tem feedback | sucesso no particípio sem exclamação; destrutiva confirma com o verbo repetido |
| 12 | Cartão escaneável | linha de metadado (ícone 16 + 6 + texto 12–13 apagado); dinheiro à direita, w700–800, formatado no locale |
| 13 | Agrupe em vez de soltar | rótulo de grupo + um cartão com itens e divisor recuado; chevron = navega; destrutivo em `error` sem chevron |
| 14 | Seleção nunca só por cor | borda 1→2 na primária + sombra suave + ícone check/radio |
| 15 | Status sempre explicado | chip com tinta + texto (+ ícone) e "?" que diz o significado e o próximo passo; recusado é neutro, não erro |
| 16 | Nenhum número inventado | bloco sem dado some; contagem parcial some; variação sem período anterior some |
| 17 | Home = o que pede atenção hoje | em ordem de urgência, sem repetir o que as abas já mostram |
| 18 | Densidade por contexto | consumidor: respiro, cartões, imagem; operacional: denso, sem decoração nem animação |

## Como traduzir para uma stack

A stack precisa fornecer, nesta ordem: (1) módulo de tokens com os nomes de `tokens.md`; (2) tema que aplica os tokens aos controles nativos (botões, campos, cartões, chips, snackbar, sheet, divisor, app bar) para que o controle cru já saia certo; (3) kit com os componentes de `components.md` com a mesma API; (4) shell de tela (app bar + safe area + scroll + gutter + largura máx.); (5) primitivas de estado assíncrono por região e de feedback (toast, diálogo, sheet). Quando a stack não tem algo (ex.: animação), use o substituto estático de `tokens.md` ("Movimento"), nunca pule a regra. Plataforma muda o layout, não as regras: mobile e web têm shells, larguras e alvos próprios (`tokens.md` "Plataforma", `components.md` "Web").

## Erros comuns

| Erro | Correção |
|---|---|
| Cartão, borda e sombra em tudo | Hierarquia por peso, cor apagada e espaço; cartão só para agrupar |
| Várias cores sólidas competindo | Uma primária sólida; o resto em tinta |
| Spinner de tela cheia | Skeleton com o formato, por região |
| Erro do servidor exibido como "Nenhum item" | Estado de erro tipado com retry |
| Dois botões filled lado a lado | Primária filled + secundária outlined/text |
| Raio 8 aqui, 10 ali, 14 acolá | O raio do papel (`control`, `card`, `panel`) |
| Tela correta mas "sem marca" (cinza neutro + uma primária) | Neutros tingidos pela cor de ação + par de fontes título/corpo + uma âncora invertida |
| Cor da marca aplicada sem conferir contraste | Derivar: ajustar no próprio matiz até 4.5:1 e escolher o texto sobre ela pela conta |
| "Sucesso!" genérico | "Agendamento cancelado" (particípio, diz o que mudou) |
| Métrica ou contagem fabricada para encher | Bloco some |
| Status só por cor | Texto + ícone + tinta |
| Texto de apoio em preto | `on_surface_variant` |

## Referências

- `references/tokens.md`: papéis de cor, paletas fallback clara/escura, tipografia, espaçamento, raio, sombra, tinta, movimento.
- `references/components.md`: catálogo com API, receita visual e estados.
- `references/screen-recipes.md`: esqueletos de lista, detalhe, formulário, etapas, resumo, homes, configurações, tabela admin, gates.
- `references/ux-writing.md`: contrato de textos.
- `references/checklist.md`: portão de qualidade.
