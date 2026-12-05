# Resultados do estudo de indexação — Marco 2

**Coleta completa.** Os quatro logs abaixo registram 20 repetições de cada uma das 20 consultas por cenário (400 medições por cenário, 1.600 no total). A rodada de aquecimento (repetição 0) executou as 20 consultas uma vez por cenário. Essa rodada e o piloto ficaram fora da amostra. Foram conferidos IDs, ordem, repetições, marcadores de fim, tempos positivos e ausência de duplicatas. Os quatro cenários usaram a base `eventos_marco2_bench`, usuário `postgres`, PostgreSQL 17.11 (Debian), `work_mem = 4MB` e `jit = on`. Cada log mostra os índices previstos durante a execução e o retorno a B0 após `ROLLBACK`.

| Cenário | Log bruto | Índices experimentais ativos |
| --- | --- | --- |
| B0 | [B0_lote0_t1.log](../evidencias/desempenho/B0_lote0_t1.log) | Nenhum. Índices de PK/UNIQUE preservados. |
| I1 | [I1_lote0_t1.log](../evidencias/desempenho/I1_lote0_t1.log) | `edicao(id_evento)` e `inscricao(id_edicao)`. |
| I2 | [I2_lote0_t1.log](../evidencias/desempenho/I2_lote0_t1.log) | `inscricao(id_edicao, data_inscricao)`. |
| I3 | [I3_lote0_t1.log](../evidencias/desempenho/I3_lote0_t1.log) | `inscricao(id_edicao, situacao)`. |

As contagens de saída no nó superior de cada plano coincidem com o catálogo em todas as 1.600 medições. Esse dado corrobora a cardinalidade dos resultados. A verificação de valores, duplicidades, NULL e ordem pelo [comparador de cenários](../testes/otimizacao/conferir_cenarios.psql) retornou 60 comparações `IGUAL`, com zero diferenças nas 20 consultas de cada cenário frente a B0, conforme [log conferido](../evidencias/desempenho/equivalencia_indices.log). A conferência em tela da [trilha algébrica](algebra_relacional.md) mostrou IGUAL nas 20 comparações. Essa grade não foi exportada. Os tempos registrados correspondem às consultas originais.

## Método de cálculo

O tempo é o **Execution Time**, em milissegundos, do `EXPLAIN (ANALYZE, BUFFERS, TIMING OFF)`. Por consulta e plano, cada quociente é `tempo_B0 / tempo_plano` para a mesma repetição (1 a 20). O speedup médio é a média aritmética dos 20 quocientes e **DP** é o desvio padrão amostral (denominador 19). A razão das médias dos tempos é registrada à parte, pois geralmente difere da média dos quocientes. O pareamento é nominal pela ordem da repetição. Os cenários rodaram em sequência fixa, com aquecimento próprio. O estado do cache frio não foi controlado.

## Conjunto das 20 consultas

Para cada rodada, somaram-se os tempos de execução das 20 consultas. O speedup global abaixo compara essas somas por repetição e tira a média dos 20 quocientes, dando peso ao tempo consumido por cada consulta.

| Cenário | Média da soma por rodada (ms) | DP amostral da soma (ms) | Speedup médio pareado | DP amostral do speedup |
| --- | ---: | ---: | ---: | ---: |
| B0 | 164,187 | 3,147 | — | — |
| I1 — Referências simples | 155,591 | 5,495 | 1,056× | 0,040 |
| I2 — Edição e data | 167,270 | 13,967 | 0,987× | 0,075 |
| I3 — Edição e situação | 168,642 | 12,200 | 0,978× | 0,068 |

O **I1 foi o mais rápido no conjunto medido**. A soma média por rodada caiu de 164,187 ms para 155,591 ms, uma redução de 5,24%. I2 e I3 ficaram acima do baseline na soma média. A ordem fixa da coleta, possíveis variações de cache/carga e o desvio padrão observado limitam a atribuição causal de diferenças pequenas. Os números descrevem este conjunto, seus parâmetros e esta população.

## Por consulta

Cada tempo apresentado é a média das 20 repetições em seu cenário. As três últimas colunas apresentam o speedup médio pareado com seu desvio padrão amostral. Os CSVs conservam mais casas, além de mediana e extremos.

