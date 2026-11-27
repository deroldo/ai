# Receitas de tela

Cada receita: blocos de cima para baixo (componentes de `components.md`), estados e o que nunca fazer. Árvore em pseudo-estrutura; traduza para a stack.

## 1. Lista com busca, filtro e paginação

```
screen(title, actions: [icon_action(add)?])
├─ busca (labeled_field com ícone de lupa) — só se a busca é central; debounce ~400 ms
├─ filter_chips / segmented (2–4 opções; contagem só se real)
└─ região assíncrona "lista"
   ├─ carregando  → skeleton_tiles(6) ou skeleton_cards(3)
   ├─ erro        → state_view(error, retry = recarrega só a lista)
   ├─ vazio+filtro→ state_view(empty_filtered, "Limpar filtro")
   ├─ vazio       → state_view(empty, próxima ação: "Agendar horário")
   └─ conteúdo    → itens (list_item ou app_card) separados por 12, pull-to-refresh,
                    rodapé com loader ao paginar; folga inferior se houver barra/FAB
```
Item tipo cartão: linha 1 = `icon_avatar` · título (2 linhas) + subtítulo apagado · `status_chip` à direita; linha 2 = `meta_row`s (data, pessoa) · valor à direita w700. Toque abre o detalhe. O status chega como valor do contrato e o cliente mapeia valor → texto + tom + ícone; o "?" do status fica no detalhe, não no cartão tocável.
**Abas de visão ≠ filtro**: "Próximas/Anteriores" são visões; cada uma tem o próprio vazio ("Nenhuma reserva anterior"), sem "Limpar filtro". `empty_filtered` é só para busca/filtro que a pessoa aplicou.
Ordenação estável (atributo determinístico + id). Ao voltar de uma tela que pode mudar o item, recarregue em silêncio (sem skeleton; se falhar, mantém a lista). Puxar para atualizar quando a stack suportar.
**Nunca**: spinner de tela cheia; erro como "nenhum item"; contagem de filtro inventada; dois FABs.

## 2. Detalhe

```
screen(title curto, actions: [editar?])
├─ cabeçalho: imagem com proporção fixa (16:9) ou avatar 72 · título title_large/headline · status_chip + "?"
├─ blocos (seções em app_card ou grouped_list), na ordem de importância:
│   meta_rows / summary_block / descrição (máx. 4 linhas + "Ver mais")
├─ (bloco sem dado não aparece)
└─ bottom_action_bar(primária [+ secundária outline])  — ex.: "Remarcar" / "Cancelar"
```
Estados: skeleton_detail; erro em tela inteira só se o objeto principal falhou; blocos secundários com estado compacto próprio. Ação destrutiva → `confirm_destructive` → `feedback(success)` → volta/atualiza.
**Nunca**: ação principal escondida em menu; placeholder vazio para dado ausente.

## 3. Formulário (criar / editar)

```
screen(title: "Criar conta" | "Editar perfil", bottom_bar opcional)
├─ texto de apoio curto (1–2 linhas, body_medium apagado) — só se ajuda
├─ campos com spacing 16; group_label só com > 5 campos ou grupos de sentido distinto
│   labeled_field(rótulo, ícone, teclado certo, máscara, ajuda, erro inline)
├─ 32
└─ app_button(primary, large, expanded, loading) [+ secundária ghost abaixo, 8]
```
Botão de envio **no corpo**, logo após o último campo: barra fixa inferior costuma ficar atrás do teclado. Validação local leve ao sair do campo/enviar (formato, obrigatório); a validação final é do servidor. Distinga as respostas: erro de validação (ex.: 422) vai **para cada campo** + banner "Revise os campos destacados."; falha de rede/servidor vai para banner ou `feedback(error)` com o que fazer. Envio: loading no botão, sem duplo envio, tela não fecha; sucesso → `feedback(success, "Conta criada")` + navegação. Editando: carrega com `skeleton_form`. Opcional marcado "(opcional)". Senha com mostrar/ocultar e regra visível.
**Nunca**: botão habilitado durante envio; limpar o formulário em erro; mensagem "campo inválido" sem dizer como corrigir.

