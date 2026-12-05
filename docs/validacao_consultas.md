# Validação em lotes das consultas do Marco 2

**Resultado:** os cinco lotes foram conferidos em tela no pgAdmin, com resultado PASSOU para as 50 consultas. As grades não foram exportadas. O [catálogo](catalogo_consultas.md) descreve a pergunta, os requisitos, os parâmetros e o resultado de referência de cada consulta. O [registro da validação](../evidencias/README.md#validação-funcional-das-consultas) descreve o alcance da conferência.

1. Abra a Query Tool da base `eventos_marco2_teste` como proprietário, após executar `sql/01_estrutura.sql` e `sql/02_carga.sql`. Use a carga de referência, com eventuais testes de escrita já revertidos. O P00, se usado, deve mostrar 500 eventos, 5.000 edições, duas categorias, 6.000 participantes e 12.000 inscrições.
2. Abra [testes/validacao_consultas.sql](../testes/validacao_consultas.sql). Selecione **um lote por vez**, da linha `WITH` até `ORDER BY consulta;` imediatamente antes do cabeçalho do próximo lote. Cada seleção roda dez consultas e devolve uma única grade pequena.

| Lote | Consultas | Linhas esperadas na grade |
| --- | --- | ---: |
| 01 | I01–I10 | 10 |
| 02 | I11–I20 | 10 |
| 03 | I21–I30 | 10 |
| 04 | A01–A10 | 10 |
| 05 | A11–A20 | 10 |

3. Confira a base indicada na coluna `base`. `PASSOU` quer dizer que a consulta executada no lote retornou a quantidade esperada e encontrou uma vez o registro de referência descrito no catálogo. `DIVERGIU` mostra a consulta e quais valores diferiram. O ensaio cobre volume da saída e uma amostra de conteúdo de cada consulta. A [trilha de álgebra relacional](algebra_relacional.md) documenta a comparação completa das 20 reescritas.
4. Se um lote der erro ou marcar `DIVERGIU`, abra [06_consultas_intermediarias.sql](../sql/06_consultas_intermediarias.sql) ou [07_consultas_avancadas.sql](../sql/07_consultas_avancadas.sql), conforme o ID. Selecione o `SELECT` correspondente, incluindo suas subconsultas e o `ORDER BY`, e compare com o catálogo. Para erro sem ID na grade, use a linha indicada em **Messages** para identificar a CTE do lote ou execute individualmente apenas os dez blocos daquele lote. Se os dados da base já tiverem sido alterados, os valores de referência podem divergir mesmo com a consulta funcional. Na dúvida, confira a carga em uma base de teste separada.

A conferência pode ser feita na tela. Se desejar guardar a grade de um lote, exporte para `evidencias/consultas/lote_01.csv` a `lote_05.csv`, criando a pasta `consultas/` se necessário. A coleta dessas grades é opcional. Use os scripts de catálogo, fora das CTEs do verificador, para observar o plano e medir desempenho no [experimento de indexação](protocolo_desempenho.md).
