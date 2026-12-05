-- Execute o arquivo inteiro como proprietário na base de teste populada.
-- EXCEPT ALL nos dois sentidos conserva multiplicidade e compara NULL como no SQL de conjuntos.
-- A numeração inclui a chave de ordenação determinística de cada saída.
WITH
i01_original AS (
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
i01_algebra AS (
    SELECT ROW_NUMBER() OVER (ORDER BY q.id_edicao) AS ordem_resultado, q.*
    FROM (
        SELECT v.nome AS evento,e.id_edicao,e.designacao,
               (SELECT COUNT(*) FROM public.inscricao i WHERE i.id_edicao=e.id_edicao) AS total
        FROM public.evento v
        JOIN public.edicao e ON e.id_evento=v.id_evento
        WHERE v.id_evento=1
        ORDER BY e.id_edicao
    ) q
),
i01_dif AS (
    (SELECT * FROM i01_original EXCEPT ALL SELECT * FROM i01_algebra)
    UNION ALL
    (SELECT * FROM i01_algebra EXCEPT ALL SELECT * FROM i01_original)
),
i03_original AS (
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
i03_algebra AS (
    SELECT ROW_NUMBER() OVER (ORDER BY q.bruto DESC,q.id_evento) AS ordem_resultado, q.*
    FROM (
        WITH bruto_edicao AS (
            SELECT id_edicao,SUM(valor_contratado) AS bruto
            FROM public.inscricao WHERE situacao='PAGA'
            GROUP BY id_edicao
        )
        SELECT v.id_evento,v.nome AS evento,SUM(b.bruto) AS bruto
        FROM bruto_edicao b
        JOIN public.edicao e ON e.id_edicao=b.id_edicao
        JOIN public.evento v ON v.id_evento=e.id_evento
        GROUP BY v.id_evento,v.nome
        ORDER BY bruto DESC,v.id_evento
    ) q
),
i03_dif AS (
    (SELECT * FROM i03_original EXCEPT ALL SELECT * FROM i03_algebra)
    UNION ALL
    (SELECT * FROM i03_algebra EXCEPT ALL SELECT * FROM i03_original)
),
i04_original AS (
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
i04_algebra AS (
    SELECT ROW_NUMBER() OVER (ORDER BY q.valor_pendente DESC,q.categoria) AS ordem_resultado, q.*
    FROM (
        WITH pendencias AS (
            SELECT id_edicao,id_categoria,COUNT(*) AS total,SUM(valor_contratado) AS valor_pendente
            FROM public.inscricao WHERE id_edicao=1 AND situacao='PENDENTE'
            GROUP BY id_edicao,id_categoria
        )
        SELECT e.id_edicao,c.nome AS categoria,p.total,p.valor_pendente
        FROM pendencias p
        JOIN public.edicao e ON e.id_edicao=p.id_edicao
        JOIN public.categoria c ON c.id_categoria=p.id_categoria
        ORDER BY p.valor_pendente DESC,c.nome
    ) q
),
i04_dif AS (
    (SELECT * FROM i04_original EXCEPT ALL SELECT * FROM i04_algebra)
    UNION ALL
    (SELECT * FROM i04_algebra EXCEPT ALL SELECT * FROM i04_original)
),
i06_original AS (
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
i06_algebra AS (
    SELECT ROW_NUMBER() OVER (ORDER BY q.dia) AS ordem_resultado, q.*
    FROM (
        WITH dias AS (
            SELECT id_edicao,data_inscricao AS dia,COUNT(*) AS total
            FROM public.inscricao
            WHERE id_edicao=1 AND data_inscricao BETWEEN DATE '2022-01-05' AND DATE '2022-01-31'
            GROUP BY id_edicao,data_inscricao
        )
        SELECT v.nome AS evento,e.id_edicao,d.dia,d.total
        FROM dias d
        JOIN public.edicao e ON e.id_edicao=d.id_edicao
        JOIN public.evento v ON v.id_evento=e.id_evento
        ORDER BY d.dia
    ) q
),
i06_dif AS (
    (SELECT * FROM i06_original EXCEPT ALL SELECT * FROM i06_algebra)
    UNION ALL
    (SELECT * FROM i06_algebra EXCEPT ALL SELECT * FROM i06_original)
),
i09_original AS (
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
i09_algebra AS (
    SELECT ROW_NUMBER() OVER (ORDER BY q.diferenca DESC,q.id_edicao) AS ordem_resultado, q.*
    FROM (
        WITH contratos_anteriores AS (
            SELECT i.id_edicao,c.nome AS categoria,COUNT(*) AS contratos,
                   SUM(c.preco_vigente-i.valor_contratado) AS diferenca
            FROM public.categoria c
            JOIN public.inscricao i ON i.id_categoria=c.id_categoria
            WHERE c.id_categoria=1 AND i.valor_contratado<c.preco_vigente
            GROUP BY i.id_edicao,c.nome
        )
        SELECT e.id_edicao,a.categoria,a.contratos,a.diferenca
        FROM contratos_anteriores a
        JOIN public.edicao e ON e.id_edicao=a.id_edicao
        ORDER BY a.diferenca DESC,e.id_edicao
    ) q
),
i09_dif AS (
    (SELECT * FROM i09_original EXCEPT ALL SELECT * FROM i09_algebra)
    UNION ALL
    (SELECT * FROM i09_algebra EXCEPT ALL SELECT * FROM i09_original)
),
i12_original AS (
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
i12_algebra AS (
    SELECT ROW_NUMBER() OVER (ORDER BY q.id_evento) AS ordem_resultado, q.*
    FROM (
        WITH inscricoes_evento AS (
            SELECT i.id_participante,e.id_evento,COUNT(*) AS total
            FROM public.inscricao i
            JOIN public.edicao e ON e.id_edicao=i.id_edicao
            WHERE i.id_participante=1
            GROUP BY i.id_participante,e.id_evento
        )
        SELECT a.id_participante,v.id_evento,v.nome AS evento,a.total
        FROM inscricoes_evento a
        JOIN public.evento v ON v.id_evento=a.id_evento
        ORDER BY v.id_evento
    ) q
),
i12_dif AS (
    (SELECT * FROM i12_original EXCEPT ALL SELECT * FROM i12_algebra)
    UNION ALL
    (SELECT * FROM i12_algebra EXCEPT ALL SELECT * FROM i12_original)
),
i16_original AS (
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
i16_algebra AS (
    SELECT ROW_NUMBER() OVER (ORDER BY q.categoria,q.situacao) AS ordem_resultado, q.*
    FROM (
        WITH distribuicao AS (
            SELECT id_edicao,id_categoria,situacao,COUNT(*) AS total
            FROM public.inscricao WHERE id_edicao=1
            GROUP BY id_edicao,id_categoria,situacao
        )
        SELECT e.id_edicao,c.nome AS categoria,d.situacao,d.total
        FROM distribuicao d
        JOIN public.edicao e ON e.id_edicao=d.id_edicao
        JOIN public.categoria c ON c.id_categoria=d.id_categoria
        ORDER BY c.nome,d.situacao
    ) q
),
i16_dif AS (
    (SELECT * FROM i16_original EXCEPT ALL SELECT * FROM i16_algebra)
    UNION ALL
    (SELECT * FROM i16_algebra EXCEPT ALL SELECT * FROM i16_original)
),
i17_original AS (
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
i17_algebra AS (
    SELECT ROW_NUMBER() OVER (ORDER BY q.abertura_inscricoes,q.id_edicao) AS ordem_resultado, q.*
    FROM (
        SELECT v.nome AS evento,e.id_edicao,e.designacao,e.abertura_inscricoes
        FROM public.edicao e
        JOIN public.evento v ON v.id_evento=e.id_evento
        WHERE NOT EXISTS (
            SELECT 1 FROM public.inscricao i WHERE i.id_edicao=e.id_edicao
        )
        ORDER BY e.abertura_inscricoes,e.id_edicao
    ) q
),
i17_dif AS (
    (SELECT * FROM i17_original EXCEPT ALL SELECT * FROM i17_algebra)
    UNION ALL
    (SELECT * FROM i17_algebra EXCEPT ALL SELECT * FROM i17_original)
),
i20_original AS (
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
i20_algebra AS (
    SELECT ROW_NUMBER() OVER (ORDER BY q.posicao) AS ordem_resultado, q.*
    FROM (
        WITH fila AS (
            SELECT id_edicao,id_inscricao,data_inscricao,valor_contratado,
                   ROW_NUMBER() OVER (ORDER BY data_inscricao,id_inscricao) AS posicao
            FROM public.inscricao
            WHERE id_edicao=2 AND situacao='PENDENTE'
        )
        SELECT v.nome AS evento,e.id_edicao,f.id_inscricao,f.data_inscricao,f.valor_contratado,f.posicao
        FROM fila f
        JOIN public.edicao e ON e.id_edicao=f.id_edicao
        JOIN public.evento v ON v.id_evento=e.id_evento
        ORDER BY f.posicao
    ) q
),
i20_dif AS (
    (SELECT * FROM i20_original EXCEPT ALL SELECT * FROM i20_algebra)
    UNION ALL
    (SELECT * FROM i20_algebra EXCEPT ALL SELECT * FROM i20_original)
),
i26_original AS (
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
i26_algebra AS (
    SELECT ROW_NUMBER() OVER (ORDER BY q.edicoes DESC,q.id_evento,q.categoria) AS ordem_resultado, q.*
    FROM (
        WITH adesao AS (
            SELECT DISTINCT id_edicao,id_categoria FROM public.inscricao
        )
        SELECT v.id_evento,v.nome AS evento,c.nome AS categoria,COUNT(*) AS edicoes
        FROM adesao a
        JOIN public.edicao e ON e.id_edicao=a.id_edicao
        JOIN public.evento v ON v.id_evento=e.id_evento
        JOIN public.categoria c ON c.id_categoria=a.id_categoria
        GROUP BY v.id_evento,v.nome,c.nome
        HAVING COUNT(*)>=3
        ORDER BY edicoes DESC,v.id_evento,c.nome
    ) q
),
i26_dif AS (
    (SELECT * FROM i26_original EXCEPT ALL SELECT * FROM i26_algebra)
    UNION ALL
    (SELECT * FROM i26_algebra EXCEPT ALL SELECT * FROM i26_original)
),
a01_original AS (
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
a01_algebra AS (
    SELECT ROW_NUMBER() OVER (ORDER BY q.dia) AS ordem_resultado, q.*
    FROM (
        WITH dias AS (
            SELECT id_edicao,data_inscricao AS dia,COUNT(*) AS novas
            FROM public.inscricao WHERE id_edicao=1
            GROUP BY id_edicao,data_inscricao
        ),
        serie AS (
            SELECT id_edicao,dia,novas,
                   SUM(novas) OVER (ORDER BY dia ROWS UNBOUNDED PRECEDING) AS acumulado
            FROM dias
        )
        SELECT v.nome AS evento,e.id_edicao,s.dia,s.novas,s.acumulado
        FROM serie s
        JOIN public.edicao e ON e.id_edicao=s.id_edicao
        JOIN public.evento v ON v.id_evento=e.id_evento
        ORDER BY s.dia
    ) q
),
a01_dif AS (
    (SELECT * FROM a01_original EXCEPT ALL SELECT * FROM a01_algebra)
    UNION ALL
    (SELECT * FROM a01_algebra EXCEPT ALL SELECT * FROM a01_original)
),
a02_original AS (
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
a02_algebra AS (
    SELECT ROW_NUMBER() OVER (ORDER BY q.id_evento,q.data_inicio,q.id_edicao) AS ordem_resultado, q.*
    FROM (
        WITH contagem AS (
            SELECT id_edicao,COUNT(*) AS total FROM public.inscricao GROUP BY id_edicao
        ),
        totais AS (
            SELECT e.id_evento,e.id_edicao,e.data_inicio,COALESCE(c.total,0) AS total
            FROM public.edicao e LEFT JOIN contagem c ON c.id_edicao=e.id_edicao
        ),
        evolucao AS (
            SELECT id_evento,id_edicao,data_inicio,total,
                   total-LAG(total) OVER (PARTITION BY id_evento ORDER BY data_inicio,id_edicao) AS variacao
            FROM totais
        )
        SELECT v.id_evento,v.nome AS evento,e.id_edicao,e.data_inicio,e.total,e.variacao
        FROM evolucao e
        JOIN public.evento v ON v.id_evento=e.id_evento
        ORDER BY v.id_evento,e.data_inicio,e.id_edicao
    ) q
),
a02_dif AS (
    (SELECT * FROM a02_original EXCEPT ALL SELECT * FROM a02_algebra)
    UNION ALL
    (SELECT * FROM a02_algebra EXCEPT ALL SELECT * FROM a02_original)
),
a03_original AS (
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
a03_algebra AS (
    SELECT ROW_NUMBER() OVER (ORDER BY q.id_edicao,q.categoria) AS ordem_resultado, q.*
    FROM (
        WITH pendencias AS (
            SELECT id_edicao,id_categoria,SUM(valor_contratado) AS valor_pendente,COUNT(*) AS pendentes
            FROM public.inscricao WHERE situacao='PENDENTE'
            GROUP BY id_edicao,id_categoria
        ),
        ranking AS (
            SELECT id_edicao,id_categoria,valor_pendente,pendentes,
                   DENSE_RANK() OVER (PARTITION BY id_edicao ORDER BY valor_pendente DESC) AS posicao
            FROM pendencias
        )
        SELECT r.id_edicao,c.nome AS categoria,r.valor_pendente,r.pendentes
        FROM ranking r JOIN public.edicao e ON e.id_edicao=r.id_edicao
        JOIN public.categoria c ON c.id_categoria=r.id_categoria
        WHERE r.posicao=1
        ORDER BY r.id_edicao,c.nome
    ) q
),
a03_dif AS (
    (SELECT * FROM a03_original EXCEPT ALL SELECT * FROM a03_algebra)
    UNION ALL
    (SELECT * FROM a03_algebra EXCEPT ALL SELECT * FROM a03_original)
),
a04_original AS (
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
a04_algebra AS (
    SELECT ROW_NUMBER() OVER (ORDER BY q.inscricoes DESC,q.canal NULLS LAST) AS ordem_resultado, q.*
    FROM (
        WITH canais AS (
            SELECT e.id_evento,i.canal_divulgacao AS canal,COUNT(*) AS inscricoes
            FROM public.inscricao i
            JOIN public.edicao e ON e.id_edicao=i.id_edicao
            WHERE e.id_evento=1
            GROUP BY e.id_evento,i.canal_divulgacao
        ),
        participacao AS (
            SELECT id_evento,canal,inscricoes,SUM(inscricoes) OVER () AS total_evento
            FROM canais
        )
        SELECT v.nome AS evento,p.canal,p.inscricoes,p.total_evento,
               100.00*p.inscricoes/p.total_evento AS percentual
        FROM participacao p
        JOIN public.evento v ON v.id_evento=p.id_evento
        ORDER BY p.inscricoes DESC,p.canal
    ) q
),
a04_dif AS (
    (SELECT * FROM a04_original EXCEPT ALL SELECT * FROM a04_algebra)
    UNION ALL
    (SELECT * FROM a04_algebra EXCEPT ALL SELECT * FROM a04_original)
),
a06_original AS (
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
a06_algebra AS (
    SELECT ROW_NUMBER() OVER (ORDER BY q.total DESC,q.id_edicao) AS ordem_resultado, q.*
    FROM (
        WITH edicoes_ano AS (
            SELECT id_edicao,id_evento FROM public.edicao
            WHERE data_inicio BETWEEN DATE '2022-01-01' AND DATE '2022-12-31'
        ),
        adesao AS (
            SELECT i.id_edicao,COUNT(*) AS total FROM public.inscricao i
            WHERE EXISTS (SELECT 1 FROM edicoes_ano e WHERE e.id_edicao=i.id_edicao)
            GROUP BY i.id_edicao
        ),
        totais AS (
            SELECT e.id_edicao,e.id_evento,COALESCE(a.total,0) AS total
            FROM edicoes_ano e LEFT JOIN adesao a ON a.id_edicao=e.id_edicao
        ),
        comparacao AS (
            SELECT id_edicao,id_evento,total,AVG(total) OVER () AS media_ano FROM totais
        )
        SELECT v.nome AS evento,c.id_edicao,c.total,c.media_ano
        FROM comparacao c JOIN public.evento v ON v.id_evento=c.id_evento
        WHERE c.total>c.media_ano
        ORDER BY c.total DESC,c.id_edicao
    ) q
),
a06_dif AS (
    (SELECT * FROM a06_original EXCEPT ALL SELECT * FROM a06_algebra)
    UNION ALL
    (SELECT * FROM a06_algebra EXCEPT ALL SELECT * FROM a06_original)
),
a08_original AS (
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
a08_algebra AS (
    SELECT ROW_NUMBER() OVER (ORDER BY q.posicao) AS ordem_resultado, q.*
    FROM (
        WITH bruto_edicao AS (
            SELECT id_edicao,SUM(valor_contratado) AS bruto FROM public.inscricao
            WHERE situacao='PAGA' GROUP BY id_edicao
        ),
        bruto_evento AS (
            SELECT e.id_evento,SUM(b.bruto) AS bruto FROM bruto_edicao b
            JOIN public.edicao e ON e.id_edicao=b.id_edicao
            GROUP BY e.id_evento
        ),
        ranking AS (
            SELECT id_evento,bruto,SUM(bruto) OVER () AS bruto_geral,
                   ROW_NUMBER() OVER (ORDER BY bruto DESC,id_evento) AS posicao
            FROM bruto_evento
        )
        SELECT r.id_evento,v.nome AS evento,r.bruto,r.bruto_geral,
               100.00*r.bruto/r.bruto_geral AS participacao,r.posicao
        FROM ranking r JOIN public.evento v ON v.id_evento=r.id_evento
        WHERE r.posicao<=10
        ORDER BY r.posicao
    ) q
),
a08_dif AS (
    (SELECT * FROM a08_original EXCEPT ALL SELECT * FROM a08_algebra)
    UNION ALL
    (SELECT * FROM a08_algebra EXCEPT ALL SELECT * FROM a08_original)
),
a12_original AS (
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
a12_algebra AS (
    SELECT ROW_NUMBER() OVER (ORDER BY q.categoria) AS ordem_resultado, q.*
    FROM (
        WITH primeiras AS (
            SELECT id_edicao,id_categoria,id_inscricao,data_inscricao AS dia,valor_contratado AS contratado,
                   ROW_NUMBER() OVER (PARTITION BY id_categoria ORDER BY data_inscricao,id_inscricao) AS ordem
            FROM public.inscricao WHERE id_edicao=1
        )
        SELECT e.id_edicao,c.nome AS categoria,p.id_inscricao,p.dia,p.contratado,c.preco_vigente AS vigente
        FROM primeiras p JOIN public.edicao e ON e.id_edicao=p.id_edicao
        JOIN public.categoria c ON c.id_categoria=p.id_categoria
        WHERE p.ordem=1
        ORDER BY c.nome
    ) q
),
a12_dif AS (
    (SELECT * FROM a12_original EXCEPT ALL SELECT * FROM a12_algebra)
    UNION ALL
    (SELECT * FROM a12_algebra EXCEPT ALL SELECT * FROM a12_original)
),
a13_original AS (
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
a13_algebra AS (
    SELECT ROW_NUMBER() OVER (ORDER BY q.id_evento,q.id_categoria) AS ordem_resultado, q.*
    FROM (
        WITH edicao_categoria AS (
            SELECT id_edicao,id_categoria,COUNT(*) AS inscricoes,
                   COUNT(CASE WHEN situacao='PAGA' THEN 1 END) AS pagas
            FROM public.inscricao GROUP BY id_edicao,id_categoria
        ),
        evento_categoria AS (
            SELECT e.id_evento,a.id_categoria,CAST(SUM(a.inscricoes) AS BIGINT) AS inscricoes,
                   CAST(SUM(a.pagas) AS BIGINT) AS pagas
            FROM edicao_categoria a JOIN public.edicao e ON e.id_edicao=a.id_edicao
            GROUP BY e.id_evento,a.id_categoria
        ),
        ranking AS (
            SELECT id_evento,id_categoria,inscricoes,pagas,100.00*pagas/inscricoes AS percentual_pago,
                   DENSE_RANK() OVER (PARTITION BY id_evento ORDER BY 100.00*pagas/inscricoes DESC) AS posicao
            FROM evento_categoria
        )
        SELECT r.id_evento,v.nome AS evento,r.id_categoria,c.nome AS categoria,
               r.inscricoes,r.pagas,r.percentual_pago
        FROM ranking r JOIN public.evento v ON v.id_evento=r.id_evento
        JOIN public.categoria c ON c.id_categoria=r.id_categoria
        WHERE r.posicao=1
        ORDER BY r.id_evento,r.id_categoria
    ) q
),
a13_dif AS (
    (SELECT * FROM a13_original EXCEPT ALL SELECT * FROM a13_algebra)
    UNION ALL
    (SELECT * FROM a13_algebra EXCEPT ALL SELECT * FROM a13_original)
),
a16_original AS (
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
a16_algebra AS (
    SELECT ROW_NUMBER() OVER (ORDER BY q.pendencias DESC,q.id_evento,q.id_participante) AS ordem_resultado, q.*
    FROM (
        SELECT i.id_participante,v.id_evento,v.nome AS evento,COUNT(DISTINCT EXTRACT(YEAR FROM e.data_inicio)) AS anos,
               COUNT(CASE WHEN i.situacao='PENDENTE' THEN 1 END) AS pendencias
        FROM public.edicao e
        JOIN public.inscricao i ON i.id_edicao=e.id_edicao
        JOIN public.evento v ON v.id_evento=e.id_evento
        GROUP BY i.id_participante,v.id_evento,v.nome
        HAVING COUNT(DISTINCT EXTRACT(YEAR FROM e.data_inicio))>1
           AND COUNT(CASE WHEN i.situacao='PENDENTE' THEN 1 END)>0
        ORDER BY pendencias DESC,v.id_evento,i.id_participante
    ) q
),
a16_dif AS (
    (SELECT * FROM a16_original EXCEPT ALL SELECT * FROM a16_algebra)
    UNION ALL
    (SELECT * FROM a16_algebra EXCEPT ALL SELECT * FROM a16_original)
),
a18_original AS (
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
a18_algebra AS (
    SELECT ROW_NUMBER() OVER (ORDER BY q.bruto_por_inscricao DESC,q.id_edicao) AS ordem_resultado, q.*
    FROM (
        WITH por_edicao AS (
            SELECT id_edicao,COUNT(*) AS inscricoes,
                   SUM(CASE WHEN situacao='PAGA' THEN valor_contratado ELSE 0 END) AS bruto
            FROM public.inscricao
            GROUP BY id_edicao
        ),
        taxas AS (
            SELECT id_edicao,inscricoes,bruto,bruto/inscricoes AS bruto_por_inscricao,
                   SUM(bruto) OVER ()/CAST(SUM(inscricoes) OVER () AS BIGINT) AS taxa_global
            FROM por_edicao
        )
        SELECT v.nome AS evento,e.id_edicao,t.inscricoes,t.bruto,t.bruto_por_inscricao
        FROM taxas t JOIN public.edicao e ON e.id_edicao=t.id_edicao
        JOIN public.evento v ON v.id_evento=e.id_evento
        WHERE t.bruto_por_inscricao>t.taxa_global
        ORDER BY t.bruto_por_inscricao DESC,e.id_edicao
    ) q
),
a18_dif AS (
    (SELECT * FROM a18_original EXCEPT ALL SELECT * FROM a18_algebra)
    UNION ALL
    (SELECT * FROM a18_algebra EXCEPT ALL SELECT * FROM a18_original)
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
