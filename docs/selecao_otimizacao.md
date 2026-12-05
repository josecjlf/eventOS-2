# Seleção para o estudo de otimização

Foram selecionadas dez intermediárias e dez avançadas do [catálogo](catalogo_consultas.md). O recorte cobre consultas nucleares (RF26), contratos preservados (RF27), situação/quitação (RF9/RF13), divulgação (RE1) e cadastro reutilizável (RF3). Há filtros por evento, edição, categoria, participante, situação e data, além de consultas que leem a maior parte da carga. Essa variedade permite comparar casos seletivos, agregações abrangentes e o custo de janelas ou subconsultas.

A complexidade abaixo descreve as operações escritas e o volume lógico previsto na carga (500 eventos, 5.000 edições, 6.000 participantes, duas categorias, 12.000 inscrições). Quantidade de linhas filtradas ou agrupadas não é contagem observada de leituras físicas. O SGBD pode reordenar junções, simplificar subconsultas e escolher outros caminhos de acesso. Custo e planos efetivos ficam para a coleta no PostgreSQL.

## Intermediárias selecionadas

| Consulta | RF/RE | Razão da escolha | Complexidade e volume previsto | Linhas previstas |
| --- | --- | --- | --- | ---: |
| I01 | RF1, RF26 | Consulta central de adesão por edição, com casos sem inscrição e filtro por evento. | Duas junções (uma externa), agrupamento em dez edições e ordenação por ID. Evento 1 tem 25 inscrições e cinco edições vazias; sem subconsulta. | 10 |
| I03 | RF13, RF26, RF27 | Indicador financeiro de todo o catálogo; contrasta agregação ampla com filtros seletivos. | Duas junções. 4.001 inscrições PAGA alimentam 500 grupos de evento. Ordena pela soma. Sem subconsulta. | 500 |
| I04 | RF5, RF9, RF26 | Caso seletivo de edição/situação para testar acesso às pendências. | Duas junções e filtro por edição/situação; 2 das 6 inscrições da edição. Agrupa e ordena duas categorias. Sem subconsulta. | 2 |
| I06 | RF6, RF26 | Filtro por edição e intervalo adequado para investigar índice composto por data. | Duas junções. Quatro inscrições passam pelo intervalo da edição 1. Agrupa e ordena quatro datas. Sem subconsulta. | 4 |
| I09 | RF5, RF26, RF27 | Regra central de preservação do contrato, com volume de 6.000 registros antigos. | Duas junções. Filtra os 6.000 contratos anteriores ao reajuste e agrupa em 2.500 edições. Ordena pela diferença somada. Sem subconsulta. | 2500 |
| I12 | RF3, RF1, RF26 | Contraponto seletivo com filtro por participante, que já é o primeiro componente de uma UNIQUE. | Duas junções. O filtro por cadastro seleciona duas das 12.000 inscrições, ambas do evento 1. Agrupa e ordena por evento. Sem subconsulta. | 1 |
| I16 | RF5, RF9, RF26 | Compara agrupamento por categoria/situação com filtro somente por edição. | Duas junções e igualdade por edição; seis entradas e cinco grupos de categoria/situação. Ordena pelos rótulos. Sem subconsulta. | 5 |
| I17 | RF1, RF6, RF26 | Exercita uma leitura ampla com preservação de edições sem inscrições. | Duas junções, uma externa. 12.000 inscrições mais 2.500 linhas preservadas; 5.000 grupos, dos quais 2.500 vazios são ordenados. Sem subconsulta. | 2500 |
| I20 | RF9, RF26 | Fila operacional seletiva que combina filtro de situação com ordenação por data. | Duas junções e filtros edição/situação. Janela ordena as pendências da edição 2 por data e ID. Sem agrupamento ou subconsulta. | 2 |
| I26 | RF1, RF5, RF26 | Consulta ampla com quatro tabelas, deduplicação de edições e HAVING. | Três junções, 12.000 inscrições, agrupamento e COUNT DISTINCT por evento/categoria. HAVING conserva 1.000 grupos ordenados. Sem subconsulta. | 1000 |

