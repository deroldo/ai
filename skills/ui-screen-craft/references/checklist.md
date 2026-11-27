# Checklist de entrega (portão de qualidade)

Responda cada item com sim ou "não se aplica, porque…". Qualquer "não" volta para a tela.

**Estrutura**
- [ ] Brief escrito: tarefa, ação primária única, dados reais, regiões assíncronas, escritas.
- [ ] Shell de tela padrão; nenhum scaffold/layout base montado à mão.
- [ ] Só componentes do kit; padrão repetido 2+ vezes virou componente.

**Visual**
- [ ] Nenhuma cor, tamanho, espaço ou raio literal na tela; tudo por token.
- [ ] Raio pelo papel (`control`, `card`, `panel`; pílula só em chip/nav); nenhum valor fora da escala.
- [ ] Identidade aplicada: cor de ação derivada com contraste, neutros tingidos, par de fontes (ou fallback declarado).
- [ ] No máximo uma superfície invertida por vista (menu lateral, herói ou barra flutuante).
- [ ] Uma ação primária sólida por vista; secundárias outline/ghost.
- [ ] Cor por tinta; sólido só no CTA, nav e snackbar.
- [ ] Hierarquia por peso e cor; apoio em `on_surface_variant`; dinheiro w800 à direita.
- [ ] Espaçamento só da escala; gutter 16, seções 24, 32 antes do envio.
- [ ] Cartão só onde agrupa; nada de borda + sombra + cartão em tudo.

**Estados e dados**
- [ ] Cada região assíncrona tem skeleton (no formato), erro com retry local, vazio (inicial ≠ filtrado) e conteúdo.
- [ ] Erro nunca exibido como vazio/zero.
- [ ] Nenhum número, métrica, contagem ou metadado inventado; bloco sem dado some.
- [ ] Regra de negócio (preço, disponibilidade, validação final) vem do servidor.

**Interação e feedback**
- [ ] Botão de envio com loading, desabilitado durante a requisição, sem duplo envio.
- [ ] Toda escrita tem feedback de sucesso (particípio) e de erro (por campo quando o servidor diz qual).
- [ ] Ação destrutiva com confirmação que repete o verbo.
- [ ] Seleção com borda + ícone, não só cor; status com texto + ícone + "?".
- [ ] Todo controle visível funciona ou está desabilitado; nada simula sucesso.

**Acessibilidade e robustez**
- [ ] Alvos ≥ 48 em toque (40 só em linha densa/desktop com ponteiro); botão só de ícone com rótulo/tooltip.
- [ ] Web: foco visível, ordem de Tab, Esc fecha, foco volta a quem abriu, tamanhos em `rem`.
- [ ] Contraste do texto também sobre a tinta de 12% (chips, banners).
- [ ] Contraste ≥ 4.5:1 em texto (≥ 3:1 em ícone/borda de controle).
- [ ] Texto longo: máx. de linhas + reticências; sem largura fixa em texto; nome longo e texto grande testados.
- [ ] Barra fixa e teclado não cobrem conteúdo nem o campo em foco.
- [ ] Textos seguem `ux-writing.md`.
