# Evidências de execução — Fase 2 (máquina B)

**Data:** 2026-12-03 · **Fonte de verdade:** `pap_relatorio/HANDOFF_FASE2.md`
**Projeto:** `C:\Users\ETPC-Aluno\Documents\the-war-of-stellarium`
**Motor:** Godot 4.7.2-stable (`4.7.2.stable.official.ed1daf0bf`), GDScript, LimboAI 4.4.2 (MCP `godot-ai`)
**Pasta desta fase:** `pap_relatorio/02_evidencias/` (logs em `logs/`, capturas em `capturas/`)

Este ficheiro fecha a lacuna assinalada pelo orientador: **resultados verificáveis dos testes** e **evidências diretas do desenvolvimento**. Não altera regras do jogo; apenas executa, regista e documenta.

---

## 1. Método

- Os checks headless foram executados com `godot --headless --path . --script res://scripts/tools/<nome>.gd`, com saída redirecionada via `2>&1 | Out-File -Encoding utf8` (o operador `*>` grava UTF-16).
- As capturas foram obtidas numa **partida real** arrancada pelo menu principal (`MainMenu` → painel Novo Jogo → semente 24680, mundo 1×, dificuldade Normal) através da sessão Godot ligada por MCP.
- Antes de cada captura o viewport foi fixado em `content_scale_size = Vector2i(1152, 648)` e `content_scale_aspect = 1` (KEEP), conforme `AI_CONTEXT.md`; as imagens têm exatamente **1152×648 px**.
- Gravação: `get_viewport().get_texture().get_image().save_png("res://pap_relatorio/02_evidencias/capturas/<nome>.png")`. O método `editor_screenshot(source="game", save_to=...)` não grava ficheiro nesta configuração, pelo que se seguiu a nota técnica do handoff.
- As ordens e os turnos foram sempre submetidos pela **API pública do jogo** (`Game.queue_recruit`, `Game.queue_move`, `TurnManager.end_player_turn`), a mesma que o bot e o HUD utilizam. A navegação de pré-visualização usou os métodos reais do HUD (`_select`, `_on_march_pressed`, `_on_map_hover`, `_handle_march_click`).

---

## 2. Checks headless — resultados

Todos os doze checks terminaram com `exit 0`. Cada linha aponta para o log integral correspondente.

| Check | Comando (`scripts/tools/`) | Resultado | Log |
|---|---|---|---|
| Geração do mundo | `worldgen_sweep.gd` | **OK** — 24 sementes × 3 escalas; rios 32–61, cidades 10–38, picos 240, Terras Altas 384; distribuição: Planície 1570, Montanha 561, Floresta 1052, Costa 81, Terras Altas 384 | `logs/worldgen_sweep.log` |
| Equilíbrio 20 jogos | `balance_sim.gd -- 20` | **OK** — 9/11 (45%/55%), 20 terminados, 87,3 turnos médios, 0 falhas de fila | `logs/balance_sim_20.log` |
| Equilíbrio 60 jogos | `balance_sim.gd` | **OK** — 28/32 (47%/53%), 60 terminados, 90,1 turnos médios, 0 falhas de fila | `logs/balance_sim_60.log` |
| Previsão de combate | `predict_check.gd` | **OK** — baixas esperadas 8/4, intervalo 7..8, 100 lançamentos dentro do intervalo | `logs/predict_check.log` |
| Emboscada | `ambush_check.gd` | **OK** — escondida do inimigo, bónus aplicado, marcha consumiu a emboscada | `logs/ambush_check.log` |
| Doutrina do bot | `doctrine_check.gd` | **OK** — perfis em cache, papéis distintos, emboscada e reserva invariantes | `logs/doctrine_check.log` |
| Vitória dinâmica e saves | `domination_check.gd` | **OK** — sequência de domínio, vitória, ida e volta v9 e migração v8 | `logs/domination_check.log` |
| Arranque Novo Jogo | `loader_check.gd` | **OK** — 84 províncias, cena do mapa pronta | `logs/loader_check.log` |
| Continuar partida | `loader_continue_check.gd` | **OK** — turno 3, estoques, dificuldade e mapa restaurados | `logs/loader_continue_check.log` |
| Painel de pré-visualização | `preview_hud_check.gd` | **OK** — painel mostrado, atualizado e limpo | `logs/preview_hud_check.log` |
| Gráficos e painel de definições | `graphics_check.gd` | **OK** — 3 predefinições, retradução e reentrância sem erros; executado **sem `--headless`**, com `--resolution 800x450` | `logs/graphics_check.log` |
| Árvore de comportamento | `bot_tree_check.gd` | **OK** — recurso `.tres` corresponde à árvore canónica | `logs/bot_tree_check.log` |

