# Evidências da implantação do Marco 2

O [roteiro de implantação](../docs/ordem_execucao.md) indica os scripts e as expectativas. Caso exporte capturas da implantação e dos retestes, use `implantacao/` e `testes/` neste diretório.

## Validação funcional das consultas

Os cinco lotes do [script de validação](../testes/validacao_consultas.sql) foram conferidos em tela no pgAdmin, com resultado PASSOU para as consultas I01–I30 e A01–A20. O script verifica, para cada consulta, a contagem de linhas e a presença do registro de referência. As grades não foram exportadas. A [coleta de desempenho](desempenho/README.md) possui logs e CSVs. Esses arquivos registram a execução na base revisada e populada. As contagens de P00 e as saídas de retestes de implantação e acessos permanecem sem exportação.
