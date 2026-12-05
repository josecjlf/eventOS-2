# EventOS - Marco 2 (OCRA)

Projeto da disciplina MATA60 (Bancos de Dados), UFBA. Esta é a segunda entrega do EventOS. O banco administra eventos, edições, categorias globais, participantes e inscrições. O Marco 2 reaproveita o MER em Peter Chen exportado no BrModelo, a estrutura física e as regras vigentes do Marco 1. A revisão explicita chaves e dependências, amplia a cobertura da carga sintética e separa os perfis de acesso. A entrega inclui 50 consultas gerenciais e o estudo de otimização de 20 delas.

## Relatório e artefatos

- [Relatório OCRA](relatorio/relatorio_ocra.pdf), com resultados, anexos e tutorial.
- [Plano de readequação](docs/plano_readequacao.md) e [mudanças aplicadas](docs/readequacoes.md).
- [MER do BrModelo](modelos/mer_brmodelo_marco2.png), [diagrama lógico](modelos/modelo_logico.png), [especificação relacional](modelos/modelo_logico.md) e [normalização](docs/dependencias_funcionais.md).
- [Catálogo das 50 consultas](docs/catalogo_consultas.md), [seleção das 20](docs/selecao_otimizacao.md) e [reescritas algébricas](docs/algebra_relacional.md).
- [Resultados de desempenho](docs/resultados_desempenho.md) e [logs e CSVs](evidencias/desempenho/README.md).

## Reprodução

Use PostgreSQL 17 e pgAdmin 4 Desktop com Query Tool e PSQL Tool. Todos os caminhos de execução partem da raiz `eventOS-2/`.

1. Crie uma base vazia e siga a [ordem de implantação](docs/ordem_execucao.md). Execute [estrutura](sql/01_estrutura.sql) e [carga](sql/02_carga.sql) nessa ordem. O bloco P00 de [verificações de população](sql/verificacoes_populacao.sql) lista as cinco contagens esperadas.
2. Use os [cinco lotes de validação funcional](docs/validacao_consultas.md) para as consultas. Os testes de acessos são executados em base de teste com os [papéis preparados no pgAdmin](docs/acessos.md).
3. Para o experimento, crie a base descartável `eventos_marco2_bench` e siga o [protocolo de desempenho](docs/protocolo_desempenho.md). Após a carga, atualize uma vez as estatísticas das cinco tabelas pelo menu de manutenção do pgAdmin, conforme o protocolo. Abra o PSQL Tool conectado a essa base e ajuste o diretório para a raiz deste pacote. Os novos logs vão para `evidencias/reexecucao/`.

Na coleta entregue, foram registradas 1.600 medições válidas e 60 comparações de índices com zero diferenças. A [descrição das evidências](evidencias/README.md) identifica o alcance das demais conferências.
