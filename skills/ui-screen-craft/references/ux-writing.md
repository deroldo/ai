# Contrato de textos

UI em pt-BR; identificadores de código em inglês. Moeda e data formatadas no locale (de preferência já pelo servidor).

| Situação | Forma | Exemplo |
|---|---|---|
| Sucesso de escrita | Particípio, sem exclamação, diz o que mudou | "Agendamento cancelado", "Perfil salvo" |
| Em andamento (botão) | Gerúndio + reticências | "Salvando…", "Confirmando…" |
| Título de tela | Substantivo curto, sem "Tela de" | "Meus agendamentos" |
| Botão | Verbo + objeto | "Confirmar agendamento", não "OK"/"Enviar" |
| Vazio inicial | O que é + próxima ação | "Você ainda não tem agendamentos." + "Agendar horário" |
| Vazio filtrado | O filtro/busca é a causa | "Nenhum resultado para \"ana\"." + "Limpar busca" |
| Vazio de aba de visão | Diz o que mora ali, sem "limpar" | "Nenhuma reserva anterior." / "As concluídas e canceladas ficam aqui." |
| Erro de validação do servidor | Banner curto + mensagem em cada campo | "Revise os campos destacados." |
| Erro de rede | Neutro, diz o que fazer | "Sem conexão. Confira a internet e tente de novo." |
| Erro genérico | Sem culpar, sem código | "Não foi possível carregar. Tente de novo." |
| Erro de campo | Diz como corrigir | "Informe um CPF com 11 dígitos" |
| Sem permissão | O que falta | "Você não tem acesso a esta área." |
| Confirmação destrutiva | Título = ação?; texto = consequência; botão repete o verbo; cancelar = "Voltar" | "Cancelar agendamento?" / "O horário fica livre para outra pessoa." / "Cancelar agendamento" |
| Status | Palavra de estado + explicação no "?" | "Aguardando resposta" → "O estabelecimento ainda não respondeu." |
| Rótulo opcional | "(opcional)" no rótulo | "E-mail (opcional)" |
| Cabeçalho de coluna | Substantivo curto, sem verbo | "Última visita", "Status" |
| Placeholder de busca | Diz o que dá para buscar | "Buscar por nome ou telefone" |
| Paginação | Só o que é real | "Página 2" ou "21–40 de 134" (total do servidor) |

Campo de dado de outra pessoa (operador cadastrando cliente): `autocomplete=off`/sem autofill. Tom: neutro e direto, sem gíria, sem culpar a pessoa, sem cobrança. Recusado/cancelado é fato, não erro. Frases curtas; uma ideia por frase.