Nota: `ambush_check.gd` e `balance_sim.gd` foram instrumentados/corrigidos antes desta fase (ver handoff, §"Correções já feitas"); não foram alterados aqui.

---

## 3. Resultados de equilíbrio (semente por semente)

Fonte: `logs/balance_sim_20.log` — 20 jogos, sementes 41000..41019, mundo 2×, limite 800 turnos.

| semente | vencedor | turnos | ms | condição |
|---|---|---:|---:|---|
| 41000 | Humans | 38 | 2217 | domination |
| 41001 | Elves | 47 | 3844 | domination |
| 41002 | Humans | 22 | 1834 | domination |
| 41003 | Humans | 57 | 2545 | domination |
| 41004 | Elves | 157 | 11798 | stalemate |
| 41005 | Humans | 157 | 5323 | stalemate |
| 41006 | Elves | 28 | 2310 | domination |
| 41007 | Elves | 30 | 2183 | domination |
| 41008 | Humans | 203 | 6912 | stalemate |
| 41009 | Elves | 156 | 5560 | stalemate |
| 41010 | Elves | 158 | 14881 | stalemate |
| 41011 | Elves | 158 | 5306 | stalemate |
| 41012 | Humans | 42 | 2512 | domination |
| 41013 | Elves | 16 | 1334 | domination |
| 41014 | Elves | 28 | 1676 | domination |
| 41015 | Elves | 157 | 4830 | stalemate |
| 41016 | Humans | 23 | 1479 | domination |
| 41017 | Elves | 27 | 1722 | domination |
| 41018 | Humans | 157 | 8453 | stalemate |
| 41019 | Humans | 84 | 3817 | domination |

**Total:** Humans 9 (45%), Elves 11 (55%), neutros 0; 20 terminados, 0 por terminar, média 87,3 turnos, 0 falhas de fila.
Janela alargada (`logs/balance_sim_60.log`): 60 jogos, sementes 41000..41059, Humans 28 (47%), Elves 32 (53%), 60 terminados, média 90,1 turnos, 0 falhas de fila; último jogo (41059) Humans por domínio em 149 turnos.

---

## 4. Capturas de uma partida real

Todas em `pap_relatorio/02_evidencias/capturas/`, 1152×648 px.

| Ficheiro | O que mostra | Como foi obtido |
|---|---|---|
| `partida_mapa.png` | Mapa e HUD de campanha no turno 1 com **duas ordens em fila**: `+1 Espadachim` (recrutar em Aldermere) e `Stonewatch → Eldervale` (2 tropas). Setas e distintivos no mapa, cartão "Ordens em fila" aberto, dock de província, barra superior com recursos/turno/dificuldade. | Partida iniciada pelo menu com semente 24680; ordens submetidas por `Game.queue_recruit()` e `Game.queue_move()`; o HUD reagiu ao sinal `orders_changed` e expandiu o cartão automaticamente. |
| `previsao_batalha.png` | Painel "Previsão — Oakhaven": poder **25 contra 35 (ataque 42%)**, baixas previstas **3 tuas / 3 inimigas**, intervalo **2–3** e aviso de que o resultado varia com a sorte; modo marcha com vizinhos realçados e SpinBox de tropas. | Turno 6: seleção de Stonereach via `_select()`, marcha iniciada por `_on_march_pressed()`, hover em Oakhaven via `_on_map_hover()`. Névoa respeitada: o cálculo só aparece porque a guarnição defensora é visível. |
| `relatorio_batalha.png` | Cartão "Batalhas do turno (1)": "Batalha em campo aberto em Iron Pass", Humanos atacaram Neutro, território capturado; foco de câmara na província disputada. | Turno 3: ataque real submetido por `_handle_march_click("iron_pass")` e resolvido por `TurnManager.end_player_turn()`; o HUD recebeu `resolution_finished` e abriu o relatório. |
| `fim_de_jogo.png` | Ecrã real de **Derrota** — "Elfos venceu a guerra por Stellarium.", botão "Novo jogo", turno 10, fase "Fim", mapa e HUD esbatidos ao fundo. | Avanço de **10 turnos reais** pela API (`TurnManager.end_player_turn()` repetido com o jogador sem ordens); o bot planeou e a resolução correu normalmente até `game_over` e `game_finished`. |

Estas imagens respondem diretamente ao comentário A5 do orientador (faltavam imagens de uma partida em curso; a capa do PDF só mostrava o menu). O `partida_mapa.png` cobre A3/A5/B1, o `previsao_batalha.png` cobre B1/B3, o `relatorio_batalha.png` cobre A5/D2 e o `fim_de_jogo.png` cobre A5/B6/D2.

---

## 5. Passa / falha — registo exato

### Passou

