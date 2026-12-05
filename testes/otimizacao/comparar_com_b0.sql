-- Uso interno no comparador. Requer as tabelas temporárias de referencia_b0.sql.
WITH
i01_atual AS (
    SELECT ROW_NUMBER() OVER (ORDER BY q.id_edicao) AS ordem_resultado, q.*
    FROM (
        SELECT v.nome AS evento,e.id_edicao,e.designacao,COUNT(i.id_inscricao) AS total
        FROM public.evento v
        JOIN public.edicao e ON e.id_evento = v.id_evento
        LEFT JOIN public.inscricao i ON i.id_edicao = e.id_edicao
        WHERE v.id_evento=1
        GROUP BY v.nome,e.id_edicao,e.designacao
        ORDER BY e.id_edicao
    ) q
),
i01_dif AS (
    (SELECT * FROM m2_ref_i01 EXCEPT ALL SELECT * FROM i01_atual)
    UNION ALL
    (SELECT * FROM i01_atual EXCEPT ALL SELECT * FROM m2_ref_i01)
),
i03_atual AS (
    SELECT ROW_NUMBER() OVER (ORDER BY q.bruto DESC,q.id_evento) AS ordem_resultado, q.*
    FROM (
        SELECT v.id_evento,v.nome AS evento,SUM(i.valor_contratado) AS bruto
        FROM public.evento v
        JOIN public.edicao e ON e.id_evento = v.id_evento
        JOIN public.inscricao i ON i.id_edicao = e.id_edicao
        WHERE i.situacao='PAGA'
        GROUP BY v.id_evento,v.nome
        ORDER BY bruto DESC,v.id_evento
    ) q
),
i03_dif AS (
    (SELECT * FROM m2_ref_i03 EXCEPT ALL SELECT * FROM i03_atual)
    UNION ALL
    (SELECT * FROM i03_atual EXCEPT ALL SELECT * FROM m2_ref_i03)
),
i04_atual AS (
    SELECT ROW_NUMBER() OVER (ORDER BY q.valor_pendente DESC,q.categoria) AS ordem_resultado, q.*
    FROM (
        SELECT e.id_edicao,c.nome AS categoria,COUNT(*) AS total,SUM(i.valor_contratado) AS valor_pendente
        FROM public.edicao e
        JOIN public.inscricao i ON i.id_edicao = e.id_edicao
        JOIN public.categoria c ON c.id_categoria = i.id_categoria
        WHERE e.id_edicao=1 AND i.situacao='PENDENTE'
        GROUP BY e.id_edicao,c.nome
        ORDER BY valor_pendente DESC,c.nome
    ) q
),
i04_dif AS (
    (SELECT * FROM m2_ref_i04 EXCEPT ALL SELECT * FROM i04_atual)
    UNION ALL
    (SELECT * FROM i04_atual EXCEPT ALL SELECT * FROM m2_ref_i04)
),
i06_atual AS (
    SELECT ROW_NUMBER() OVER (ORDER BY q.dia) AS ordem_resultado, q.*
    FROM (
        SELECT v.nome AS evento,e.id_edicao,i.data_inscricao AS dia,COUNT(*) AS total
        FROM public.evento v
        JOIN public.edicao e ON e.id_evento = v.id_evento
        JOIN public.inscricao i ON i.id_edicao = e.id_edicao
        WHERE e.id_edicao=1 AND i.data_inscricao BETWEEN DATE '2022-01-05' AND DATE '2022-01-31'
        GROUP BY v.nome,e.id_edicao,i.data_inscricao
        ORDER BY dia
    ) q
),
i06_dif AS (
    (SELECT * FROM m2_ref_i06 EXCEPT ALL SELECT * FROM i06_atual)
    UNION ALL
    (SELECT * FROM i06_atual EXCEPT ALL SELECT * FROM m2_ref_i06)
),
i09_atual AS (
    SELECT ROW_NUMBER() OVER (ORDER BY q.diferenca DESC,q.id_edicao) AS ordem_resultado, q.*
    FROM (
        SELECT e.id_edicao,c.nome AS categoria,COUNT(*) AS contratos,
               SUM(c.preco_vigente-i.valor_contratado) AS diferenca
        FROM public.edicao e
        JOIN public.inscricao i ON i.id_edicao = e.id_edicao
        JOIN public.categoria c ON c.id_categoria = i.id_categoria
        WHERE c.id_categoria=1 AND i.valor_contratado<c.preco_vigente
        GROUP BY e.id_edicao,c.nome
        ORDER BY diferenca DESC,e.id_edicao
    ) q
),
i09_dif AS (
    (SELECT * FROM m2_ref_i09 EXCEPT ALL SELECT * FROM i09_atual)
    UNION ALL
    (SELECT * FROM i09_atual EXCEPT ALL SELECT * FROM m2_ref_i09)
),
i12_atual AS (
    SELECT ROW_NUMBER() OVER (ORDER BY q.id_evento) AS ordem_resultado, q.*
    FROM (
        SELECT i.id_participante,v.id_evento,v.nome AS evento,COUNT(*) AS total
        FROM public.evento v
        JOIN public.edicao e ON e.id_evento = v.id_evento
        JOIN public.inscricao i ON i.id_edicao = e.id_edicao
        WHERE i.id_participante=1
        GROUP BY i.id_participante,v.id_evento,v.nome
        ORDER BY v.id_evento
    ) q
),
i12_dif AS (
    (SELECT * FROM m2_ref_i12 EXCEPT ALL SELECT * FROM i12_atual)
    UNION ALL
    (SELECT * FROM i12_atual EXCEPT ALL SELECT * FROM m2_ref_i12)
),
i16_atual AS (
    SELECT ROW_NUMBER() OVER (ORDER BY q.categoria,q.situacao) AS ordem_resultado, q.*
    FROM (
        SELECT e.id_edicao,c.nome AS categoria,i.situacao,COUNT(*) AS total
        FROM public.edicao e
        JOIN public.inscricao i ON i.id_edicao = e.id_edicao
        JOIN public.categoria c ON c.id_categoria = i.id_categoria
        WHERE e.id_edicao=1
        GROUP BY e.id_edicao,c.nome,i.situacao
        ORDER BY c.nome,i.situacao
    ) q
),
i16_dif AS (
    (SELECT * FROM m2_ref_i16 EXCEPT ALL SELECT * FROM i16_atual)
    UNION ALL
    (SELECT * FROM i16_atual EXCEPT ALL SELECT * FROM m2_ref_i16)
),
i17_atual AS (
    SELECT ROW_NUMBER() OVER (ORDER BY q.abertura_inscricoes,q.id_edicao) AS ordem_resultado, q.*
    FROM (
        SELECT v.nome AS evento,e.id_edicao,e.designacao,e.abertura_inscricoes
        FROM public.evento v
        JOIN public.edicao e ON e.id_evento = v.id_evento
        LEFT JOIN public.inscricao i ON i.id_edicao = e.id_edicao
        GROUP BY v.nome,e.id_edicao,e.designacao,e.abertura_inscricoes
        HAVING COUNT(i.id_inscricao)=0
        ORDER BY e.abertura_inscricoes,e.id_edicao
    ) q
),
i17_dif AS (
    (SELECT * FROM m2_ref_i17 EXCEPT ALL SELECT * FROM i17_atual)
    UNION ALL
    (SELECT * FROM i17_atual EXCEPT ALL SELECT * FROM m2_ref_i17)
),
i20_atual AS (
    SELECT ROW_NUMBER() OVER (ORDER BY q.posicao) AS ordem_resultado, q.*
    FROM (
        SELECT v.nome AS evento,e.id_edicao,i.id_inscricao,i.data_inscricao,i.valor_contratado,
               ROW_NUMBER() OVER (ORDER BY i.data_inscricao,i.id_inscricao) AS posicao
        FROM public.evento v
        JOIN public.edicao e ON e.id_evento = v.id_evento
        JOIN public.inscricao i ON i.id_edicao = e.id_edicao
        WHERE e.id_edicao=2 AND i.situacao='PENDENTE'
        ORDER BY posicao
    ) q
),
i20_dif AS (
    (SELECT * FROM m2_ref_i20 EXCEPT ALL SELECT * FROM i20_atual)
    UNION ALL
    (SELECT * FROM i20_atual EXCEPT ALL SELECT * FROM m2_ref_i20)
),
i26_atual AS (
    SELECT ROW_NUMBER() OVER (ORDER BY q.edicoes DESC,q.id_evento,q.categoria) AS ordem_resultado, q.*
    FROM (
        SELECT v.id_evento,v.nome AS evento,c.nome AS categoria,COUNT(DISTINCT e.id_edicao) AS edicoes
        FROM public.evento v
        JOIN public.edicao e ON e.id_evento = v.id_evento
        JOIN public.inscricao i ON i.id_edicao = e.id_edicao
        JOIN public.categoria c ON c.id_categoria = i.id_categoria
        GROUP BY v.id_evento,v.nome,c.nome
        HAVING COUNT(DISTINCT e.id_edicao)>=3
        ORDER BY edicoes DESC,v.id_evento,c.nome
    ) q
),
i26_dif AS (
    (SELECT * FROM m2_ref_i26 EXCEPT ALL SELECT * FROM i26_atual)
    UNION ALL
    (SELECT * FROM i26_atual EXCEPT ALL SELECT * FROM m2_ref_i26)
),
a01_atual AS (
    SELECT ROW_NUMBER() OVER (ORDER BY q.dia) AS ordem_resultado, q.*
    FROM (
        SELECT v.nome AS evento,e.id_edicao,i.data_inscricao AS dia,COUNT(*) AS novas,
               SUM(COUNT(*)) OVER (ORDER BY i.data_inscricao ROWS UNBOUNDED PRECEDING) AS acumulado
        FROM public.evento v
        JOIN public.edicao e ON e.id_evento = v.id_evento
        JOIN public.inscricao i ON i.id_edicao = e.id_edicao
        WHERE e.id_edicao=1
        GROUP BY v.nome,e.id_edicao,i.data_inscricao
        ORDER BY dia
    ) q
),
a01_dif AS (
    (SELECT * FROM m2_ref_a01 EXCEPT ALL SELECT * FROM a01_atual)
    UNION ALL
    (SELECT * FROM a01_atual EXCEPT ALL SELECT * FROM m2_ref_a01)
),
a02_atual AS (
    SELECT ROW_NUMBER() OVER (ORDER BY q.id_evento,q.data_inicio,q.id_edicao) AS ordem_resultado, q.*
    FROM (
        SELECT v.id_evento,v.nome AS evento,e.id_edicao,e.data_inicio,COUNT(i.id_inscricao) AS total,
               COUNT(i.id_inscricao)-LAG(COUNT(i.id_inscricao)) OVER (
                   PARTITION BY v.id_evento ORDER BY e.data_inicio,e.id_edicao
               ) AS variacao
        FROM public.evento v
        JOIN public.edicao e ON e.id_evento = v.id_evento
        LEFT JOIN public.inscricao i ON i.id_edicao = e.id_edicao
        GROUP BY v.id_evento,v.nome,e.id_edicao,e.data_inicio
        ORDER BY v.id_evento,e.data_inicio,e.id_edicao
    ) q
),
a02_dif AS (
    (SELECT * FROM m2_ref_a02 EXCEPT ALL SELECT * FROM a02_atual)
    UNION ALL
    (SELECT * FROM a02_atual EXCEPT ALL SELECT * FROM m2_ref_a02)
),
a03_atual AS (
    SELECT ROW_NUMBER() OVER (ORDER BY q.id_edicao,q.categoria) AS ordem_resultado, q.*
    FROM (
        SELECT t.id_edicao,t.categoria,t.valor_pendente,t.pendentes
        FROM (
            SELECT e.id_edicao,c.nome AS categoria,SUM(i.valor_contratado) AS valor_pendente,
                   COUNT(*) AS pendentes,
                   DENSE_RANK() OVER (PARTITION BY e.id_edicao ORDER BY SUM(i.valor_contratado) DESC) AS posicao
            FROM public.edicao e
            JOIN public.inscricao i ON i.id_edicao = e.id_edicao
            JOIN public.categoria c ON c.id_categoria = i.id_categoria
            WHERE i.situacao='PENDENTE'
            GROUP BY e.id_edicao,c.nome
        ) t
        WHERE t.posicao=1
        ORDER BY t.id_edicao,t.categoria
    ) q
),
a03_dif AS (
    (SELECT * FROM m2_ref_a03 EXCEPT ALL SELECT * FROM a03_atual)
    UNION ALL
    (SELECT * FROM a03_atual EXCEPT ALL SELECT * FROM m2_ref_a03)
),
a04_atual AS (
    SELECT ROW_NUMBER() OVER (ORDER BY q.inscricoes DESC,q.canal NULLS LAST) AS ordem_resultado, q.*
    FROM (
        SELECT v.nome AS evento,i.canal_divulgacao AS canal,COUNT(*) AS inscricoes,
               SUM(COUNT(*)) OVER () AS total_evento,
               100.00*COUNT(*)/SUM(COUNT(*)) OVER () AS percentual
        FROM public.evento v
        JOIN public.edicao e ON e.id_evento = v.id_evento
        JOIN public.inscricao i ON i.id_edicao = e.id_edicao
        WHERE v.id_evento=1
        GROUP BY v.nome,i.canal_divulgacao
        ORDER BY inscricoes DESC,canal
    ) q
),
a04_dif AS (
    (SELECT * FROM m2_ref_a04 EXCEPT ALL SELECT * FROM a04_atual)
    UNION ALL
    (SELECT * FROM a04_atual EXCEPT ALL SELECT * FROM m2_ref_a04)
),
a06_atual AS (
    SELECT ROW_NUMBER() OVER (ORDER BY q.total DESC,q.id_edicao) AS ordem_resultado, q.*
    FROM (
        SELECT t.evento,t.id_edicao,t.total,t.media_ano
        FROM (
            SELECT v.nome AS evento,e.id_edicao,COUNT(i.id_inscricao) AS total,
                   AVG(COUNT(i.id_inscricao)) OVER () AS media_ano
            FROM public.evento v
            JOIN public.edicao e ON e.id_evento = v.id_evento
            LEFT JOIN public.inscricao i ON i.id_edicao = e.id_edicao
            WHERE e.data_inicio BETWEEN DATE '2022-01-01' AND DATE '2022-12-31'
            GROUP BY v.nome,e.id_edicao
        ) t
        WHERE t.total>t.media_ano
        ORDER BY t.total DESC,t.id_edicao
    ) q
),
a06_dif AS (
    (SELECT * FROM m2_ref_a06 EXCEPT ALL SELECT * FROM a06_atual)
    UNION ALL
    (SELECT * FROM a06_atual EXCEPT ALL SELECT * FROM m2_ref_a06)
),
a08_atual AS (
    SELECT ROW_NUMBER() OVER (ORDER BY q.posicao) AS ordem_resultado, q.*
    FROM (
        SELECT t.id_evento,t.evento,t.bruto,t.bruto_geral,
               100.00*t.bruto/t.bruto_geral AS participacao,t.posicao
        FROM (
            SELECT v.id_evento,v.nome AS evento,SUM(i.valor_contratado) AS bruto,
                   SUM(SUM(i.valor_contratado)) OVER () AS bruto_geral,
                   ROW_NUMBER() OVER (ORDER BY SUM(i.valor_contratado) DESC,v.id_evento) AS posicao
            FROM public.evento v
            JOIN public.edicao e ON e.id_evento = v.id_evento
            JOIN public.inscricao i ON i.id_edicao = e.id_edicao
            WHERE i.situacao='PAGA'
            GROUP BY v.id_evento,v.nome
        ) t
        WHERE t.posicao<=10
        ORDER BY t.posicao
    ) q
),
a08_dif AS (
    (SELECT * FROM m2_ref_a08 EXCEPT ALL SELECT * FROM a08_atual)
    UNION ALL
    (SELECT * FROM a08_atual EXCEPT ALL SELECT * FROM m2_ref_a08)
),
a12_atual AS (
    SELECT ROW_NUMBER() OVER (ORDER BY q.categoria) AS ordem_resultado, q.*
    FROM (
        SELECT t.id_edicao,t.categoria,t.id_inscricao,t.dia,t.contratado,t.vigente
        FROM (
            SELECT e.id_edicao,c.nome AS categoria,i.id_inscricao,i.data_inscricao AS dia,
                   i.valor_contratado AS contratado,c.preco_vigente AS vigente,
                   ROW_NUMBER() OVER (PARTITION BY c.id_categoria ORDER BY i.data_inscricao,i.id_inscricao) AS ordem
            FROM public.edicao e
            JOIN public.inscricao i ON i.id_edicao = e.id_edicao
            JOIN public.categoria c ON c.id_categoria = i.id_categoria
            WHERE e.id_edicao=1
        ) t
        WHERE t.ordem=1
        ORDER BY t.categoria
    ) q
),
a12_dif AS (
    (SELECT * FROM m2_ref_a12 EXCEPT ALL SELECT * FROM a12_atual)
    UNION ALL
    (SELECT * FROM a12_atual EXCEPT ALL SELECT * FROM m2_ref_a12)
),
a13_atual AS (
    SELECT ROW_NUMBER() OVER (ORDER BY q.id_evento,q.id_categoria) AS ordem_resultado, q.*
    FROM (
        SELECT t.id_evento,t.evento,t.id_categoria,t.categoria,t.inscricoes,t.pagas,t.percentual_pago
        FROM (
            SELECT v.id_evento,v.nome AS evento,c.id_categoria,c.nome AS categoria,
                   COUNT(*) AS inscricoes,COUNT(CASE WHEN i.situacao='PAGA' THEN 1 END) AS pagas,
                   100.00*COUNT(CASE WHEN i.situacao='PAGA' THEN 1 END)/COUNT(*) AS percentual_pago,
                   DENSE_RANK() OVER (
                       PARTITION BY v.id_evento
                       ORDER BY 100.00*COUNT(CASE WHEN i.situacao='PAGA' THEN 1 END)/COUNT(*) DESC
                   ) AS posicao
            FROM public.evento v
            JOIN public.edicao e ON e.id_evento = v.id_evento
            JOIN public.inscricao i ON i.id_edicao = e.id_edicao
            JOIN public.categoria c ON c.id_categoria = i.id_categoria
            GROUP BY v.id_evento,v.nome,c.id_categoria,c.nome
        ) t
        WHERE t.posicao=1
        ORDER BY t.id_evento,t.id_categoria
    ) q
),
a13_dif AS (
    (SELECT * FROM m2_ref_a13 EXCEPT ALL SELECT * FROM a13_atual)
    UNION ALL
    (SELECT * FROM a13_atual EXCEPT ALL SELECT * FROM m2_ref_a13)
),
a16_atual AS (
    SELECT ROW_NUMBER() OVER (ORDER BY q.pendencias DESC,q.id_evento,q.id_participante) AS ordem_resultado, q.*
    FROM (
        SELECT i.id_participante,v.id_evento,v.nome AS evento,COUNT(DISTINCT EXTRACT(YEAR FROM e.data_inicio)) AS anos,
               COUNT(CASE WHEN i.situacao='PENDENTE' THEN 1 END) AS pendencias
        FROM public.evento v
        JOIN public.edicao e ON e.id_evento=v.id_evento
        JOIN public.inscricao i ON i.id_edicao=e.id_edicao
        GROUP BY i.id_participante,v.id_evento,v.nome
        HAVING COUNT(DISTINCT EXTRACT(YEAR FROM e.data_inicio))>1
           AND EXISTS (
               SELECT 1 FROM public.inscricao ip JOIN public.edicao ep ON ep.id_edicao=ip.id_edicao
               WHERE ip.id_participante=i.id_participante AND ep.id_evento=v.id_evento AND ip.situacao='PENDENTE'
           )
        ORDER BY pendencias DESC,v.id_evento,i.id_participante
    ) q
),
a16_dif AS (
    (SELECT * FROM m2_ref_a16 EXCEPT ALL SELECT * FROM a16_atual)
    UNION ALL
    (SELECT * FROM a16_atual EXCEPT ALL SELECT * FROM m2_ref_a16)
),
a18_atual AS (
    SELECT ROW_NUMBER() OVER (ORDER BY q.bruto_por_inscricao DESC,q.id_edicao) AS ordem_resultado, q.*
    FROM (
        SELECT v.nome AS evento,e.id_edicao,COUNT(*) AS inscricoes,
               SUM(CASE WHEN i.situacao='PAGA' THEN i.valor_contratado ELSE 0 END) AS bruto,
               SUM(CASE WHEN i.situacao='PAGA' THEN i.valor_contratado ELSE 0 END)/COUNT(*) AS bruto_por_inscricao
        FROM public.evento v
        JOIN public.edicao e ON e.id_evento = v.id_evento
        JOIN public.inscricao i ON i.id_edicao = e.id_edicao
        GROUP BY v.nome,e.id_edicao
        HAVING SUM(CASE WHEN i.situacao='PAGA' THEN i.valor_contratado ELSE 0 END)/COUNT(*) >
               (SELECT SUM(CASE WHEN situacao='PAGA' THEN valor_contratado ELSE 0 END)/COUNT(*) FROM public.inscricao)
        ORDER BY bruto_por_inscricao DESC,e.id_edicao
    ) q
),
a18_dif AS (
    (SELECT * FROM m2_ref_a18 EXCEPT ALL SELECT * FROM a18_atual)
    UNION ALL
    (SELECT * FROM a18_atual EXCEPT ALL SELECT * FROM m2_ref_a18)
),
verificacao AS (
    SELECT 'I01' AS consulta,COUNT(*) AS diferencas FROM i01_dif
    UNION ALL
    SELECT 'I03' AS consulta,COUNT(*) AS diferencas FROM i03_dif
    UNION ALL
    SELECT 'I04' AS consulta,COUNT(*) AS diferencas FROM i04_dif
    UNION ALL
    SELECT 'I06' AS consulta,COUNT(*) AS diferencas FROM i06_dif
    UNION ALL
    SELECT 'I09' AS consulta,COUNT(*) AS diferencas FROM i09_dif
    UNION ALL
    SELECT 'I12' AS consulta,COUNT(*) AS diferencas FROM i12_dif
    UNION ALL
    SELECT 'I16' AS consulta,COUNT(*) AS diferencas FROM i16_dif
    UNION ALL
    SELECT 'I17' AS consulta,COUNT(*) AS diferencas FROM i17_dif
    UNION ALL
    SELECT 'I20' AS consulta,COUNT(*) AS diferencas FROM i20_dif
    UNION ALL
    SELECT 'I26' AS consulta,COUNT(*) AS diferencas FROM i26_dif
    UNION ALL
    SELECT 'A01' AS consulta,COUNT(*) AS diferencas FROM a01_dif
    UNION ALL
    SELECT 'A02' AS consulta,COUNT(*) AS diferencas FROM a02_dif
    UNION ALL
    SELECT 'A03' AS consulta,COUNT(*) AS diferencas FROM a03_dif
    UNION ALL
    SELECT 'A04' AS consulta,COUNT(*) AS diferencas FROM a04_dif
    UNION ALL
    SELECT 'A06' AS consulta,COUNT(*) AS diferencas FROM a06_dif
    UNION ALL
    SELECT 'A08' AS consulta,COUNT(*) AS diferencas FROM a08_dif
    UNION ALL
    SELECT 'A12' AS consulta,COUNT(*) AS diferencas FROM a12_dif
    UNION ALL
    SELECT 'A13' AS consulta,COUNT(*) AS diferencas FROM a13_dif
    UNION ALL
    SELECT 'A16' AS consulta,COUNT(*) AS diferencas FROM a16_dif
    UNION ALL
    SELECT 'A18' AS consulta,COUNT(*) AS diferencas FROM a18_dif
)
SELECT consulta,diferencas,CASE WHEN diferencas=0 THEN 'IGUAL' ELSE 'DIVERGIU' END AS resultado
FROM verificacao ORDER BY consulta;
