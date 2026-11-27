# Design: skill `flutter-layout`

Data: 2026-11-26 · Status: aprovado e implementado

## Intenção

Skill para criar, refatorar e revisar telas em Flutter puro com boa UI e UX. É irmã da `derust-sdui-layout`: a `ui-screen-craft` define o quê e o porquê, e a `flutter-layout` define como fazer em Flutter.

Resultado esperado: telas consistentes entre projetos, montadas a partir de um kit já testado em vez de reescrito a cada vez.

## Objetivos

- Exigir `ui-screen-craft` como sub-skill, sem repetir as regras, os textos ou o checklist dela.
- Entregar um kit Flutter que compila, com testes, cobrindo o catálogo de `ui-screen-craft/references/components.md`.
- Entregar telas de exemplo para as 10 receitas de `screen-recipes.md`.
- Funcionar em celular e em telas largas (web, desktop, tablet).
- Servir também para projeto que já tem design system: reusar o que existe e aplicar as regras, sem sobrescrever.

## Fora do escopo

- Camada de dados e arquitetura: Riverpod, go_router, dio, repository, controller, Firebase.
- React.
- Marcas de produtos específicos e seus valores.
- SDUI/Stac, que continua com a `derust-sdui-layout`.
- Regras de git, commit e fluxo de entrega.

## Anti-objetivos

A skill falha, mesmo compilando, se:

- o kit obrigar o projeto a adotar uma lib de estado, rota ou fonte;
- o `SKILL.md` virar cópia da `ui-screen-craft`;
- o agente continuar estilizando controles ou criando estados à mão nas telas;
- as telas saírem com cara de template: cinza neutro com uma cor primária.

## Abordagens consideradas

| Abordagem | Ganho | Custo |
|---|---|---|
| **1. Kit completo e testado (escolhida)** | Consistência; o código é copiado já testado | Mais trabalho e manutenção |
| 2. Só documentação | Rápida e fácil de manter | Cada projeto reescreve o kit; nada garante que os trechos compilam |
| 3. Templates do zip ajustados + documentação | Esforço médio | Tabela, shell web, formulários e parte dos estados ficam improvisados |

Escolhida a 1, porque a consistência vem principalmente do kit pronto.

## Estrutura

Local: `~/.claude/skills/flutter-layout/`, junto das outras duas skills de layout.

```
SKILL.md
references/
  translation.md       conceito agnóstico → widget/API do Flutter e do kit
  screen-patterns.md   receitas: como montar cada uma com o kit
  design-system.md     tokens, paleta derivada, tema, fontes
  flutter-pitfalls.md  armadilhas de Flutter
assets/
  harness/             projeto Flutter que compila e testa o kit e os exemplos
    lib/kit/           tokens, tema, componentes por assunto, barrel kit.dart
    lib/examples/      um arquivo por receita
    test/
```

O kit e os exemplos ficam só dentro do harness, sem segunda cópia em `assets/`.

`SKILL.md` segue o formato da derust: visão geral, procedimento, tabela "precisa de → use", regras específicas de Flutter, erros comuns e referências. O frontmatter `description` descreve só quando usar, e deixa claro que app Flutter servido por SDUI é com a `derust-sdui-layout`.

## Decisões sobre o kit

**Dependências.** Só o SDK do Flutter. Ícones Material. Nada de `google_fonts`: o tema recebe os nomes das famílias de título e corpo, e o app as empacota.

**Tema.** `ThemeData` Material 3 estiliza os controles nativos (botões, campos, cartões, chips, snackbar, sheet, diálogo, divisor, app bar, switch). O `AppButton` usa `FilledButton`, `OutlinedButton` e `TextButton` por baixo. Isso substitui o botão do zip, feito com `Material` + `InkWell`. Papéis que o `ColorScheme` não tem (`success`, `warning`, `info`) vão em `ThemeExtension`.

**Identidade.** A paleta é derivada de uma cor da marca, com o algoritmo de `tokens.md` ("Identidade a partir da marca"): ajuste de contraste no próprio matiz e neutros tingidos. Funciona em runtime, para white-label. Há versões clara e escura. Sem marca, usa a paleta fallback e o agente avisa que é fallback.

