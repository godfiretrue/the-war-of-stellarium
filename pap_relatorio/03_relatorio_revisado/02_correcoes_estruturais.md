# Correções estruturais ao PDF original

Cada bloco abaixo é uma substituição ou um texto novo. Os números de página usam a convenção do relatório original: «int. n» é o número impresso no rodapé; a partir da Introdução, int. n = PDF n + 8.

---

## 1. Cronograma (PDF 19 / int. 11) — substituir a imagem por quadro editável

O cronograma atual contradiz o resto do relatório: menciona «motor básico de decisão da IA (bots) em C#», «Testes de carga nos sistemas em C#» e «balanceamento das fações (Humanos, Elfos e Ratos)» na Fase 1. O projeto é GDScript e a versão principal tem duas fações. Os Ratos pertencem às expansões (como o próprio relatório já diz em int. 20 e int. 26), não à fase de implementação.

Substituir por:

| Período | Atividade |
|---|---|
| Out. 2026 – Jan. 2027 | Anteprojeto, protótipo inicial, geração do mapa e ciclo de turnos |
| Fev. – Abr. 2027 | Fechar lacunas da versão principal e estabilizar regras e IA em GDScript |
| Mai. – Jun. 2027 | Testes headless, equilíbrio, interface, documentação e versão final |
| Jul. 2027 | Preparação da defesa e apresentação pública da PAP |

Legenda: **Quadro 1 — Cronograma revisto da PAP.** Fonte: Autor.

Notas para o autor:

- Manter a apresentação pública em julho de 2027; o que muda é a descrição das atividades, não a data final.
- Confirmar os meses exatos com a equipa de acompanhamento. A recomendação do orientador é que a versão principal seja demonstrada antes da FCT e que julho seja reservado para a defesa.
- Se o cronograma original tiver de permanecer como imagem, acrescentar imediatamente abaixo um parágrafo de retificação com o quadro acima e a legenda.

---

## 2. Afirmação sobre modularidade (int. 20) — substituir o segundo princípio

**Texto atual (incorreto):**

> Segundo, a comunicação faz-se por sinais. O gestor de turnos emite sinais quando muda de fase, e é a interface ou o adversário que reagem a eles. Nenhum módulo chama diretamente o outro, o que reduz a dependência entre partes.

**Texto de substituição:**

> Segundo, a comunicação de estado faz-se por sinais. O gestor de turnos emite sinais quando muda de fase, e é a interface ou o adversário que reagem a eles. Já as alterações às regras passam todas por uma única API: o módulo de estado expõe as operações de enfileirar, cancelar e resolver ordens. O gestor de turnos chama a resolução, e a interface, a vista do mapa, o controlador do adversário e os menus obtêm os autoloads e enfileiram ordens através dessas mesmas funções. O que fica reduzido é o acoplamento entre a apresentação e as regras, não a existência de qualquer chamada entre módulos.

Por que esta alteração é necessária: o código mostra `turn_manager.gd` a chamar `game.resolve_turn()`, e `hud.gd`, `map_view.gd`, `bot_controller.gd` e `main_menu.gd` a obter `/root/Game` e `/root/TurnManager` e a chamar `queue_move()` / `queue_recruit()`. A frase original é portanto falsa; a nova versão descreve exatamente o que acontece.

---

## 3. Desvios do anteprojeto (int. 19 e int. 24) — parágrafo a validar pelo autor

Inserir após a descrição do anteprojeto aprovado em outubro:

> Relativamente ao anteprojeto aprovado em outubro, a versão final difere em três pontos, todos decididos durante a implementação e sujeitos a validação pela equipa de acompanhamento. Primeiro, o número de fações foi fixado em duas — Humanos e Elfos — para concentrar o esforço em regras completas em vez de três fações incompletas. Segundo, o jogador controla os Humanos e o adversário controla os Elfos, escolha que permite comparar o comportamento do bot com o do jogador nas mesmas condições. Terceiro, a resolução passou a ser simultânea a partir de uma fotografia do estado e a vitória passou a depender do controlo de cidades — todas as cidades, 70% durante três resoluções consecutivas ou desempate por estagnação — em vez da ocupação de território. Estas alterações não aumentam o âmbito; pelo contrário, reduzem-no para uma versão principal que pode ser demonstrada e medida.

`[confirmar com a equipa de acompanhamento antes de entregar — decisão do autor]`

---

## 4. Folha de rosto (PDF 2)

A norma exige a identificação do autor. Acrescentar, sem imagens:

> **Autor:** Francisco Marques Martins  
> Ano: 12.º | Turma: `[a indicar]` | N.º: 5  
> Curso: Técnico de Gestão e Programação de Sistemas Informáticos  
> Trabalho de Prova de Aptidão Profissional  
> Orientador: Michael Teixeira  
> Escola Técnico-Profissional de Cantanhede — Cantanhede, `[ano letivo a confirmar]`

Uniformizar também o ano da capa: a capa diz «2023 / 2027» e a folha de rosto diz «2024/2027». Sugestão: usar o ano letivo corrente em ambos os sítios (`[2026/2027 — confirmar]`).

