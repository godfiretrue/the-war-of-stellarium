# Handoff — Fase 2 (evidências de execução)

Owner: **máquina B**. Este ficheiro é a fonte de verdade para a Fase 2.
A máquina A está a fazer a Fase 3 em `pap_relatorio/03_relatorio_revisado/` — não editar essa pasta.

## O que fazer

1. Confirmar o estado da editor/sessão Godot (`editor_state` via MCP `godot-ai`).
2. Iniciar uma partida real e obter **2 a 4 capturas**:
   - mapa/HUD com ordens em fila;
   - pré-visualização de batalha;
   - relatório de batalha;
   - ecrã de fim (domínio/estagnação).
3. Guardar as capturas em `pap_relatorio/02_evidencias/capturas/`.
4. Escrever `pap_relatorio/02_evidencias/evidencias.md`.
5. Reportar exatamente o que passou/falhou. Se algo bloquear, diagnosticar, repetir e só então pedir ajuda.

## Ficheiros que pertencem a esta fase (só mexer aqui)

- `pap_relatorio/02_evidencias/` — logs já existem; criar `capturas/` e `evidencias.md`.
- `scripts/tools/ambush_check.gd` e `scripts/tools/balance_sim.gd` — já foram corrigidos/instrumentados neste commit; **não alterar sem necessidade**.

## Não mexer

- `pap_relatorio/01_auditoria.md`
- `pap_relatorio/03_relatorio_revisado/`
- `.operator/` (está ignorado pelo git; é memória privada da máquina A)
- regras do jogo em `scripts/core/`, `scripts/data/`, `scripts/ai/`, `scripts/map/`, `scripts/ui/`

## Ambiente

- Godot: `C:\Users\HP\Documents\Godot_v4.6.1-stable_win64.exe\Godot_v4.7.2-stable_win64_console.exe`
- `--version` → `4.7.2.stable.official.ed1daf0bf`. `godot` não está no PATH.
- Para gravar logs em UTF-8: `2>&1 | Out-File -Encoding utf8 <ficheiro>`. (`*>` gravou UTF-16 e exigiu conversão.)

## Checks já executados (todos os logs em `02_evidencias/logs/`)

| check | resultado |
|---|---|
| `worldgen_sweep.gd` | exit 0 |
| `predict_check.gd` | exit 0 |
| `ambush_check.gd` | exit 0 **após correção** (ver abaixo) |
| `doctrine_check.gd` | exit 0 |
| `domination_check.gd` | exit 0 |
| `loader_check.gd` | exit 0 |
| `loader_continue_check.gd` | exit 0 |
| `preview_hud_check.gd` | exit 0 |
| `graphics_check.gd` | exit 0 **sem `--headless`**, com `--resolution 800x450` |
| `bot_tree_check.gd` | exit 0 |

## Correções já feitas

- `ambush_check.gd`: `ProvinceData.new()` cria províncias com `is_city=false` e `is_fortress=false` → `is_wildland()==true`, `defence_troops()==0` e `CombatResolver._calculate()` devolve o ramo "undefended" antes de aplicar `Balance.AMBUSH_DEFENSE_MULTIPLIER` (1.5). Acrescentei `plain.is_city = true` e `hidden.is_city = true` antes dos garrisons. Era defeito do teste, não da regra.
- `balance_sim.gd`: instrumentação apenas da ferramenta — `var started := Time.get_ticks_msec()`, impressão de `end=%s` e `%d ms` por jogo, e `_end_reason()` que espelha `TurnManager._check_game_over()` com prioridade `turn limit`, `elimination`, `total control`, `domination`, `stalemate`, `unknown`.

## Resultados de equilíbrio já obtidos

- `balance_sim_20.log`: 20 jogos, sementes 41000..41019, 9 vitórias Humanos (45%), 11 Elfos (55%), 20 terminados, média 87,3 turnos, 0 falhas de fila.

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

- `balance_sim_60.log`: 60 jogos, sementes 41000..41059, Humans 28 (47%), Elves 32 (53%), Neutral 0, 60 terminados, média 90,1 turnos, 0 falhas de fila. Último jogo: seed 41059, Humans, 149 turnos, domination.

## Capturas — nota técnica

`tools["godot-ai"].editor_screenshot` com `source: "game"` pode não gravar ficheiro; o campo `save_to` parece ser só para `Cinematic`. Preferir:

```
editor_manage(op="game_eval", params={code: 'get_viewport().get_texture().get_image().save_png("res://pap_relatorio/02_evidencias/capturas/partida_mapa.png")'})
```

Usar `project_run(mode="main")`, `game_manage(get_ui_elements/input_mouse/input_key)` e `logs_read(source="game")` para navegar até ao estado pretendido antes de gravar.

## Contexto do orientador (por que isto importa)

O orientador disse que faltam "resultados verificáveis dos testes" e "evidências diretas do desenvolvimento". O relatório afirma 20 jogos 45%/55% mas não mostra sementes, durações, condições nem scripts. A tua Fase 2 fecha exatamente essa lacuna: logs + tabela + capturas de uma partida real.