**Raio.** Por papel (`control` 12, `card` 16, `panel` 24, `pill`), como na `ui-screen-craft`. A regra de "um raio por produto" do zip não entra. Num projeto existente com outra convenção, vale a do projeto.

**Dados e ações.** Componentes recebem valores e callbacks. Textos de dinheiro e data chegam já formatados, então o kit não depende de `intl`. Textos padrão do kit são em pt-BR e podem ser trocados por parâmetro. Identificadores em inglês.

**Estados assíncronos.** O kit define um tipo fechado (`sealed`) com carregando, erro e dados, e um widget de região que recebe: o estado, o teste de vazio, o skeleton, o vazio, o conteúdo e o retry. Cada projeto converte o estado da própria lib para esse tipo, e `translation.md` mostra como.

**Envio.** O botão recebe `loading`, o que bloqueia o duplo toque. O shell permite bloquear a saída durante o envio (`PopScope`). Erros por campo entram por parâmetro.

**Navegação.** Shells e barras recebem destino atual e `onSelect`, sem conhecer o router.

**Responsividade.** Breakpoints 600, 1024 e 1440 por largura disponível. Há shell estreito, shell largo com menu lateral e tela de acesso. Abaixo de 1024 o menu lateral vira drawer. O painel lateral ocupa a tela toda abaixo de 600. A tabela ganha rolagem horizontal.

**Movimento.** Animações discretas pelos tokens de duração, respeitando "reduzir movimento". Skeleton com pulse, estático quando o movimento está reduzido.

**Acessibilidade.** Alvos de 48, tooltip obrigatório em botão só de ícone, texto ampliado sem estouro, foco visível e Esc no web.

## Aproveitado do zip

Tokens (`AppSpacing`, `AppMotion`, sombras), skeleton, state views, barra de navegação flutuante em pílula (sem a parte de permissões e de router) e a lista de armadilhas de Flutter, depois de conferidas na versão atual do SDK.

## Procedimento da skill

1. Inspecionar o projeto: `CLAUDE.md`, `pubspec.yaml`, tema e widgets existentes. As convenções do projeto têm prioridade.
2. Se não há design system, copiar o kit para `lib/ui/`. Se há, reusar, e acrescentar só o componente que falta.
3. Definir a identidade.
4. Escrever o brief da tela, escolher shell e receita.
5. Compor só com o kit.
6. Verificar: `dart format`, `flutter analyze`, `flutter test` e o checklist da `ui-screen-craft`. Se o app não foi executado, dizer que não houve checagem visual.

Para revisão de tela existente: aplicar o checklist e listar os problemas antes de alterar.

## Como validar

**Kit.** No harness, com Flutter 3.50.0 e Dart 3.14.0:

- `flutter analyze` sem avisos e `dart format` sem diferenças;
- teste de contraste da paleta derivada com várias cores difíceis (amarelo, cinza, muito clara, muito escura), no claro e no escuro;
- cada exemplo renderiza sem estouro em 360×800 e 1280×800, nos temas claro e escuro, e com texto em 2×;
- a região assíncrona mostra um único estado por vez, e erro nunca aparece como vazio;
- botão em loading não dispara o callback.

**Skill.** Pelo método da `superpowers:writing-skills`: antes de escrever o `SKILL.md`, rodar cenários com subagentes sem a skill e anotar as falhas. Depois, repetir os mesmos cenários com a skill. Cenários:

1. lista com filtro num app vazio;
2. formulário com envio, num app que já tem tema próprio;
3. revisão de uma tela "funciona mas está feia";
4. tela de administração em web.

Isso depende da autorização do usuário para usar subagentes.

## A critério de quem implementa

Nomes dos arquivos e das classes, divisão do kit, API detalhada dos componentes (equivalente à do catálogo) e dados fictícios dos exemplos.

## Mudanças na implementação

- **Dependências:** o Flutter 3.50 depreciou `package:flutter/material.dart`. O kit usa o SDK e o pacote oficial `material_ui`.
- **Testes da skill com subagentes:** não rodados, por falta de autorização. Kit e exemplos foram validados por analyze, testes e inspeção de imagens; o efeito do `SKILL.md` sobre um agente não foi testado.
- **Local:** as skills foram movidas para `skills/` deste repositório e instaladas por link simbólico.
- **Plano de implementação:** a pedido de criar e instalar, a implementação partiu direto deste design.
