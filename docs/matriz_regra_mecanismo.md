# Rastreabilidade e mecanismos do Marco 2

O [plano](plano_readequacao.md) associa as mudanças M2-01 a M2-07 a requisitos e evidências. Esta matriz especifica os scripts do banco revisado e o roteiro mínimo. As saídas específicas de Q, P, V, TV, TI e PA são expectativas de reprodução. O [registro de evidências](../evidencias/README.md) indica as comprovações disponíveis.

| RF/RE → RN | Objeto e mecanismo | Script e caso previsto |
| --- | --- | --- |
| RF1/RF5/RF28 → RN01 | `edicao.id_evento` e três referências de `inscricao`, protegidas por FK e NOT NULL. | `sql/01_estrutura.sql`, Q06, V01, TI01. |
| RF3/RF30/RF28 → RN02 | `participante`, PK, nome obrigatório, CPF opcional e exclusivo quando informado. | `sql/01_estrutura.sql`, Q02, Q04, P04A/P04B. |
| RF5/RF6/RF28 → RN03 | `categoria.nome` UNIQUE e FKs independentes de edição e categoria em Inscrição. | `sql/01_estrutura.sql`, Q05/Q06, P06, TV01. |
| RF1/RF6/RF28 → RN04 | CHECK local em Edição, operação OC01 para janela da inscrição, detecção V01. | `sql/01_estrutura.sql`, `sql/operacoes_controladas.sql`, Q07, V01 e TV02. |
| RF6/RF27/RF28 → RN05 | Preço copia de Categoria no ato OC01, estado inicial pelo DEFAULT. | `sql/operacoes_controladas.sql`, Q09, TV01B. |
| RF6/RF13/RF27/RF28 → RN06 | DECIMAL, CHECK positivo, quitação integral por OC02. | `sql/01_estrutura.sql`, Q03, TI03, TV03. |
| RF3/RF9/RF28 → RN07 | UNIQUE sobre `inscricao(id_participante,id_edicao)`. | `sql/01_estrutura.sql`, Q05, TI02 e V01. |
| RF9/RF13/RF28 → RN09 | CHECK de domínio e transições OC02/03 condicionadas a PENDENTE. | `sql/operacoes_controladas.sql`, TV03, PA05. |
| RF9/RF27/RF28 → RN12 | Cancelamento sem apagar registro ou liberar a dupla. | `sql/acessos.sql`, TV03, TI02 e PC01. |
| RF27/RF28 → RN14 | Reajuste global sem alterar contrato, janela protegida pelo protocolo. | `sql/operacoes_controladas.sql`, P05, V05, TV01, TV04, PA06 e PC01. |
| RF26 → RN15 | Views e consultas gerenciais sobre as cinco relações. | `sql/acessos.sql`, `sql/relatorios_nucleo.sql`, V06 e PA01. O [catálogo](catalogo_consultas.md) vincula as 50 consultas do Marco 2 aos RF/RE. |
| RE1/RF26/RF28 → RN16 | CHECK em `inscricao.canal_divulgacao`, com NULL para não informado. | `sql/01_estrutura.sql`, Q07, P03 e P07. |
| RF30 → RN17 | Views agregadas, leitura operacional e escrita por papéis distintos. | `sql/acessos.sql`, PA01–PA06 e TV01–TV03. |
| RF28 → RN18 | Metadados, prevenção por constraints, operação condicionada, privilégio e diagnóstico. | `sql/05_metadados.sql`, Q00–Q09, V01, TI01–TI03, PA01–PA06, TV01–TV04 e PC01. |

Q está em `sql/verificacoes_estrutura.sql`. P está em `sql/verificacoes_populacao.sql`. V está em `sql/04_verificacoes.sql`. TV, TI, PA e PC estão em `testes/`. A [ordem de execução](ordem_execucao.md) especifica a coleta mínima e a localização das novas evidências.
