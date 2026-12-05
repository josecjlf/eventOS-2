-- Reescritas em separado. Testar equivalência antes de qualquer medição algébrica.

-- I01-AR
SELECT v.nome AS evento,e.id_edicao,e.designacao,
       (SELECT COUNT(*) FROM inscricao i WHERE i.id_edicao=e.id_edicao) AS total
FROM evento v
JOIN edicao e ON e.id_evento=v.id_evento
WHERE v.id_evento=1
ORDER BY e.id_edicao;

-- I03-AR
WITH bruto_edicao AS (
    SELECT id_edicao,SUM(valor_contratado) AS bruto
    FROM inscricao WHERE situacao='PAGA'
    GROUP BY id_edicao
)
SELECT v.id_evento,v.nome AS evento,SUM(b.bruto) AS bruto
FROM bruto_edicao b
JOIN edicao e ON e.id_edicao=b.id_edicao
JOIN evento v ON v.id_evento=e.id_evento
GROUP BY v.id_evento,v.nome
ORDER BY bruto DESC,v.id_evento;

-- I04-AR
WITH pendencias AS (
    SELECT id_edicao,id_categoria,COUNT(*) AS total,SUM(valor_contratado) AS valor_pendente
    FROM inscricao WHERE id_edicao=1 AND situacao='PENDENTE'
    GROUP BY id_edicao,id_categoria
)
SELECT e.id_edicao,c.nome AS categoria,p.total,p.valor_pendente
FROM pendencias p
JOIN edicao e ON e.id_edicao=p.id_edicao
JOIN categoria c ON c.id_categoria=p.id_categoria
ORDER BY p.valor_pendente DESC,c.nome;

-- I06-AR
WITH dias AS (
    SELECT id_edicao,data_inscricao AS dia,COUNT(*) AS total
    FROM inscricao
    WHERE id_edicao=1 AND data_inscricao BETWEEN DATE '2022-01-05' AND DATE '2022-01-31'
    GROUP BY id_edicao,data_inscricao
)
SELECT v.nome AS evento,e.id_edicao,d.dia,d.total
FROM dias d
JOIN edicao e ON e.id_edicao=d.id_edicao
JOIN evento v ON v.id_evento=e.id_evento
ORDER BY d.dia;

-- I09-AR
WITH contratos_anteriores AS (
    SELECT i.id_edicao,c.nome AS categoria,COUNT(*) AS contratos,
           SUM(c.preco_vigente-i.valor_contratado) AS diferenca
    FROM categoria c
    JOIN inscricao i ON i.id_categoria=c.id_categoria
    WHERE c.id_categoria=1 AND i.valor_contratado<c.preco_vigente
    GROUP BY i.id_edicao,c.nome
)
SELECT e.id_edicao,a.categoria,a.contratos,a.diferenca
FROM contratos_anteriores a
JOIN edicao e ON e.id_edicao=a.id_edicao
ORDER BY a.diferenca DESC,e.id_edicao;

-- I12-AR
WITH inscricoes_evento AS (
    SELECT i.id_participante,e.id_evento,COUNT(*) AS total
    FROM inscricao i
    JOIN edicao e ON e.id_edicao=i.id_edicao
    WHERE i.id_participante=1
    GROUP BY i.id_participante,e.id_evento
)
SELECT a.id_participante,v.id_evento,v.nome AS evento,a.total
FROM inscricoes_evento a
JOIN evento v ON v.id_evento=a.id_evento
ORDER BY v.id_evento;

-- I16-AR
WITH distribuicao AS (
    SELECT id_edicao,id_categoria,situacao,COUNT(*) AS total
    FROM inscricao WHERE id_edicao=1
    GROUP BY id_edicao,id_categoria,situacao
)
SELECT e.id_edicao,c.nome AS categoria,d.situacao,d.total
FROM distribuicao d
JOIN edicao e ON e.id_edicao=d.id_edicao
JOIN categoria c ON c.id_categoria=d.id_categoria
ORDER BY c.nome,d.situacao;

-- I17-AR
SELECT v.nome AS evento,e.id_edicao,e.designacao,e.abertura_inscricoes
FROM edicao e
JOIN evento v ON v.id_evento=e.id_evento
WHERE NOT EXISTS (
    SELECT 1 FROM inscricao i WHERE i.id_edicao=e.id_edicao
)
ORDER BY e.abertura_inscricoes,e.id_edicao;

