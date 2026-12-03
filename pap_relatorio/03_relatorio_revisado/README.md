# Fase 3 — relatório revisto (rascunhos separados)

Owner: **máquina A**. Não editar `pap_relatorio/02_evidencias/` (máquina B) nem `docs/RELATORIO_TECNICO.md` (base estrutural já enviada).

## Regras desta pasta

- O PDF original **não é sobrescrito**. Estes ficheiros são blocos prontos a copiar para o Word.
- A verdade numérica vem dos logs da Fase 2 em `pap_relatorio/02_evidencias/logs/`, não do rascunho `docs/RELATORIO_TECNICO.md`.
- Todo o texto enviado ao orientador deve seguir apenas uma norma bibliográfica: **NP 405** nesta proposta.
- Os marcadores `[confirmar]` e `[a indicar]` são decisões do autor e não devem chegar à entrega.

## Ficheiros

| Ficheiro | Destino no relatório |
|---|---|
| `01_conclusao.md` | Página seguinte ao Desenvolvimento — substitui a Conclusão em branco |
| `02_correcoes_estruturais.md` | Correções pontuais: cronograma, modularidade, anteprojeto, folha de rosto, epígrafe, agradecimentos, introdução, índices, Secção 12 |
| `03_bibliografia.md` | Folha seguinte à Conclusão |
| `04_anexos_e_indice.md` | Estrutura dos anexos e do Índice Geral corrigido |
| `05_guião_playtest.md` | Anexo com guião de playtest humano (execução reservada ao autor) |
| `06_checklist_fase4.md` | Verificação final comentário a comentário; não vai para o relatório |

## Estado

- Conclusão: redigida.
- Correções estruturais: redigidas, com dois pontos reservados ao autor (datas/ano letivo e validação dos desvios do anteprojeto).
- Bibliografia: redigida em NP 405, com dados a confirmar para Kojima e Azevedo.
- Anexos: propostos; o Anexo D já usa as quatro capturas recebidas da Fase 2.
- Limitação conhecida: o bug de defesa em `_resolve_destination()` foi mantido e documentado na Conclusão, na Secção 12 e no Anexo B, por decisão do autor. Não mexer em `scripts/core/`.
- Playtest: guião pronto; ainda não executado.
- Fase 4: checklist comentário a comentário redigida em `06_checklist_fase4.md`.

## Dependência da Fase 2

A Fase 2 (máquina B) produz `evidencias.md`, as capturas e os logs. Quando estiverem prontos, a Fase 4 integra tudo e verifica comentário a comentário. Até lá, os números usados aqui são os que já estão nos logs commitados:

- 20 jogos (`41000..41019`): 9 Humanos / 11 Elfos, 87,3 turnos em média, 0 por terminar, 0 falhas de fila.
- 60 jogos (`41000..41059`): 28 Humanos (47%) / 32 Elfos (53%), 90,1 turnos em média, 60 terminados, 0 falhas de fila.
