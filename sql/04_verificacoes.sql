-- V01: diagnóstico consolidado. Zero linhas. A consulta só detecta inconsistências.
SELECT 'JANELA_INSCRICAO' AS regra, i.id_inscricao AS id_afetado
FROM inscricao i JOIN edicao e ON e.id_edicao=i.id_edicao
WHERE i.data_inscricao < e.abertura_inscricoes OR i.data_inscricao > e.fechamento_inscricoes
UNION ALL
SELECT 'FK_INSCRICAO',i.id_inscricao
FROM inscricao i
LEFT JOIN categoria c ON c.id_categoria=i.id_categoria
LEFT JOIN edicao e ON e.id_edicao=i.id_edicao
LEFT JOIN participante p ON p.id_participante=i.id_participante
WHERE c.id_categoria IS NULL OR e.id_edicao IS NULL OR p.id_participante IS NULL
UNION ALL
SELECT 'FK_EDICAO',e.id_edicao
FROM edicao e LEFT JOIN evento v ON v.id_evento=e.id_evento
WHERE v.id_evento IS NULL
UNION ALL
SELECT 'DUPLICIDADE_PESSOA_EDICAO',MIN(id_inscricao)
FROM inscricao GROUP BY id_participante,id_edicao HAVING COUNT(*)>1
UNION ALL
SELECT 'DOMINIO_INSCRICAO',id_inscricao
FROM inscricao
WHERE valor_contratado<=0 OR situacao NOT IN ('PENDENTE','PAGA','CANCELADA')
   OR (canal_divulgacao IS NOT NULL
       AND canal_divulgacao NOT IN ('SITE_EVENTO','REDE_SOCIAL','EMAIL','INDICACAO','OUTRO'))
ORDER BY regra,id_afetado;

-- V05: amostra na edição 1; três contratos Estudante de 100, um de 120, dois Geral de 150.
SELECT i.id_inscricao,i.id_edicao,c.nome AS categoria,i.data_inscricao,i.valor_contratado,c.preco_vigente,i.situacao FROM inscricao i
JOIN categoria c ON c.id_categoria=i.id_categoria
WHERE i.id_inscricao IN (1,2501,5001,7501,10001,12000) ORDER BY i.id_inscricao;
-- V06: estado atual, sem reconstruir passado.
SELECT situacao,COUNT(*) AS quantidade,SUM(valor_contratado) AS valor_contratado_total FROM inscricao GROUP BY situacao ORDER BY situacao;