## Avançadas selecionadas

| Consulta | RF/RE | Razão da escolha | Complexidade e volume previsto | Linhas previstas |
| --- | --- | --- | --- | ---: |
| A01 | RF6, RF26 | Indicador temporal com agrupamento e janela no resultado de uma única edição. | Duas junções, filtro para 6 inscrições e agrupamento por data. Janela soma 6 totais na ordem dos dias, mesma ordenação da saída. Sem subconsulta. | 6 |
| A02 | RF1, RF26 | Compara edições consecutivas e mantém as vazias em um processamento abrangente. | Duas junções (uma externa). Entrada lógica de 14.500 linhas; agrupa 5.000 edições. Janela LAG por 500 eventos e ordem cronológica. Sem subconsulta. | 5000 |
| A03 | RF5, RF9, RF26, RF27 | Explora filtro de situação, agregação e ranking por edição, com empates. | Duas junções. Das 12.000 inscrições, 4.000 estão PENDENTE. Agrupa 4000 combinações de edição/categoria, ranqueia por valor e a tabela derivada filtra 2500 líderes. Ordena por edição/categoria. | 2500 |
| A04 | RF26, RE1 | Mede o alcance de RE1 sobre um evento, com denominador calculado por janela. | Duas junções. Evento 1 fornece 25 inscrições. Agrupa canais, usa janela sem ordem para o denominador e ordena as participações. Sem subconsulta. | 6 |
| A06 | RF1, RF26 | Consulta com janela e filtro por ano sem igualdade no identificador da edição. | Duas junções, incluindo LEFT JOIN. Ano de 2022 abrange 500 edições e 2.501 inscrições. Agrupa 500 totais, calcula média em janela e filtra pela tabela derivada. Ordena a saída. | 1 |
| A08 | RF13, RF26, RF27 | Combina ranking, percentual e agregação financeira sobre todos os eventos. | Duas junções e filtro de 4.001 PAGA. Agrupa 500 eventos; janelas do bruto global e ranking; tabela derivada conserva 10 posições e ordena a saída. | 10 |
| A12 | RF5, RF6, RF26, RF27 | Seleciona o primeiro contrato por categoria de uma edição e mostra o preço preservado. | Duas junções e filtro por edição, deixando 6 linhas. Ordenação da janela por categoria/data/ID e filtro em tabela derivada. Duas saídas ordenadas por categoria, sem agrupamento. | 2 |
| A13 | RF5, RF13, RF26 | Compara taxas globais agregadas em quatro tabelas, com ranking por evento. | Três junções sobre 12.000 inscrições. Agrupamento em 1.000 pares evento/categoria, ranking por fração paga e filtro externo. Ordenação por IDs. | 500 |
| A16 | RF1, RF3, RF9, RF26 | Exercita subconsulta correlacionada por participante/evento e favorece avaliar uma reescrita. | Três tabelas na consulta externa (duas junções), 12.000 inscrições agrupadas por cadastro/evento, DISTINCT de anos. O EXISTS correlaciona o par por outras duas tabelas. Ordena pendências e IDs. | 2000 |
| A18 | RF13, RF26, RF27 | Compara agregado de cada edição com uma subconsulta escalar global. | Duas junções. Agrega 12.000 inscrições em 2.500 edições, compara com subconsulta escalar global sobre 12.000 linhas e ordena por razão. | 1500 |

Os [três cenários de indexação](indices.md) e a [trilha algébrica](algebra_relacional.md) usam as consultas desta seleção. I04/I20 e I06/A01/A12 distinguem o efeito de filtros por situação, edição e período. I12 ajuda a avaliar o quanto a chave participante/edição já atende ao acesso. I03, I17, A02, A08, A13 e A18 são contrapontos de maior cobertura. A16 permite comparar a subconsulta correlacionada com uma reescrita equivalente. A seleção não pressupõe ganho.
