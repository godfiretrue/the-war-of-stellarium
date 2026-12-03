# Anexos e Índice Geral corrigido

---

## Índice Geral — estrutura a gerar no Word

1. Introdução
2. Planeamento
3. Desenvolvimento
4. Conclusão
5. Bibliografia
6. Anexos
   - Anexo A — Scripts de verificação headless
   - Anexo B — Resultados dos testes headless
   - Anexo C — Tabelas de sementes e equilíbrio
   - Anexo D — Capturas de uma partida real
   - Anexo E — Tutoriais de instalação
   - Anexo F — Guião de playtest humano
7. Índice de Figuras
8. Índice de Tabelas

Gerar automaticamente a partir dos estilos de título e atualizar em último lugar. Os índices de figuras e tabelas começam em nova página e aparecem também no índice geral.

---

## Proposta de anexos

Cada anexo vai numa folha independente, com número e título no início, paginação contínua e referência no corpo do relatório.

### Anexo A — Scripts de verificação headless

| Script | O que verifica | Comando |
|---|---|---|
| `worldgen_sweep.gd` | 24 sementes em 1x, 1.5x e 2x; âncoras, conectividade, polígonos, rios, milícia nos ermos | `godot --headless --path . --script res://scripts/tools/worldgen_sweep.gd` |
| `balance_sim.gd` | Partidas bot contra bot, vencedor, duração, condição de fim e falhas de fila | `godot --headless --path . --script res://scripts/tools/balance_sim.gd -- 20` |
| `loader_check.gd` | Arranque real pelo menu principal — Novo Jogo | `godot --headless --path . --script res://scripts/tools/loader_check.gd` |
| `loader_continue_check.gd` | Arranque real pelo menu principal — Continuar (com cópia de segurança do save) | `godot --headless --path . --script res://scripts/tools/loader_continue_check.gd` |
| `predict_check.gd` | Invariantes da previsão de combate | `godot --headless --path . --script res://scripts/tools/predict_check.gd` |
| `preview_hud_check.gd` | Painel de previsão através de um fluxo real de Novo Jogo | `godot --headless --path . --script res://scripts/tools/preview_hud_check.gd` |
| `ambush_check.gd` | Multiplicadores de emboscada na defesa e nas baixas do atacante | `godot --headless --path . --script res://scripts/tools/ambush_check.gd` |
| `doctrine_check.gd` | Perfis de facção, vieses de recrutamento e invariantes de reserva/emboscada | `godot --headless --path . --script res://scripts/tools/doctrine_check.gd` |
| `domination_check.gd` | Sequência de domínio, vitória por domínio e migração de saves | `godot --headless --path . --script res://scripts/tools/domination_check.gd` |
| `bot_tree_check.gd` | Estrutura da árvore de comportamento do adversário | `godot --headless --path . --script res://scripts/tools/bot_tree_check.gd` |
| `graphics_check.gd` | Renderização real (executar sem `--headless`, com `--resolution 800x450`) | `godot --path . --resolution 800x450 --script res://scripts/tools/graphics_check.gd` |

**Tabela A1 — Inventário dos scripts de verificação.** Fonte: Autor.

Nota: no ambiente de desenvolvimento o executável usado foi `Godot_v4.7.2-stable_win64_console.exe`; o comando `godot` no quadro representa esse executável.

### Anexo B — Resultados dos testes headless

Inserir as saídas completas dos logs produzidos na Fase 2, em `pap_relatorio/02_evidencias/logs/`. Resultado global: todos os checks terminaram com código de saída 0. `graphics_check.gd` falhou na primeira execução em modo headless porque exige um renderer real; a reexecução sem `--headless` terminou com código 0. `ambush_check.gd` falhou na primeira execução por defeito do teste — as províncias criadas não tinham `is_city = true`, pelo que o resolvedor devolveu o ramo «sem defesa» antes de aplicar o multiplicador; após a correção, terminou com código 0. A regra de emboscada não foi alterada.

**Tabela B1 — Resultado global dos checks.** Fonte: Autor, a partir dos logs da Fase 2.

### Anexo C — Tabelas de sementes e equilíbrio

Transcrever a tabela de 20 jogos que já está na Secção 12 do corpo (Fase 3, `02_correcoes_estruturais.md`) e acrescentar o resumo dos 60 jogos: 28 Humanos (47%), 32 Elfos (53%), 90,1 turnos em média, 60 terminados, 0 falhas de fila.

**Tabela C1 — Resultados da amostra de 20 sementes.** Fonte: Autor, a partir de `balance_sim_20.log`.

**Tabela C2 — Resultados da amostra de 60 sementes.** Fonte: Autor, a partir de `balance_sim_60.log`.

### Anexo D — Capturas de uma partida real

Anexar 2 a 4 imagens produzidas na Fase 2:

- mapa e HUD com ordens em fila;
- pré-visualização de batalha;
- relatório de batalha;
- ecrã de fim de jogo.

Cada figura com número, título e `Fonte: Autor`. Legenda de exemplo:

> **Figura D1 — Mapa de campanha com ordens de marcha em fila.** Fonte: Autor.

### Anexo E — Tutoriais de instalação

Mover para aqui os tutoriais de instalação do Godot, GitHub Desktop e LimboAI que atualmente ocupam int. 12–18 do Planeamento. Numerar como Figuras E1, E2, E3 e indicar a fonte de cada uma (Godot Engine, GitHub, LimboAI ou Autor).

### Anexo F — Guião de playtest humano

Ver `05_guião_playtest.md`. O guião ainda não foi executado: quando o for, juntar a folha de resultados preenchida.

---

## Avisos antes da entrega

- Os anexos aparecem no índice e são referenciados no corpo; a paginação continua a do texto principal.
- As capturas do Anexo D dependem da Fase 2. Se ainda não existirem, não inventar legendas.
- Os marcadores `[confirmar]` e `[a indicar]` devem desaparecer do PDF final.
