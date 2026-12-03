# Fase 4 — checklist final comentário a comentário

Este ficheiro serve para abrir o PDF entregue ao orientador e verificar, ponto por ponto, se cada pedido foi respondido. Não é para colar no relatório. Os blocos de texto a inserir estão nos ficheiros `01` a `05` desta pasta; as provas estão em `pap_relatorio/02_evidencias/`.

Legenda de estado: **Respondido** = bloco pronto a copiar; **Pendente do autor** = depende de informação ou decisão que só o autor pode dar; **Limitado** = resposta honesta com restrição explícita.

---

## 1. Comentário: projeto adequado ao curso, descrição técnica completa, escolha 2D, separação versão principal/expansões, duas fações coerentes

| Exigência do orientador | Onde foi tratada | Estado |
|---|---|---|
| Manter descrição técnica da fase atual | Desenvolvimento existente + `docs/RELATORIO_TECNICO.md` como base estrutural | Respondido |
| Justificar jogo 2D e separar versão principal de expansões | `02_correcoes_estruturais.md`, bloco 7 e `01_conclusao.md` | Respondido |
| Explicar por que duas fações, e não três | `02_correcoes_estruturais.md`, bloco 3 | **Pendente do autor**: validar com a equipa de acompanhamento os desvios do anteprojeto |
| Não acrescentar diplomacy, heróis, terceira fação ou batalhas em tempo real | `01_conclusao.md` e `02_correcoes_estruturais.md`, bloco 1 | Respondido |
| Evidências de código em execução e de uma partida, não só o menu | `04_anexos_e_indice.md`, Anexos A–D; quatro PNGs em `02_evidencias/capturas/` | Respondido |

---

## 2. Comentário: arquitetura modular e resolução simultânea só são boas se implementadas

| Exigência do orientador | Onde foi tratada | Estado |
|---|---|---|
| Mostrar que a resolução simultânea existe | `01_conclusao.md`, 2.º parágrafo; `02_correcoes_estruturais.md`, bloco 2 | Respondido |
| Explicar validação de ordens concorrentes, recursos insuficientes e movimentos incompatíveis | `02_correcoes_estruturais.md`, Secção 12, 2.º parágrafo: `queue_move()` e `queue_recruit()` com as recusas reais | Respondido |
| Corrigir a frase «Nenhum módulo chama diretamente o outro» | `02_correcoes_estruturais.md`, bloco 2, com substituição exata | Respondido |
| Demonstrar que a IA usa a mesma API e não informação escondida | `02_correcoes_estruturais.md`, Secção 12; `bot_controller.gd` usa `queue_*`, `visible_troops()` e `visible_defense_power()` (linhas 420, 422, 510, 522); `doctrine_check.gd` | Respondido |
| Mapas acessíveis, capitais ligadas e resultados reproduzíveis pela semente | `02_correcoes_estruturais.md`, Secção 12; `worldgen_sweep.gd` (24 sementes × 3 escalas) | Respondido |
| Gravação por ficheiro temporário não garante segurança: demonstrar recuperação e ficheiros inválidos/incompatíveis | `domination_check.gd`, round-trip v8 e migração v7; `loader_continue_check.gd` (Continuar no turno 3); Anexo B | Respondido |
| 45%/55% em 20 jogos é indicador inicial: apresentar registos, sementes, duração, condições | `02_correcoes_estruturais.md`, Secção 12, tabela de 20 linhas; Anexo C; `balance_sim_20.log` | Respondido |
| Testar também com jogadores humanos | `05_guião_playtest.md` | **Pendente do autor**: guião pronto, execução não feita |
| Resistir a diplomacia, heróis, terceira fação e batalhas em tempo real até a versão principal ser demonstrada | `01_conclusao.md`, último parágrafo | Respondido |

---

## 3. Comentário: plano Fevereiro–Junho e Julho de defesa; não contar com todo o estágio

| Exigência do orientador | Onde foi tratada | Estado |
|---|---|---|
| Cronograma coerente com GDScript e duas fações | `02_correcoes_estruturais.md`, bloco 1: quadro Out.2026–Jul.2027, sem C# e sem Ratos na Fase 1 | Respondido |
| Fechar lacunas e estabilizar regras/IA em Fev–Abr | Bloco 1 | Respondido |
| Testes, equilíbrio, interface, documentação e versão final em Mai–Jun | Bloco 1 | Respondido |
| Julho reservado para defesa | Bloco 1: manter «Apresentação Pública da PAP» em julho de 2027 | **Pendente do autor**: confirmar meses exatos com a equipa de acompanhamento |