## 4. Fluxo em etapas (wizard, agendamento, checkout)

```
screen(title da etapa, bottom_bar)
├─ step_progress("Etapa 2 de 4 · Profissional")
├─ pergunta da etapa (headline_small) + apoio (body_medium apagado)
├─ opções selecionáveis (app_card selected / list_item com radio / grade de chips de horário)
└─ bottom_action_bar(caption: resumo do que já foi escolhido, primary: "Continuar" desabilitado até escolher)
```
Uma decisão por etapa; seleção com borda 2 + check; o escolhido é levado adiante (params/estado) e **revalidado no servidor** no fim. Voltar preserva escolhas.
**Nunca**: várias decisões numa etapa; "Continuar" habilitado sem escolha; reservar algo antes de confirmar.

## 5. Resumo / confirmação

```
screen("Revisar e confirmar", bottom_bar)
├─ app_card por item (o quê, com quem, quando) com meta_rows; ação "Alterar" ghost por bloco
├─ summary_block(linhas, total)
├─ banner(info) com a regra que importa (ex.: política de cancelamento) — se existir
└─ bottom_action_bar(caption: total, primary: "Confirmar agendamento", loading)
```
Estados de envio: loading no botão; erro de negócio (ex.: horário ocupado) muda a tela (banner + volta à etapa) em vez de "tente de novo"; sucesso mostra o resultado vindo do servidor (identificador só se o servidor gerou).

## 6. Home do consumidor

```
screen (sem título genérico; saudação "Olá, Nome" title_large)
├─ o que pede atenção agora (próximo compromisso, pendência) em hero_card — some se não houver
├─ busca (se o produto é de descoberta)
├─ seções com section_header + "Ver tudo": carrosséis/cartões com imagem
└─ destaques / convite
```
Cada seção é uma região assíncrona com estado compacto próprio. Ordem por urgência; não repete o que as abas já mostram.

## 7. Home operacional / painel

```
screen("Início")
├─ saudação + contexto (estabelecimento, data)
├─ indicadores 2×2 (metric_card) — só com dado real; período explícito
├─ ação rápida (grade de quick_action, 3–4)
└─ fila do dia (lista densa: hora · cliente · serviço · status_chip)
```
Denso, sem imagem decorativa, sem animação. Skeleton com a altura final de cada bloco.

## 8. Configurações / perfil

```
screen("Perfil")
├─ cabeçalho: avatar 56 + nome title_large + apoio apagado + chevron (editar)
├─ grouped_list("CONTA", [...]) · grouped_list("PREFERÊNCIAS", [switches]) · grouped_list("SOBRE", [...])
└─ grouped_list(destrutivo: "Sair", "Excluir conta" em error, sem chevron)
```
Switch muda na hora com feedback discreto; "Excluir conta" passa por `confirm_destructive`.

## 9. Tabela admin (web, desktop)

```
wide_screen (menu lateral) → cabeçalho: título headline + "?" de ajuda · subtítulo apagado | primária "+ Novo"
├─ indicadores (stat_card em grade de 3–4; só números reais)
├─ view_tabs (se a lista tem visões)
├─ barra de ferramentas: busca flexível + filtro (≈200) + atualizar
└─ data_table (components.md "Web") + pagination; criar/editar e detalhe em side_panel
```
Resumo só com números reais do contrato (senão some). Vazio inicial ("Cadastrar cliente") ≠ vazio de busca ("Nenhum cliente para “ana”" + "Limpar busca"); carregando com linhas skeleton na altura real. Formulário no painel: envio no rodapé do painel; erro geral em banner dentro do painel. Ação por linha que muda estado (bloquear, arquivar) passa por `confirm_destructive` e trava só aquela linha durante o envio.

## 10. Gates do app

`splash → (atualização obrigatória | manutenção) → onboarding (só no 1º acesso) → login → shell`. Onboarding: 3 páginas no máx., "Pular" no topo, pontos de progresso, CTA pílula. Login e demais telas de acesso em `auth_screen` (painel flutuante sobre véu da marca): logo, selo, título, 2 campos, CTA, link "Esqueci a senha"; erro de credencial em banner no topo do formulário, sem dizer qual campo errou.