-- I20-AR
WITH fila AS (
    SELECT id_edicao,id_inscricao,data_inscricao,valor_contratado,
           ROW_NUMBER() OVER (ORDER BY data_inscricao,id_inscricao) AS posicao
    FROM inscricao
    WHERE id_edicao=2 AND situacao='PENDENTE'
)
SELECT v.nome AS evento,e.id_edicao,f.id_inscricao,f.data_inscricao,f.valor_contratado,f.posicao
FROM fila f
JOIN edicao e ON e.id_edicao=f.id_edicao
JOIN evento v ON v.id_evento=e.id_evento
ORDER BY f.posicao;

-- I26-AR
WITH adesao AS (
    SELECT DISTINCT id_edicao,id_categoria FROM inscricao
)
SELECT v.id_evento,v.nome AS evento,c.nome AS categoria,COUNT(*) AS edicoes
FROM adesao a
JOIN edicao e ON e.id_edicao=a.id_edicao
JOIN evento v ON v.id_evento=e.id_evento
JOIN categoria c ON c.id_categoria=a.id_categoria
GROUP BY v.id_evento,v.nome,c.nome
HAVING COUNT(*)>=3
ORDER BY edicoes DESC,v.id_evento,c.nome;

-- A01-AR
WITH dias AS (
    SELECT id_edicao,data_inscricao AS dia,COUNT(*) AS novas
    FROM inscricao WHERE id_edicao=1
    GROUP BY id_edicao,data_inscricao
),
serie AS (
    SELECT id_edicao,dia,novas,
           SUM(novas) OVER (ORDER BY dia ROWS UNBOUNDED PRECEDING) AS acumulado
    FROM dias
)
SELECT v.nome AS evento,e.id_edicao,s.dia,s.novas,s.acumulado
FROM serie s
JOIN edicao e ON e.id_edicao=s.id_edicao
JOIN evento v ON v.id_evento=e.id_evento
ORDER BY s.dia;

-- A02-AR
WITH contagem AS (
    SELECT id_edicao,COUNT(*) AS total FROM inscricao GROUP BY id_edicao
),
totais AS (
    SELECT e.id_evento,e.id_edicao,e.data_inicio,COALESCE(c.total,0) AS total
    FROM edicao e LEFT JOIN contagem c ON c.id_edicao=e.id_edicao
),
evolucao AS (
    SELECT id_evento,id_edicao,data_inicio,total,
           total-LAG(total) OVER (PARTITION BY id_evento ORDER BY data_inicio,id_edicao) AS variacao
    FROM totais
)
SELECT v.id_evento,v.nome AS evento,e.id_edicao,e.data_inicio,e.total,e.variacao
FROM evolucao e
JOIN evento v ON v.id_evento=e.id_evento
ORDER BY v.id_evento,e.data_inicio,e.id_edicao;

-- A03-AR
WITH pendencias AS (
    SELECT id_edicao,id_categoria,SUM(valor_contratado) AS valor_pendente,COUNT(*) AS pendentes
    FROM inscricao WHERE situacao='PENDENTE'
    GROUP BY id_edicao,id_categoria
),
ranking AS (
    SELECT id_edicao,id_categoria,valor_pendente,pendentes,
           DENSE_RANK() OVER (PARTITION BY id_edicao ORDER BY valor_pendente DESC) AS posicao
    FROM pendencias
)
SELECT r.id_edicao,c.nome AS categoria,r.valor_pendente,r.pendentes
FROM ranking r JOIN edicao e ON e.id_edicao=r.id_edicao
JOIN categoria c ON c.id_categoria=r.id_categoria
WHERE r.posicao=1
ORDER BY r.id_edicao,c.nome;