1. **Doze checks headless**, todos com `exit 0` e saída guardada (secção 2).
2. **Dois conjuntos de equilíbrio** (20 e 60 jogos), todos terminados, sem falhas de fila (secção 3).
3. **Partida real arrancada pelo menu**, com semente fixa e dificuldade Normal; mapa, HUD, ordens, pré-visualização, relatório e ecrã de fim todos observados em execução.
4. **Quatro capturas** gravadas com sucesso (`save_png` devolveu `0`), dimensions 1152×648.
5. **Simetria de regras observada**: as ordens do jogador usaram `Game.queue_*`, a mesma API que `BotController` usa; o bot reagiu a `turn_started` e chamou `finish_bot_planning()` sem intervenção externa.

### Falhou / problemas encontrados e resolvidos

1. **Três interrupções do depurador por erro de sintaxe em `game_eval`** (não do projeto): (a) mistura de tabulações e espaços na indentação do código avaliado; (b) `Viewport.CONTENT_SCALE_ASPECT_KEEP` não existe nesta versão — usar o valor inteiro `1`; (c) `Balance.BOT_FACTION` não existe — usar `Balance.Faction.ELVES`. Cada erro deixou o jogo preso num *break* do depurador; resolvido parando e relançando a partida e corrigindo o código avaliado. Nenhum ficheiro do projeto foi alterado por estes erros.
2. **`EVAL_GAME_NOT_READY` intermitente**: o loop do jogo fica parado quando a janela perde foco; resolvido enviando uma tecida (Shift) antes de cada avaliação e repetindo a chamada.
3. **Relatório de batalha com poder 0 vs 0** (achado de código, não corrigido — está em `scripts/core/`, fora do âmbito desta fase): `_resolve_destination()` cria um `ProvinceData.new()` para o combate sem copiar `is_city`/`is_fortress`; esse província temporária é considerada ermo (`is_wildland() == true`) e `defence_troops()` devolve 0, pelo que `CombatResolver` toma sempre o ramo "undefended". Verificação direta: província temporária com 5 tropas e 2 milícia → `defence_troops() == 0`; cidade real `iron_pass` → `defence_troops() == 6`. Consequência: as baixas e poderes mostrados no relatório são 0 mesmo quando há guarnição defensora. O `predict_check.gd` usa a província real e por isso a pré-visualização mostra números corretos. **Recomendação:** copiar `is_city`, `is_fortress` (e `territory_type`) para a província temporária em `_resolve_destination()` e re-medir com `balance_sim.gd`; não alterado aqui por estar fora da Fase 2.
4. **Tentativa de cenário preparado para obter poderes não nulos** (colocar guarnição élfica em Iron Pass e desativar `auto_play` do bot) foi executada em sessão separada, mas confirmou o achado 3; **não foi usada como evidência** e não alterou ficheiros. As capturas entregues vêm de jogo natural.

### Fora do âmbito desta fase

- Não foram escritos `01_auditoria.md`, `03_relatorio_revisado/`, `.operator/`, nem qualquer ficheiro em `scripts/core/`, `scripts/data/`, `scripts/ai/`, `scripts/map/` ou `scripts/ui/`.
- Não foi executado playtest humano (B6); apenas a simulação automática e a partida conduzida por MCP.
- Os checks `worldgen_sweep.gd`, `balance_sim_20.log` e `balance_sim_60.log` foram **verificados** a partir dos logs existentes; não foram re-executados nesta fase porque o handoff os declara concluídos.

---

## Anexo — comandos de verificação

```bash
godot --headless --path . --script res://scripts/tools/worldgen_sweep.gd
godot --headless --path . --script res://scripts/tools/balance_sim.gd -- 20
godot --headless --path . --script res://scripts/tools/balance_sim.gd
godot --headless --path . --script res://scripts/tools/predict_check.gd
godot --headless --path . --script res://scripts/tools/ambush_check.gd
godot --headless --path . --script res://scripts/tools/doctrine_check.gd
godot --headless --path . --script res://scripts/tools/domination_check.gd
godot --headless --path . --script res://scripts/tools/loader_check.gd
godot --headless --path . --script res://scripts/tools/loader_continue_check.gd
godot --headless --path . --script res://scripts/tools/preview_hud_check.gd
godot --headless --path . --script res://scripts/tools/graphics_check.gd --resolution 800x450
godot --headless --path . --script res://scripts/tools/bot_tree_check.gd
```

Sequência MCP usada para as capturas: `editor_state` → `project_run(mode="main")` → `game_eval` (menu Novo Jogo, semente 24680) → `game_eval` (ordens via `Game.queue_*`) → captura → `game_eval` (pré-visualização) → captura → `game_eval` (`TurnManager.end_player_turn()`) → captura → `game_eval` (ciclo de turnos até `game_over`) → captura.
