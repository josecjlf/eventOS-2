# Protocolo de desempenho do Marco 2

O estudo usa as mesmas [20 consultas selecionadas](selecao_otimizacao.md), seus parâmetros literais e a carga do Marco 2, em quatro cenários. Os oito índices de PK/UNIQUE estão presentes em todos. Só muda o conjunto de índices experimentais. Veja [índices](indices.md), [álgebra relacional](algebra_relacional.md) e [resultados da coleta concluída](resultados_desempenho.md).

## Ambiente

1. No pgAdmin, crie uma base vazia e descartável chamada **eventos_marco2_bench**. Na Query Tool dessa base, execute [01_estrutura.sql](../sql/01_estrutura.sql) e [02_carga.sql](../sql/02_carga.sql) integralmente, uma vez cada. Confira P00 de [verificacoes_populacao.sql](../sql/verificacoes_populacao.sql). Os valores esperados são 500 eventos, 5.000 edições, duas categorias, 6.000 participantes e 12.000 inscrições. As consultas medem diretamente as tabelas. Para essa base, DDL e carga bastam.
2. Selecione essa base e abra **Tools → PSQL Tool** no pgAdmin. Use o proprietário. Os arquivos **.psql** usam metacomandos do cliente do PostgreSQL, como inclusão de arquivo e gravação da saída. Os arquivos **.sql** são os scripts SQL. Para os comandos abaixo, o diretório do cliente precisa ser a raiz do projeto. No PSQL Tool, use o comando abaixo, adaptando o caminho à sua cópia.

~~~text
\cd 'CAMINHO/PARA/eventOS-2'
\conninfo
~~~

