# Evidências do estudo de desempenho

**Coleta de indexação completa.** Os quatro arquivos `*_lote0_t1.log` registram 1.600 medições válidas na base descartável, além do aquecimento. `preparo_b0.log` e `piloto_b0.log` documentam os passos anteriores. Os CSVs foram derivados dos logs, que permanecem intactos. Consulte [resultados e método de cálculo](../../docs/resultados_desempenho.md).

A cardinalidade foi conferida nos planos. O [log de equivalência entre cenários](equivalencia_indices.log) registra 60 resultados `IGUAL`, todos com zero diferenças, e `ROLLBACK` no final. A comparação entre as consultas originais e as reescritas foi conferida em tela no pgAdmin. A grade mostrou IGUAL nas 20 linhas e não foi exportada.
