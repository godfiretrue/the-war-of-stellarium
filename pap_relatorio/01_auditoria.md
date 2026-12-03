# Auditoria do relatório PAP — Fase 1

Data: 2026-12-03

Fontes analisadas:
- `C:\Users\HP\Downloads\PAP_Francisco.pdf` (36 páginas; 28 páginas numeradas internamente)
- `C:\Users\HP\Downloads\DOC.ETPC.028-00 -Normas de elaboração de trabalho escritos.pdf` (28 páginas, das quais 20 numerically paginadas)
- Quatro comentários privados de Michael Teixeira (16:33–16:34) transmitidos pelo autor

Convenção de páginas: «PDF n» é a página física do ficheiro; «int. n» é o número impresso no rodapé (`Página | n`). A partir da Introdução, int. n = PDF n+8.

---

## 1. Síntese executiva

O orientador classificou o trabalho como **Bom** e elogiou a descrição técnica, o delineamento do âmbito e a preocupação com testes e equilíbrio. **Não pediu mais funcionalidades; pediu provas.** A lacuna central é que o relatório descreve uma arquitetura bem planeada mas não demonstra o que foi realmente implementado e validado.

Três achados estruturais confirmados diretamente no PDF:

1. A página da **Conclusão (PDF 36 / int. 28) está em branco** — só tem o título. É o ponto mais grave e foi explicitamente assinalado pelo orientador.
2. **Não existem Bibliografia nem Anexos**, obrigatórios pelas normas DOC.ETPC.028. A capa é uma captura do menu principal (imagem extraída e confirmada); não há nenhuma imagem de uma partida em curso.
3. O **cronograma (PDF 19 / int. 11)** é uma imagem que contradiz o resto do relatório: menciona «motor básico de decisão da IA (bots) em C#», «Testes de carga nos sistemas em C#» e «balanceamento das fações (Humanos, Elfos e Ratos)». O texto descreve GDScript e duas fações. Isto tem de ser corrigido antes de qualquer outra coisa.

---

## 2. Mapa dos comentários do orientador → critérios de aceitação