-- A04-AR
WITH canais AS (
    SELECT e.id_evento,i.canal_divulgacao AS canal,COUNT(*) AS inscricoes
    FROM inscricao i
    JOIN edicao e ON e.id_edicao=i.id_edicao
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
JOIN evento v ON v.id_evento=p.id_evento
ORDER BY p.inscricoes DESC,p.canal;

-- A06-AR
WITH edicoes_ano AS (
    SELECT id_edicao,id_evento FROM edicao
    WHERE data_inicio BETWEEN DATE '2022-01-01' AND DATE '2022-12-31'
),
adesao AS (
    SELECT i.id_edicao,COUNT(*) AS total FROM inscricao i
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
FROM comparacao c JOIN evento v ON v.id_evento=c.id_evento
WHERE c.total>c.media_ano
ORDER BY c.total DESC,c.id_edicao;

-- A08-AR
WITH bruto_edicao AS (
    SELECT id_edicao,SUM(valor_contratado) AS bruto FROM inscricao
    WHERE situacao='PAGA' GROUP BY id_edicao
),
bruto_evento AS (
    SELECT e.id_evento,SUM(b.bruto) AS bruto FROM bruto_edicao b
    JOIN edicao e ON e.id_edicao=b.id_edicao
    GROUP BY e.id_evento
),
ranking AS (
    SELECT id_evento,bruto,SUM(bruto) OVER () AS bruto_geral,
           ROW_NUMBER() OVER (ORDER BY bruto DESC,id_evento) AS posicao
    FROM bruto_evento
)
SELECT r.id_evento,v.nome AS evento,r.bruto,r.bruto_geral,
       100.00*r.bruto/r.bruto_geral AS participacao,r.posicao
FROM ranking r JOIN evento v ON v.id_evento=r.id_evento
WHERE r.posicao<=10
ORDER BY r.posicao;

-- A12-AR
WITH primeiras AS (
    SELECT id_edicao,id_categoria,id_inscricao,data_inscricao AS dia,valor_contratado AS contratado,
           ROW_NUMBER() OVER (PARTITION BY id_categoria ORDER BY data_inscricao,id_inscricao) AS ordem
    FROM inscricao WHERE id_edicao=1
)
SELECT e.id_edicao,c.nome AS categoria,p.id_inscricao,p.dia,p.contratado,c.preco_vigente AS vigente
FROM primeiras p JOIN edicao e ON e.id_edicao=p.id_edicao
JOIN categoria c ON c.id_categoria=p.id_categoria
WHERE p.ordem=1
ORDER BY c.nome;

-- A13-AR
WITH edicao_categoria AS (
    SELECT id_edicao,id_categoria,COUNT(*) AS inscricoes,
           COUNT(CASE WHEN situacao='PAGA' THEN 1 END) AS pagas
    FROM inscricao GROUP BY id_edicao,id_categoria
),
evento_categoria AS (
    SELECT e.id_evento,a.id_categoria,CAST(SUM(a.inscricoes) AS BIGINT) AS inscricoes,
           CAST(SUM(a.pagas) AS BIGINT) AS pagas
    FROM edicao_categoria a JOIN edicao e ON e.id_edicao=a.id_edicao
    GROUP BY e.id_evento,a.id_categoria
),
ranking AS (
    SELECT id_evento,id_categoria,inscricoes,pagas,100.00*pagas/inscricoes AS percentual_pago,
           DENSE_RANK() OVER (PARTITION BY id_evento ORDER BY 100.00*pagas/inscricoes DESC) AS posicao
    FROM evento_categoria
)
SELECT r.id_evento,v.nome AS evento,r.id_categoria,c.nome AS categoria,
       r.inscricoes,r.pagas,r.percentual_pago
FROM ranking r JOIN evento v ON v.id_evento=r.id_evento
JOIN categoria c ON c.id_categoria=r.id_categoria
WHERE r.posicao=1
ORDER BY r.id_evento,r.id_categoria;

-- A16-AR
SELECT i.id_participante,v.id_evento,v.nome AS evento,COUNT(DISTINCT EXTRACT(YEAR FROM e.data_inicio)) AS anos,
       COUNT(CASE WHEN i.situacao='PENDENTE' THEN 1 END) AS pendencias
FROM edicao e
JOIN inscricao i ON i.id_edicao=e.id_edicao
JOIN evento v ON v.id_evento=e.id_evento
GROUP BY i.id_participante,v.id_evento,v.nome
HAVING COUNT(DISTINCT EXTRACT(YEAR FROM e.data_inicio))>1
   AND COUNT(CASE WHEN i.situacao='PENDENTE' THEN 1 END)>0
ORDER BY pendencias DESC,v.id_evento,i.id_participante;

-- A18-AR
WITH por_edicao AS (
    SELECT id_edicao,COUNT(*) AS inscricoes,
           SUM(CASE WHEN situacao='PAGA' THEN valor_contratado ELSE 0 END) AS bruto
    FROM inscricao
    GROUP BY id_edicao
),
taxas AS (
    SELECT id_edicao,inscricoes,bruto,bruto/inscricoes AS bruto_por_inscricao,
           SUM(bruto) OVER ()/CAST(SUM(inscricoes) OVER () AS BIGINT) AS taxa_global
    FROM por_edicao
)
SELECT v.nome AS evento,e.id_edicao,t.inscricoes,t.bruto,t.bruto_por_inscricao
FROM taxas t JOIN edicao e ON e.id_edicao=t.id_edicao
JOIN evento v ON v.id_evento=e.id_evento
WHERE t.bruto_por_inscricao>t.taxa_global
ORDER BY t.bruto_por_inscricao DESC,e.id_edicao;