| Consulta | B0 (ms) | I1 (ms) | I2 (ms) | I3 (ms) | I1 speedup ± DP | I2 speedup ± DP | I3 speedup ± DP |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| I01 | 1,815 | 0,125 | 0,461 | 0,497 | 14,71 ± 1,71 | 3,95 ± 0,28 | 3,72 ± 0,54 |
| I03 | 5,092 | 5,137 | 5,204 | 5,382 | 0,99 ± 0,04 | 0,98 ± 0,05 | 0,95 ± 0,09 |
| I04 | 0,978 | 0,088 | 0,095 | 0,103 | 11,42 ± 2,19 | 10,78 ± 2,48 | 9,93 ± 2,08 |
| I06 | 1,040 | 0,063 | 0,073 | 0,085 | 16,84 ± 2,17 | 14,67 ± 3,04 | 12,80 ± 2,85 |
| I09 | 10,397 | 10,465 | 10,569 | 11,575 | 0,99 ± 0,04 | 0,98 ± 0,03 | 0,92 ± 0,12 |
| I12 | 0,061 | 0,061 | 0,061 | 0,073 | 1,04 ± 0,57 | 1,06 ± 0,57 | 0,95 ± 0,58 |
| I16 | 0,887 | 0,074 | 0,092 | 0,103 | 12,11 ± 1,59 | 10,44 ± 2,82 | 9,20 ± 2,23 |
| I17 | 12,262 | 12,358 | 12,552 | 14,437 | 0,99 ± 0,07 | 0,98 ± 0,06 | 0,91 ± 0,18 |
| I20 | 0,930 | 0,083 | 0,082 | 0,086 | 11,86 ± 2,31 | 11,69 ± 1,72 | 11,32 ± 2,33 |
| I26 | 15,722 | 15,880 | 16,494 | 17,520 | 0,99 ± 0,06 | 0,96 ± 0,07 | 0,92 ± 0,11 |
| A01 | 0,901 | 0,092 | 0,097 | 0,108 | 9,79 ± 0,78 | 9,96 ± 2,08 | 8,61 ± 1,44 |
| A02 | 14,214 | 14,006 | 15,354 | 14,975 | 1,02 ± 0,07 | 0,94 ± 0,13 | 0,95 ± 0,09 |
| A03 | 10,633 | 10,454 | 11,752 | 11,131 | 1,02 ± 0,06 | 0,92 ± 0,13 | 0,96 ± 0,06 |
| A04 | 1,879 | 0,156 | 0,552 | 0,522 | 12,22 ± 1,59 | 3,57 ± 0,67 | 3,74 ± 0,63 |
| A06 | 3,583 | 3,644 | 4,085 | 3,792 | 0,98 ± 0,03 | 0,90 ± 0,13 | 0,95 ± 0,07 |
| A08 | 5,400 | 5,251 | 6,016 | 5,575 | 1,03 ± 0,05 | 0,93 ± 0,14 | 0,97 ± 0,06 |
| A12 | 0,886 | 0,100 | 0,126 | 0,179 | 9,02 ± 1,14 | 7,50 ± 1,85 | 8,05 ± 2,44 |
| A13 | 11,961 | 11,926 | 13,359 | 12,237 | 1,01 ± 0,05 | 0,91 ± 0,11 | 0,98 ± 0,04 |
| A16 | 48,140 | 48,185 | 52,012 | 51,178 | 1,00 ± 0,04 | 0,93 ± 0,09 | 0,94 ± 0,07 |
| A18 | 17,405 | 17,440 | 18,235 | 19,082 | 1,00 ± 0,04 | 0,96 ± 0,04 | 0,93 ± 0,11 |

## Leitura dos planos

- **I01 e A04** filtram o evento 1. O I1 usou o índice de Evento em Edição para encontrar dez edições e o índice de Edição em Inscrição para os acessos por edição. Os speedups médios foram 14,71× e 12,22×. Os dois caminhos aparecem no [I1/I01, repetição 1](../evidencias/desempenho/I1_lote0_t1.log#L955) e no [I1/A04, repetição 1](../evidencias/desempenho/I1_lote0_t1.log#L1449).
- **I06** passou de varrer Inscrição em B0 para usar o índice experimental nos três planos. No I2, `Index Only Scan` aplicou edição e intervalo de datas no próprio índice. No I1, o índice simples filtrou a edição e a etapa de leitura aplicou a data. O desenho composto funcionou como planejado, mas I1 teve menor tempo médio nesta carga. Exemplos [B0/I06](../evidencias/desempenho/B0_lote0_t1.log#L1027), [I1/I06](../evidencias/desempenho/I1_lote0_t1.log#L1068) e [I2/I06](../evidencias/desempenho/I2_lote0_t1.log#L1053), todos na repetição 1.
- **I04** usou edição e situação no mesmo índice em I3, com duas pendências produzidas, e acelerou frente a B0. **A03**, que filtra situação em todas as edições, continuou com `Seq Scan` em Inscrição e leu 4.000 pendências para agrupar e ranquear. Isso explica por que o composto atende melhor ao recorte seletivo de I04. Exemplos [I3/I04](../evidencias/desempenho/I3_lote0_t1.log#L1010) e [I3/A03](../evidencias/desempenho/I3_lote0_t1.log#L1382).
- **I26 e A16** conservaram varredura de Inscrição em todos os cenários. A16 usou um subplano com hash para a existência de pendências e apresentou JIT em todas as medições. Ela sozinha tomou cerca de 29% da soma média em B0. Ganhos grandes nas consultas seletivas têm pouco peso na soma quando consultas mais longas permanecem próximas de B0. Os nós aparecem em [B0/I26](../evidencias/desempenho/B0_lote0_t1.log#L1228) e [B0/A16](../evidencias/desempenho/B0_lote0_t1.log#L1619). O estudo não isola o custo do JIT ou do subplano.
- Nos três planos, os índices experimentais apareceram nas mesmas oito consultas: I01, I04, I06, I16, I20, A01, A04 e A12, nas 20 repetições de cada. As demais conservaram caminhos que já existiam em B0. I12, por exemplo, tem tempos médios de cerca de 0,061 ms em B0, I1 e I2, sem evidência prática de ganho com os índices adicionais.

Se for preciso escolher um conjunto para este perfil de leituras, **I1 é o primeiro candidato**. A coleta não mediu custo de escrita, espaço nem tempo de construção dos índices. Os índices do experimento foram revertidos, conforme o protocolo.

## Dados derivados

- [Medições normalizadas](../evidencias/desempenho/medicoes_normalizadas.csv): uma linha por medição válida, com nome do log e linha de origem, tempo de planejamento, cardinalidade e indicadores de plano.
- [Resumo por consulta e cenário](../evidencias/desempenho/resumo_por_cenario.csv): 80 linhas de estatísticas de tempo e contagens de uso de índice.
- [Comparação com B0](../evidencias/desempenho/comparacao_speedup.csv): 60 pares consulta/plano, com speedup, dispersão e razão das médias.
- [Somas por rodada](../evidencias/desempenho/resumo_por_rodada.csv): 80 combinações, usadas na comparação agregada.

Os quatro logs brutos foram preservados. A análise de indexação desta coleta está disponível para o relatório OCRA, com as ressalvas acima.