| # | Comentário (resumo) | Critério de aceitação | Estado no PDF | Onde agir |
|---|---|---|---|---|
| A1 | 2D e separação versão principal/expansões são decisões sensatas | Manter o âmbito e a distinção explícita | **Cumpre** — int. 19–20 | Manter; reforçar com evidência da Fase 1 |
| A2 | Arquitetura, turnos, worldgen, economia, combate, IA e JSON descritos nas pp. 19–26 | Descrição técnica completa | **Parcial** — int. 19–26 descreve bem, mas sem excertos de código nem prova de execução | Fase 2 (código + logs) e Fase 3 (incorporar) |
| A3 | 20 jogos, 9/11 vitórias, mas sem resultados detalhados nem scripts | Tabela por jogo (semente, vencedor, duração, turnos, condição de fim) + caminho do script | **Falta** — só a frase «45% / 55%» em int. 26 | Fase 2: `balance_sim.gd`; Fase 3: secção 12 + Anexo |
| A4 | Anteprojeto previa 2–3 fações, turnos, recrutamento, movimento, combate e bot; relatório altera quem controla quem, resolução e vitória | Esclarecer desvios com a equipa de acompanhamento | **Por decidir** — int. 19, 24 | Decisão do autor; rascunho de texto preparado por mim |
| A5 | Capa mostra menu; faltam imagens de partida e código em execução | Pelo menos 2–3 capturas de jogo real + 1 evidência de código a correr | **Falta** — confirmado pela imagem extraída da capa | Fase 2 |
| B1 | Explicar validação de ordens concorrentes, recursos insuficientes e movimentos incompatíveis | Prova no código e/ou saída de teste | **Falta** | Fase 2: `game_state.gd` (`queue_*`), `predict_check.gd` |
| B2 | «Nenhum módulo chama diretamente o outro» precisa de confirmação no código | Afirmação verdadeira ou reformulada | **Falso** — `TurnManager` chama `game.resolve_turn()`; HUD, MapView, BotController e menus obtêm `/root/Game` e `/root/TurnManager` e chamam `queue_move()` / `queue_recruit()` diretamente | Fase 3: reformular para «sinais para a interface; regras através de uma única API» |
| B3 | Demonstrar que a IA não usa informação escondida e respeita as mesmas restrições | Evidência de que o bot filtra nevoeiro e usa as mesmas funções de fila | **Parcial** — int. 24 afirma; código confirma o uso das mesmas `queue_*`, mas falta prova do filtro de nevoeiro | Fase 2 |
| B4 | Mapas acessíveis, capitais ligadas, reprodutibilidade com a mesma semente | Saída do sweep com sementes e resultados | **Parcial** — int. 22 afirma; `worldgen_sweep.gd` existe mas os resultados não estão no relatório | Fase 2: executar e tabelar |
| B5 | JSON não garante segurança; demonstrar recuperação e tratamento de ficheiros inválidos/incompatíveis | Evidência de carga válida, ficheiro corrompido e versão antiga | **Parcial** — int. 25 descreve ficheiro temporário + migração; `domination_check.gd` cobre v7→v8/v9 mas sem resultados visíveis | Fase 2 |
| B6 | 45/55 em 20 jogos é indicador inicial; apresentar registos, sementes, duração, condições; testar com humanos | Tabela completa + guião/resultado de playtest humano | **Falta** | Fase 2 + decisão do autor (playtest) |
| B7 | Não acrescentar diplomacia, heróis, 3.ª fação ou batalhas em tempo real | Expansões apenas como trabalho futuro | **Parcial** — int. 20 e 26 cumprem, mas o cronograma (int. 11) contradiz com «Ratos» | Corrigir cronograma |
| C1 | Concluir até junho; fev–abr lacunas, mai–jun testes/equilíbrio/UI/doc, julho defesa | Cronograma coerente com estes marcos | **Parcial** — cronograma tem marcos próprios e contradições (C#, Ratos) | Fase 3 |
| D1 | **Falta uma conclusão** | Conclusão com síntese, resposta às questões da Introdução, opinião pessoal e dificuldades | **Falta** — página em branco | Fase 3 (prioridade máxima) |
| D2 | Faltam evidências diretas do desenvolvimento e resultados verificáveis | Código, logs e imagens no documento ou anexos | **Falta** | Fases 2 e 3 |
| D3 | Maior rigor documental | Normas DOC.ETPC.028 aplicadas | **Falta** — ver secção 3 | Fase 3 |

---

## 3. Conformidade com DOC.ETPC.028

Estrutura obrigatória (Cap. I): Capa, Folha de rosto, Agradecimentos, Epígrafe, Índices, Introdução, Desenvolvimento, Conclusão, Bibliografia, Anexos.

| Elemento | Estado | Detalhe / correção |
|---|---|---|
| Capa | Presente (PDF 1) | Logótipo ETPC e logos de financiamento presentes (imagens extraídas). Ano «2023 / 2027» diverge da folha de rosto «2024/2027» — uniformizar. Imagem de capa é o menu; norma permite imagem criativa, mas o orientador pede imagens de jogo — acrescentar nas páginas de desenvolvimento/Anexos. |
| Folha de rosto | Presente (PDF 2) | **Falta identificação do autor** (nome, ano, turma, número) exigida pela norma — está só na capa. Adicionar. Sem imagens: OK. |
| Agradecimentos | **Em branco** (PDF 4) | Página criada mas sem texto. Escrever na 1.ª pessoa do singular ou remover a página (a norma diz «se forem incluídos»). Recomendo escrever. |
| Epígrafe | Presente (PDF 3) | Citação de Kojima com aspas; a norma diz «transcrita sem aspas» e à direita, na parte inferior. Ajustar. |
| Índice Geral | Presente (PDF 5–6) | Não indica os índices de figuras/tabelas nem Bibliografia/Anexos, que a norma exige no índice. «Conclusão 27» está errado: a Conclusão está na página int. 28. Corrigir índice automático no Word. |
| Índice de Figuras | Presente (PDF 7) | «Figura 8» aparece **duas vezes** (páginas 15 e 16). A numeração das figuras 9–14 no corpo está desfasada em +1 face às referências no texto (ex.: texto diz «Figura 10» mas a legenda diz «Figura 9»). Corrigir numeração sequencial. |
| Índice de Tabelas | Presente (PDF 8) | Lista 3 tabelas, mas as legendas «Tabela 1/2/3» não aparecem no texto extraído; confirmar e acrescentar legenda visível a cada tabela (norma: todos os objetos têm legenda). |
| Introdução | Presente (PDF 9–10 / int. 1–2) | PT e EN. A norma exige que as questões levantadas na Introdução tenham correspondência na Conclusão — impossível enquanto a Conclusão estiver vazia. Tom subestima o trabalho («demo básica», «o básico do básico»): alinhar com «versão principal jogável e validada». |
| Desenvolvimento | Presente (PDF 27–34 / int. 19–26) | ~8 páginas de 28 (29%); a norma sugere ~70%. Grande parte do espaço é dedica-se à instalação de ferramentas (int. 12–18). Acrescentar resultados/evidências e deslocar tutoriais de instalação para Anexo. |
| Conclusão | **Em branco** (PDF 36 / int. 28) | Escrever 1 página: síntese, resposta às questões, ligação às inspirações (Conquest of Elysium 5 / Total War: Warhammer 3), opinião pessoal, dificuldades. |
| Bibliografia | **Ausente** | Obrigatória na folha seguinte à Conclusão. Mínimo: Godot Engine, LimboAI, Azevedo (2009, citado nas normas), Kojima (epígrafe), os dois jogos de inspiração. Escolher **uma** norma (NP 405 ou APA), nunca misturar. |
| Anexos | **Ausentes** | Destino natural dos scripts de teste, logs das simulações, tabelas de sementes e capturas de jogo. Numerar e referenciar no corpo. |

Formatação (Cap. II) — a verificar no ficheiro Word original, não detetável na extração: margens 2,5 cm (sup./inf./dir.) e 3,5 cm (esq.); fonte 11 base, 13 títulos, 9 em tabelas/notas; espaçamento 1,5; alinhamento justificado; cada capítulo em nova página; paginação em romano antes da Introdução e arábica a partir dela (o PDF atual não mostra romanos no pré-texto); número de página no rodapé.

Images: as figuras 2 e 3 não têm «Fonte:» no corpo (o índice indica «Godot Engine (2026)»). Acrescentar a legenda completa.

---

## 4. Inventário de evidências (o que já existe no código)

Confirmado por inspeção do repositório e dos scripts:

- `scripts/tools/worldgen_sweep.gd` — varredura de 24 sementes em três dimensões (contrato em `specs/world-generation.md`).
- `scripts/tools/balance_sim.gd` — 60 jogos, sementes 41000–41059, mesmo código de decisão e resolução do jogo real.
- `scripts/tools/loader_check.gd`, `loader_continue_check.gd` — arranque real pelo menu (Novo Jogo / Continuar).
- `scripts/tools/predict_check.gd`, `preview_hud_check.gd`, `ambush_check.gd`, `doctrine_check.gd`, `domination_check.gd` — previsão de combate, painel, emboscadas, doutrinas, domínio e migração de saves.
- `scripts/core/game_state.gd` — `queue_move()` (linha ~502), `queue_recruit()` (~573), `resolve_turn()` (~782).
- `scripts/ai/bot_controller.gd` — usa `game.queue_recruit()` / `game.queue_move()` (linhas ~185, 228, 396, 478, 498), mesma API do jogador.
- `scripts/core/turn_manager.gd` — `game.resolve_turn()` na linha ~162.

Conclusão desta fase: **a maior parte da evidência já está implementada; falta executá-la, guardar a saída e incorporá-la no relatório.** A exceção é a afirmação B2, que é factualmente incorreta e tem de ser reescrita.

---

## 5. Plano de ação priorizado

**P0 — antes de qualquer redação**
1. Escrever a Conclusão (D1).
2. Corrigir o cronograma: C# → GDScript; Ratos fora da Fase 1; alinhar marcos com fev–abr / mai–jun / julho.
3. Reformular a afirmação «nenhum módulo chama diretamente o outro» (B2).
4. Decidir e escrever o esclarecimento dos desvios do anteprojeto (A4) — decisão do autor com a equipa de acompanhamento.

**P1 — evidências (Fase 2)**
5. Executar os checks headless e guardar logs legíveis (worldgen, balance, load/continue, save/migração, previsão, emboscada, doutrina).
6. Gerar tabela com 20 jogos do `balance_sim.gd`: semente, vencedor, duração, n.º de resoluções, condição de fim, falhas de ordens.
7. Capturas de uma partida real: mapa com províncias, HUD com ordens em fila, relatório de batalha, ecrã de fim de jogo.
8. Demonstrar tratamento de ficheiros inválidos/incompatíveis e recuperação de save.

**P2 — rigor documental (Fase 3)**
9. Bibliografia numa norma só; citações no corpo; legendas e fontes de figuras/tabelas; numeração sequencial; índices atualizados; folha de rosto com autor; epígrafe sem aspas; paginação romana/árabe.
10. Mover tutoriais de instalação para Anexo; acrescentar Anexos com scripts e resultados.
11. Registar o playtest humano (guião + resultados) — depende do autor.

**P3 — verificação (Fase 4)**
12. Checklist final, comentário a comentário.

---

## 6. Decisões que só o autor pode tomar

- **Desvios do anteprojeto** (A4): duas fações fixas em vez de 2–3 à escolha; Humanos jogador / Elfos bot; resolução simultânea e condição de domínio alteradas. Precisa de validação da equipa de acompanhamento. Posso redigir o parágrafo, mas não posso confirmar a decisão.
- **Playtest humano** (B6): o orientador pede explicitamente. Posso preparar um guião curto de 5–10 minutos; a execução é tua.
- **Formato de entrega final**: o orientador quer «evidências do código em execução». Se a entrega for em papel, as capturas têm de ser impressas em anexo; se for digital, podem ser figuras no PDF.