---

## 4. Comentário: classificação Bom; faltam evidências diretas, resultados verificáveis, conclusão e rigor documental

| Exigência do orientador | Onde foi tratada | Estado |
|---|---|---|
| Conclusão escrita com síntese, resultados, opinião, dificuldades e ligação à literatura | `01_conclusao.md` | Respondido |
| Resultados verificáveis com números e scripts | Anexos A–C; 12 checks com `exit 0`; logs em `02_evidencias/logs/` | Respondido |
| Estrutura DOC.ETPC.028 completa | `02_correcoes_estruturais.md`, blocos 4–10; `03_bibliografia.md`; `04_anexos_e_indice.md` | Respondido |
| Uma única norma bibliográfica | `03_bibliografia.md`, apenas NP 405 | Respondido |
| Capa com imagem de partida, não só menu | `04_anexos_e_indice.md`, Anexo D, Figuras D1–D4 | Respondido — a capa pode manter o menu; a partida aparece nos anexos |
| Explicar decisões de programação na defesa | `01_conclusao.md` e bloco 2 | Respondido |

---

## Limitação conhecida (decisão do autor: documentar, não corrigir)

Em `scripts/core/game_state.gd`, `_resolve_destination()` cria uma província temporária para o combate e não copia `is_city`, `is_fortress` nem `territory_type`. O resolvedor calcula defesa zero e o cartão de batalha pode mostrar poder 0 contra 0, embora a pré-visualização, que usa a província real, esteja correta. O comportamento já existia antes da Fase 2 e foi mantido para não invalidar as medições.

Está registado em:

- `01_conclusao.md`, penúltimo parágrafo;
- `02_correcoes_estruturais.md`, Secção 12, nota «Limitação conhecida»;
- `04_anexos_e_indice.md`, Anexo B;
- `pap_relatorio/02_evidencias/evidencias.md` (achado da máquina B).

Se o autor mudar de ideias, a correção exige repetir `balance_sim` (20 e 60), os checks e as capturas com as mesmas sementes antes de atualizar qualquer número deste relatório.

---

## Verificações finais antes de exportar o PDF

- [ ] Substituir a Conclusão em branco pelo bloco de `01_conclusao.md`.
- [ ] Aplicar os 12 blocos de `02_correcoes_estruturais.md`, pela ordem indicada.
- [ ] Inserir Bibliografia em NP 405 na folha seguinte à Conclusão.
- [ ] Criar os Anexos A–F, cada um em folha independente e referenciado no corpo.
- [ ] Copiar as quatro capturas de `02_evidencias/capturas/` para o Anexo D com as legendas D1–D4.
- [ ] Gerar Índice Geral, Índice de Figuras e Índice de Tabelas depois da paginação final.
- [ ] Corrigir a Figura 8 duplicada e a numeração seguinte; acrescentar «Fonte:» às Figuras 2 e 3.
- [ ] Acrescentar legendas «Tabela 1/2/3» visíveis no corpo.
- [ ] Preencher folha de rosto e uniformizar o ano da capa.
- [ ] Epígrafe sem aspas, à direita e em baixo; Agradecimentos em 1.ª pessoa do singular.
- [ ] Confirmar que a Introdução não usa «demo básica» / «o básico do básico».
- [ ] Formatação: A4, margens 2,5/2,5/2,5/3,5 cm, fonte 11/13/9, espaçamento 1,5, justificado, capítulos em nova página, romano/árabe.
- [ ] Nenhum marcador `[confirmar]`, `[a indicar]` ou nota de rascunho no PDF final.
- [ ] Números finais conferidos com `balance_sim_20.log` e `balance_sim_60.log`: 9/11 e 28/32 — não usar o 52/48 de `docs/RELATORIO_TECNICO.md`.
- [ ] Playtest humano executado, ou, se não for possível antes da entrega, explicado como trabalho futuro sem fingir que foi feito.