---

## 5. Agradecimentos (PDF 4, atualmente em branco)

A norma recomenda a primeira pessoa do singular. Texto proposto:

> Agradeço ao professor Michael Teixeira pela orientação, pelas correções ao relatório e pela insistência em que cada afirmação técnica fosse acompanhada de evidência. Agradeço também à Escola Técnico-Profissional de Cantanhede pelas condições de trabalho e aos colegas que testaram o jogo e assinalaram problemas de interface. Por fim, agradeço à minha família pela paciência durante as semanas de implementação e escrita.

`[ajustar os nomes reais antes de entregar]`

---

## 6. Epígrafe (PDF 3)

A norma diz que a epígrafe deve ser transcrita **sem aspas**, com identificação do autor, à direita e na parte inferior da folha. Manter a frase de Kojima atual, mas:

- retirar as aspas;
- alinhar à direita;
- colocar na parte inferior da folha;
- deixar a identificação do autor numa linha separada.

Formato:

> `[frase de Kojima, transcrita sem aspas]`
>
> Hideo Kojima

---

## 7. Introdução (int. 1–2) — alinhar o tom

Substituir «demo básica», «o básico do básico» e «balanço desta demo» por uma descrição coerente com o estado real. Bloco de substituição para o fim da Introdução:

> O trabalho divide-se em três capítulos. No Planeamento explico as razões da escolha do tema, as ferramentas utilizadas e o cronograma. No Desenvolvimento descrevo a implementação da versão principal: a geração do mapa, o ciclo de turnos e a resolução simultânea, o combate, a economia, o adversário, a interface, a persistência e os testes. Na Conclusão respondo às questões aqui levantadas, apresento os resultados medidos e indico o que fica por fazer. A versão principal encontra-se jogável e verificada por execução headless; as expansões ficam registadas como trabalho futuro e não foram implementadas nesta fase.

---

## 8. Índice Geral (PDF 5–6)

Incluir todas as entradas que a norma exige e corrigir a página da Conclusão. Estrutura a gerar automaticamente no Word a partir dos estilos de título:

1. Introdução
2. Planeamento
3. Desenvolvimento
4. Conclusão
5. Bibliografia
6. Anexos
   - Anexo A — Scripts de verificação headless
   - Anexo B — Resultados dos testes
   - Anexo C — Tabelas de sementes e equilíbrio
   - Anexo D — Capturas de uma partida real
   - Anexo E — Tutoriais de instalação
   - Anexo F — Guião de playtest humano
7. Índice de Figuras
8. Índice de Tabelas

Notas:

- O índice deve ser gerado no fim, depois de paginado; os números de página atuais estão errados (a Conclusão está em int. 28, não em int. 27).
- Os Índices de Figuras e Tabelas começam em nova página e têm de aparecer no Índice Geral.

---

## 9. Índice de Figuras (PDF 7) e numeração no corpo

- A **Figura 8 está duplicada** (páginas 15 e 16). A segunda ocorrência passa a ser Figura 9 e todas as figuras seguintes são incrementadas em 1.
- Consequentemente, as referências no texto que dizem «Figura 10», «Figura 11», etc. passam a corresponder às legendas. Verificar cada uma depois da rennumeração.
- As **Figuras 2 e 3** não têm «Fonte:» no corpo, embora o índice indique Godot Engine (2026). Acrescentar: `Fonte: Godot Engine (2026).`
- Todas as figuras e tabelas precisam de número, título e fonte visíveis, mesmo quando a fonte é «Autor».

---

## 10. Índice de Tabelas (PDF 8)

O índice lista três tabelas, mas as legendas «Tabela 1/2/3» não aparecem no texto extraído. Acrescentar uma legenda visível acima de cada tabela, no formato:

> **Tabela 1 — [título].** Fonte: Autor.

Ao converter o cronograma em quadro editável (secção 1), atualizar o índice de quadros/tabelas em conformidade.

---

## 11. Desenvolvimento (int. 19–26)

- Mover os tutoriais de instalação do Godot, GitHub Desktop e LimboAI (int. 12–18) para o **Anexo E**, liberando cerca de sete páginas.
- No espaço libertado, inserir uma secção de evidências com: quatro capturas de uma partida real, tabela de sementes, saídas dos doze scripts headless e a correção do teste de emboscada. O Anexo B contém o detalhe; o corpo fica com o resumo.
- A Secção 12 (int. 26) passa a ter a redação abaixo.

### Secção 12 — bloco de substituição