3. Confirme a base e o usuário exibidos. Use a mesma sessão para a coleta, sem outras operações na base, sem alterar dados, versão ou configurações do planejamento. Os caminhos do restante do roteiro são relativos à raiz. A saída dos roteiros vai para [evidencias/reexecucao/](../evidencias/reexecucao/README.md). Para comparar ambientes, registre à parte a versão do servidor e as configurações de memória de trabalho e JIT usadas na nova sessão. Os valores da coleta entregue constam nos [resultados](resultados_desempenho.md). A [coleta original](../evidencias/desempenho/README.md) permanece em seu diretório de evidências. Antes de repetir o mesmo piloto ou comparador, preserve as saídas de reprodução que desejar conservar.
4. Após a carga e antes do piloto, abra **Schemas → public → Tables** na base descartável. Como proprietário, clique com o botão direito em cada tabela, na ordem `evento`, `edicao`, `participante`, `categoria`, `inscricao`. Selecione **Maintenance… → ANALYZE → OK** e aguarde a conclusão em **Processes** antes de passar à próxima tabela. Faça essa preparação uma única vez para os quatro cenários. Na coleta original, um script executou a mesma operação nas cinco tabelas e o log de preparo contém cinco confirmações. [Manual de manutenção do pgAdmin](https://www.pgadmin.org/docs/pgadmin4/9.17/maintenance_dialog.html)
5. Execute o roteiro de conferência de B0. Em **preparo_b0.log**, confira o marcador FIM_PREPARO e os oito índices do [inventário](indices.md). Execute em uma base limpa. Se houver índice adicional, identifique sua origem e volte à base de teste limpa antes de medir.

~~~text
\i 'sql/otimizacao/medicao/preparar_b0.psql'
~~~

O PSQL Tool está disponível no pgAdmin Desktop. No modo servidor, sua disponibilidade depende da configuração da instalação. Use a instalação Desktop e o cliente psql fornecido pelo PostgreSQL para a coleta. Os caminhos de entrada e de saída são resolvidos na máquina que executa o cliente. [Manual do pgAdmin 4](https://www.pgadmin.org/docs/pgadmin4/9.17/psql_tool.html) · [Manual do psql](https://www.postgresql.org/docs/17/app-psql.html)

## Conferência de resultado

- Na Query Tool, rode [equivalencia_algebra.sql](../testes/otimizacao/equivalencia_algebra.sql) inteiro. Confira as 20 linhas com diferenças zero. Este teste pode ser feito em uma base do Marco 2 já populada.
- Na base descartável, pelo PSQL Tool, rode o comparador a seguir com B0 ativo. Ele compara as 20 consultas em cada um dos três planos com B0, usando a mesma população. Esperado: três grades de 20 linhas **IGUAL** em **equivalencia_indices.log**, com o fim da execução identificado por FIM_EQUIVALENCIA_INDICES. As tabelas temporárias e as alterações experimentais são revertidas. Se houver divergência, investigue a consulta antes de aceitar medidas do cenário.

~~~text
\i 'testes/otimizacao/conferir_cenarios.psql'
~~~

## Piloto

Com B0 ativo, execute o piloto e abra **piloto_b0.log**. Confira os dois planos, identificados como **I06** e **A16**, a linha **Execution Time: ... ms** de cada um e **FIM_PILOTO**. O piloto serve para verificar conexão, gravação e resolução do tempo. Fica fora das 20 repetições.

~~~text
\i 'sql/otimizacao/medicao/piloto.psql'
~~~

## Coleta completa

Rode **B0, I1, I2 e I3**, nessa ordem. Use **lote 0** para executar os quatro lotes de um cenário em sequência. Na primeira coleta, use **tentativa 1**. Cole os blocos no PSQL Tool, um cenário por vez. Confira o log após cada cenário.

~~~text
\set cenario B0
\set lote 0
\set tentativa 1
\i 'sql/otimizacao/medicao/executar.psql'
~~~

~~~text
\set cenario I1
\set lote 0
\set tentativa 1
\i 'sql/otimizacao/medicao/executar.psql'
~~~

~~~text
\set cenario I2
\set lote 0
\set tentativa 1
\i 'sql/otimizacao/medicao/executar.psql'
~~~

~~~text
\set cenario I3
\set lote 0
\set tentativa 1
\i 'sql/otimizacao/medicao/executar.psql'
~~~

O [executor](../sql/otimizacao/medicao/executar.psql) abre uma transação, registra contexto e índices, aplica o cenário e roda uma rodada de aquecimento (repetição **0**), com uma execução de cada consulta. O protocolo mede após o aquecimento, sem controlar cache frio. Em seguida, executa as 20 consultas em ordem de ID dentro de cada classe, com as intermediárias primeiro. Cada lote tem cinco rodadas e gera **100 medições válidas** se for completado. Ao final, **ROLLBACK** encerra a transação e restaura B0. Confira as seções **INDICES ANTES**, **INDICES DO CENARIO** e **INDICES APOS REVERSAO** nas descrições de Edição e Inscrição do log. Elas mostram os índices presentes naquele instante. As outras tabelas mantêm os índices confirmados no preparo.

| Lote | Rodadas válidas | Consultas por rodada |
| --- | --- | ---: |
| 1 | 1–5 | 20 |
| 2 | 6–10 | 20 |
| 3 | 11–15 | 20 |
| 4 | 16–20 | 20 |

Ao final, os arquivos **B0_lote0_t1.log**, **I1_lote0_t1.log**, **I2_lote0_t1.log** e **I3_lote0_t1.log** devem ter, cada um, quatro marcadores **FIM_LOTE**, um **FIM_CENARIO** e 400 tempos das rodadas 1–20. Cada plano tem um cabeçalho no formato **MEDIDA cenário repetição consulta**. A amostra completa tem **1.600 tempos**. Os logs também preservam os planos, os índices usados e os buffers, inclusive quando o otimizador escolhe leitura sequencial.

**Métrica.** Use **Execution Time** em milissegundos, no relatório de **EXPLAIN (ANALYZE, BUFFERS, TIMING OFF)**. O servidor executa cada SELECT original por inteiro. O tempo total continua disponível com o cronômetro por nó desligado. Registre separadamente **Planning Time**, se for analisá-lo. A métrica principal exclui planejamento, transferência das linhas ao cliente e tempo de criação dos índices. [Documentação do EXPLAIN](https://www.postgresql.org/docs/17/sql-explain.html) · [Como interpretar os tempos](https://www.postgresql.org/docs/17/using-explain.html)

## Recuperar um lote

1. Se houver erro, cancelamento ou log incompleto, preserve o arquivo e copie a mensagem do PSQL Tool. Execute **ROLLBACK;** e **\o** no PSQL Tool para encerrar a transação e a gravação. Se a conexão caiu, reabra na mesma base. Confira B0 com **\d public.edicao** e **\d public.inscricao**. Se forem detectados índices experimentais criados manualmente, use o script de remoção correspondente ao conjunto que está presente.
2. Veja o último **FIM_LOTE** do cenário. Preserve lotes concluídos e válidos. Rode somente cada lote incompleto ou faltante. Por exemplo, para recuperar o lote 3 do I2 após uma primeira tentativa, execute o bloco abaixo. O arquivo **I2_lote3_t2.log** preservará as rodadas 11–15. Incremente a tentativa se repetir. Cada recuperação roda o mesmo aquecimento.

~~~text
\set cenario I2
\set lote 3
\set tentativa 2
\i 'sql/otimizacao/medicao/executar.psql'
~~~

3. Ao consolidar, use uma única tentativa completa por combinação de cenário e lote. Exclua repetição 0, piloto, duplicatas de tentativas, lotes incompletos e medições afetadas por erro ou contexto divergente. Se uma medida tiver resolução insuficiente ou for zero, verifique o ambiente e registre a limitação. Conserve os logs brutos.

## Comparação a produzir com as medidas

Pareie pelo ID e número da repetição. Para cada consulta e plano, calcule o quociente **tempo B0 / tempo plano** por repetição, a média aritmética dos 20 quocientes e o desvio padrão amostral. Informe também os tempos médios em milissegundos, dispersão e quantidade de observações. Um quociente acima de 1 indica melhoria relativa, e abaixo de 1 indica regressão. Interprete junto aos planos e aos buffers. Preserve a ordem fixa, o aquecimento e a eventual interferência como parte do contexto do experimento.

A configuração alternativa de cada cenário foi aplicada dentro do experimento. Os [resultados](resultados_desempenho.md) mostram os tempos coletados. As comparações de equivalência foram concluídas, com [registro das evidências](../evidencias/desempenho/README.md). A [trilha algébrica](algebra_relacional.md) tem código e verificação próprios. Sua medição, se feita, deve manter o conjunto de índices constante e ter logs separados.