> **12. Verificação e equilíbrio**
>
> A verificação foi feita com doze scripts headless que exercitam o código real do jogo, sem interface gráfica, e complementada por uma partida real iniciada pelo menu principal, da qual foram guardadas quatro capturas (Anexo D). O `worldgen_sweep.gd` verifica 24 sementes em três escalas e aborta se qualquer invariante falhar: contagem de províncias e cidades, presença das seis âncoras, conectividade do grafo, polígonos não vazios, rios mínimos, pelo menos três províncias por facção e ausência de milícia nos ermos. Os scripts `loader_check.gd` e `loader_continue_check.gd` arrancam o jogo pelo menu principal, cobrindo Novo Jogo e Continuar. Os scripts `predict_check.gd`, `preview_hud_check.gd`, `ambush_check.gd`, `doctrine_check.gd` e `domination_check.gd` cobrem, respetivamente, a previsão de combate, o painel de previsão, as emboscadas, as doutrinas de facção e a vitória por domínio com migração de gravações. As saídas completas estão no Anexo B.
>
> A validação das ordens concorrentes acontece no momento em que são enfileiradas. `queue_move()` rejeita províncias desconhecidas, origens que não pertencem à facção, destinos não adjacentes, tropas já comprometidas noutra ordem, ataques duplicados a partir da mesma origem e seleções sem tropas. `queue_recruit()` exige uma cidade sob controlo da facção, sem agitação, uma unidade da facção correta e ouro e mão de obra suficientes, que ficam reservados até à resolução. Jogador e adversário chamam exatamente as mesmas funções e recebem o mesmo dicionário de erro quando uma ordem é recusada.
>
> O equilíbrio entre fações é medido, não estimado. O simulador `balance_sim.gd` faz o computador jogar contra si próprio em sementes fixas, usando as mesmas funções de decisão e resolução do jogo real, e regista vencedor, duração, condição de fim e falhas de fila. Na amostra de 20 jogos (`41000..41019`) os Humanos ganharam 9 vezes (45%) e os Elfos 11 (55%); todos os jogos terminaram, a média foi de 87,3 resoluções e não houve falhas de fila. A condição de fim e a duração de cada jogo encontram-se no Anexo C.
>
> | Semente | Vencedor | Resoluções | Tempo (ms) | Condição de fim |
> |---|---|---:|---:|---|
> | 41000 | Humanos | 38 | 2217 | Domínio |
> | 41001 | Elfos | 47 | 3844 | Domínio |
> | 41002 | Humanos | 22 | 1834 | Domínio |
> | 41003 | Humanos | 57 | 2545 | Domínio |
> | 41004 | Elfos | 157 | 11798 | Estagnação |
> | 41005 | Humanos | 157 | 5323 | Estagnação |
> | 41006 | Elfos | 28 | 2310 | Domínio |
> | 41007 | Elfos | 30 | 2183 | Domínio |
> | 41008 | Humanos | 203 | 6912 | Estagnação |
> | 41009 | Elfos | 156 | 5560 | Estagnação |
> | 41010 | Elfos | 158 | 14881 | Estagnação |
> | 41011 | Elfos | 158 | 5306 | Estagnação |
> | 41012 | Humanos | 42 | 2512 | Domínio |
> | 41013 | Elfos | 16 | 1334 | Domínio |
> | 41014 | Elfos | 28 | 1676 | Domínio |
> | 41015 | Elfos | 157 | 4830 | Estagnação |
> | 41016 | Humanos | 23 | 1479 | Domínio |
> | 41017 | Elfos | 27 | 1722 | Domínio |
> | 41018 | Humanos | 157 | 8453 | Estagnação |
> | 41019 | Humanos | 84 | 3817 | Domínio |
>
> **Tabela 1 — Resultados dos 20 jogos da amostra de referência (`41000..41019`).** Fonte: Autor, a partir de `balance_sim_20.log`.
>
> Uma amostra alargada a 60 sementes (`41000..41059`) deu 28 vitórias dos Humanos (47%) e 32 dos Elfos (53%), com 90,1 resoluções em média, 60 jogos terminados e nenhuma falha de fila. Reconheço que uma amostra desta dimensão tem margem de incerteza considerável; por isso, qualquer alteração futura aos números deve ser medida novamente com o mesmo conjunto de sementes e complementada com um playtest humano, cujo guião está no Anexo F.
>
> **Limitação conhecida.** A cópia temporária da província usada ao resolver cada destino não transmite as marcas de cidade e fortaleza ao resolvedor. Assim, o cartão de batalha calcula a defesa como zero, embora a pré-visualização — que usa a província real — mostre os valores corretos. A captura do relatório de batalha no Anexo D reflete este comportamento. Optei por não alterar as regras depois de medir a amostra, para não invalidar os resultados aqui apresentados; o defeito deve ser corrigido e todas as sementes medidas de novo antes de qualquer comparação futura.

---

## 12. Paginação e formatação

Verificar no Word, porque não é detetável na extração do PDF:

- A4, texto a preto, sem rasuras.
- Margens: 2,5 cm em cima, em baixo e à direita; 3,5 cm à esquerda.
- Fonte base 11 (Times New Roman, Arial, Cambria ou Calibri); títulos 13; tabelas e notas 9.
- Espaçamento 1,5 no corpo; justificado; avanço de uma linha no início de cada parágrafo.
- Cada capítulo começa em nova página.
- Numeração romana nas páginas preliminares e árabe a partir da Introdução; número no rodapé.
- Paginação dos anexos continua a do texto principal.
