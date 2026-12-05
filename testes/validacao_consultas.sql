-- Validação funcional do Marco 2. Somente leitura. Como proprietário após a carga oficial.
-- Execute um lote inteiro por vez, de WITH até ORDER BY. Cada lote produz uma grade de 10 linhas.
-- Cada CTE conserva o SELECT do catálogo. Se atualizar uma consulta, revise sua cópia e a expectativa aqui.
-- PASSOU indica contagem e linha de referência compatíveis com a carga; não é medição de desempenho.

-- LOTE 01 — I01 a I10
WITH
i01 AS (
    SELECT v.nome AS evento,e.id_edicao,e.designacao,COUNT(i.id_inscricao) AS total
    FROM evento v
    JOIN edicao e ON e.id_evento = v.id_evento
    LEFT JOIN inscricao i ON i.id_edicao = e.id_edicao
    WHERE v.id_evento=1
    GROUP BY v.nome,e.id_edicao,e.designacao
    ORDER BY e.id_edicao
),
i02 AS (
    SELECT v.nome AS evento,EXTRACT(YEAR FROM e.data_inicio) AS ano,i.situacao,COUNT(*) AS total
    FROM evento v
    JOIN edicao e ON e.id_evento = v.id_evento
    JOIN inscricao i ON i.id_edicao = e.id_edicao
    WHERE v.id_evento=1
    GROUP BY v.nome,EXTRACT(YEAR FROM e.data_inicio),i.situacao
    ORDER BY ano,i.situacao
),
i03 AS (
    SELECT v.id_evento,v.nome AS evento,SUM(i.valor_contratado) AS bruto
    FROM evento v
    JOIN edicao e ON e.id_evento = v.id_evento
    JOIN inscricao i ON i.id_edicao = e.id_edicao
    WHERE i.situacao='PAGA'
    GROUP BY v.id_evento,v.nome
    ORDER BY bruto DESC,v.id_evento
),
i04 AS (
    SELECT e.id_edicao,c.nome AS categoria,COUNT(*) AS total,SUM(i.valor_contratado) AS valor_pendente
    FROM edicao e
    JOIN inscricao i ON i.id_edicao = e.id_edicao
    JOIN categoria c ON c.id_categoria = i.id_categoria
    WHERE e.id_edicao=1 AND i.situacao='PENDENTE'
    GROUP BY e.id_edicao,c.nome
    ORDER BY valor_pendente DESC,c.nome
),
i05 AS (
    SELECT EXTRACT(YEAR FROM e.data_inicio) AS ano,e.modalidade,c.nome AS categoria,
           COUNT(*) AS inscricoes,
           COUNT(CASE WHEN i.situacao='CANCELADA' THEN 1 END) AS canceladas,
           100.00*COUNT(CASE WHEN i.situacao='CANCELADA' THEN 1 END)/COUNT(*) AS percentual_canceladas
    FROM edicao e
    JOIN inscricao i ON i.id_edicao = e.id_edicao
    JOIN categoria c ON c.id_categoria = i.id_categoria
    GROUP BY EXTRACT(YEAR FROM e.data_inicio),e.modalidade,c.nome
    ORDER BY ano,e.modalidade,c.nome
),
i06 AS (
    SELECT v.nome AS evento,e.id_edicao,i.data_inscricao AS dia,COUNT(*) AS total
    FROM evento v
    JOIN edicao e ON e.id_evento = v.id_evento
    JOIN inscricao i ON i.id_edicao = e.id_edicao
    WHERE e.id_edicao=1 AND i.data_inscricao BETWEEN DATE '2022-01-05' AND DATE '2022-01-31'
    GROUP BY v.nome,e.id_edicao,i.data_inscricao
    ORDER BY dia
),
i07 AS (
    SELECT v.nome AS evento,e.id_edicao,i.canal_divulgacao AS canal,COUNT(*) AS total
    FROM evento v
    JOIN edicao e ON e.id_evento = v.id_evento
    JOIN inscricao i ON i.id_edicao = e.id_edicao
    WHERE v.id_evento=1
    GROUP BY v.nome,e.id_edicao,i.canal_divulgacao
    ORDER BY e.id_edicao,canal
),
i08 AS (
    SELECT v.nome AS evento,e.id_edicao,COUNT(*) AS inscricoes,
           COUNT(CASE WHEN i.situacao='PAGA' THEN 1 END) AS pagas
    FROM evento v
    JOIN edicao e ON e.id_evento = v.id_evento
    JOIN inscricao i ON i.id_edicao = e.id_edicao
    GROUP BY v.nome,e.id_edicao
    HAVING COUNT(CASE WHEN i.situacao='PAGA' THEN 1 END)=1
    ORDER BY e.id_edicao
),
i09 AS (
    SELECT e.id_edicao,c.nome AS categoria,COUNT(*) AS contratos,
           SUM(c.preco_vigente-i.valor_contratado) AS diferenca
    FROM edicao e
    JOIN inscricao i ON i.id_edicao = e.id_edicao
    JOIN categoria c ON c.id_categoria = i.id_categoria
    WHERE c.id_categoria=1 AND i.valor_contratado<c.preco_vigente
    GROUP BY e.id_edicao,c.nome
    ORDER BY diferenca DESC,e.id_edicao
),
i10 AS (
    SELECT e.modalidade,c.nome AS categoria,MIN(i.valor_contratado) AS menor,
           MAX(i.valor_contratado) AS maior,AVG(i.valor_contratado) AS media
    FROM edicao e
    JOIN inscricao i ON i.id_edicao = e.id_edicao
    JOIN categoria c ON c.id_categoria = i.id_categoria
    GROUP BY e.modalidade,c.nome
    ORDER BY e.modalidade,c.nome
),
checagens AS (
    SELECT 'I01' AS consulta, 10 AS linhas_esperadas, COUNT(*) AS linhas_observadas,
           COUNT(CASE WHEN t.id_edicao=1 AND t.total=6 THEN 1 END) AS referencias_encontradas
    FROM i01 t
    UNION ALL
    SELECT 'I02' AS consulta, 15 AS linhas_esperadas, COUNT(*) AS linhas_observadas,
           COUNT(CASE WHEN t.ano=2022 AND t.situacao='PAGA' AND t.total=3 THEN 1 END) AS referencias_encontradas
    FROM i02 t
    UNION ALL
    SELECT 'I03' AS consulta, 500 AS linhas_esperadas, COUNT(*) AS linhas_observadas,
           COUNT(CASE WHEN t.id_evento=1 AND t.bruto=1120 THEN 1 END) AS referencias_encontradas
    FROM i03 t
    UNION ALL
    SELECT 'I04' AS consulta, 2 AS linhas_esperadas, COUNT(*) AS linhas_observadas,
           COUNT(CASE WHEN t.categoria='Geral' AND t.valor_pendente=150 AND t.total=1 THEN 1 END) AS referencias_encontradas
    FROM i04 t
    UNION ALL
    SELECT 'I05' AS consulta, 30 AS linhas_esperadas, COUNT(*) AS linhas_observadas,
           COUNT(CASE WHEN t.ano=2022 AND t.modalidade='PRESENCIAL' AND t.categoria='Estudante' AND t.canceladas=84 THEN 1 END) AS referencias_encontradas
    FROM i05 t
    UNION ALL
    SELECT 'I06' AS consulta, 4 AS linhas_esperadas, COUNT(*) AS linhas_observadas,
           COUNT(CASE WHEN t.dia=DATE '2022-01-05' AND t.total=1 THEN 1 END) AS referencias_encontradas
    FROM i06 t
    UNION ALL
    SELECT 'I07' AS consulta, 12 AS linhas_esperadas, COUNT(*) AS linhas_observadas,
           COUNT(CASE WHEN t.id_edicao=1 AND t.canal='INDICACAO' AND t.total=1 THEN 1 END) AS referencias_encontradas
    FROM i07 t
    UNION ALL
    SELECT 'I08' AS consulta, 1000 AS linhas_esperadas, COUNT(*) AS linhas_observadas,
           COUNT(CASE WHEN t.id_edicao=2 AND t.pagas=1 THEN 1 END) AS referencias_encontradas
    FROM i08 t
    UNION ALL
    SELECT 'I09' AS consulta, 2500 AS linhas_esperadas, COUNT(*) AS linhas_observadas,
           COUNT(CASE WHEN t.id_edicao=1 AND t.contratos=3 AND t.diferenca=60 THEN 1 END) AS referencias_encontradas
    FROM i09 t
    UNION ALL
    SELECT 'I10' AS consulta, 6 AS linhas_esperadas, COUNT(*) AS linhas_observadas,
           COUNT(CASE WHEN t.modalidade='PRESENCIAL' AND t.categoria='Estudante' AND t.menor=100 AND t.maior=120 THEN 1 END) AS referencias_encontradas
    FROM i10 t
)
SELECT CURRENT_CATALOG AS base, consulta, linhas_esperadas, linhas_observadas, referencias_encontradas,
       CASE WHEN linhas_observadas=linhas_esperadas AND referencias_encontradas=1
            THEN 'PASSOU' ELSE 'DIVERGIU' END AS resultado
FROM checagens
ORDER BY consulta;

-- LOTE 02 — I11 a I20
WITH
i11 AS (
    SELECT EXTRACT(YEAR FROM e.data_inicio) AS ano,c.nome AS categoria,
           SUM(i.valor_contratado) AS bruto,COUNT(*) AS pagas
    FROM edicao e
    JOIN inscricao i ON i.id_edicao = e.id_edicao
    JOIN categoria c ON c.id_categoria = i.id_categoria
    WHERE i.situacao='PAGA'
    GROUP BY EXTRACT(YEAR FROM e.data_inicio),c.nome
    ORDER BY ano,c.nome
),
i12 AS (
    SELECT i.id_participante,v.id_evento,v.nome AS evento,COUNT(*) AS total
    FROM evento v
    JOIN edicao e ON e.id_evento = v.id_evento
    JOIN inscricao i ON i.id_edicao = e.id_edicao
    WHERE i.id_participante=1
    GROUP BY i.id_participante,v.id_evento,v.nome
    ORDER BY v.id_evento
),
i13 AS (
    SELECT v.nome AS evento,e.id_edicao,SUM(i.valor_contratado) AS valor_cancelado
    FROM evento v
    JOIN edicao e ON e.id_evento = v.id_evento
    JOIN inscricao i ON i.id_edicao = e.id_edicao
    WHERE e.data_inicio BETWEEN DATE '2022-01-01' AND DATE '2022-12-31'
      AND i.situacao='CANCELADA'
    GROUP BY v.nome,e.id_edicao
    ORDER BY valor_cancelado DESC,e.id_edicao
),
i14 AS (
    SELECT v.nome AS evento,e.modalidade,COUNT(DISTINCT i.id_participante) AS pessoas
    FROM evento v
    JOIN edicao e ON e.id_evento = v.id_evento
    JOIN inscricao i ON i.id_edicao = e.id_edicao
    WHERE v.id_evento=1
    GROUP BY v.nome,e.modalidade
    ORDER BY e.modalidade
),
i15 AS (
    SELECT v.id_evento,v.nome AS evento,i.canal_divulgacao AS canal,SUM(i.valor_contratado) AS bruto
    FROM evento v
    JOIN edicao e ON e.id_evento = v.id_evento
    JOIN inscricao i ON i.id_edicao = e.id_edicao
    WHERE i.situacao='PAGA' AND i.canal_divulgacao IN ('EMAIL','INDICACAO')
    GROUP BY v.id_evento,v.nome,i.canal_divulgacao
    ORDER BY v.id_evento,canal
),
i16 AS (
    SELECT e.id_edicao,c.nome AS categoria,i.situacao,COUNT(*) AS total
    FROM edicao e
    JOIN inscricao i ON i.id_edicao = e.id_edicao
    JOIN categoria c ON c.id_categoria = i.id_categoria
    WHERE e.id_edicao=1
    GROUP BY e.id_edicao,c.nome,i.situacao
    ORDER BY c.nome,i.situacao
),
i17 AS (
    SELECT v.nome AS evento,e.id_edicao,e.designacao,e.abertura_inscricoes
    FROM evento v
    JOIN edicao e ON e.id_evento = v.id_evento
    LEFT JOIN inscricao i ON i.id_edicao = e.id_edicao
    GROUP BY v.nome,e.id_edicao,e.designacao,e.abertura_inscricoes
    HAVING COUNT(i.id_inscricao)=0
    ORDER BY e.abertura_inscricoes,e.id_edicao
),
i18 AS (
    SELECT e.id_edicao,c.nome AS categoria,
           CASE WHEN i.data_inscricao=e.abertura_inscricoes THEN 'ABERTURA' ELSE 'FECHAMENTO' END AS extremo,
           COUNT(*) AS total
    FROM edicao e
    JOIN inscricao i ON i.id_edicao = e.id_edicao
    JOIN categoria c ON c.id_categoria = i.id_categoria
    WHERE e.id_edicao=1 AND i.data_inscricao IN (e.abertura_inscricoes,e.fechamento_inscricoes)
    GROUP BY e.id_edicao,c.nome,
             CASE WHEN i.data_inscricao=e.abertura_inscricoes THEN 'ABERTURA' ELSE 'FECHAMENTO' END
    ORDER BY extremo,c.nome
),
i19 AS (
    SELECT e.modalidade,c.nome AS categoria,COUNT(*) AS inscricoes,
           COUNT(CASE WHEN i.situacao='PAGA' THEN 1 END) AS pagas,
           100.00*COUNT(CASE WHEN i.situacao='PAGA' THEN 1 END)/COUNT(*) AS percentual_pago
    FROM edicao e
    JOIN inscricao i ON i.id_edicao = e.id_edicao
    JOIN categoria c ON c.id_categoria = i.id_categoria
    GROUP BY e.modalidade,c.nome
    ORDER BY e.modalidade,c.nome
),
i20 AS (
    SELECT v.nome AS evento,e.id_edicao,i.id_inscricao,i.data_inscricao,i.valor_contratado,
           ROW_NUMBER() OVER (ORDER BY i.data_inscricao,i.id_inscricao) AS posicao
    FROM evento v
    JOIN edicao e ON e.id_evento = v.id_evento
    JOIN inscricao i ON i.id_edicao = e.id_edicao
    WHERE e.id_edicao=2 AND i.situacao='PENDENTE'
    ORDER BY posicao
),
checagens AS (
    SELECT 'I11' AS consulta, 10 AS linhas_esperadas, COUNT(*) AS linhas_observadas,
           COUNT(CASE WHEN t.ano=2022 AND t.categoria='Estudante' AND t.bruto=41720 THEN 1 END) AS referencias_encontradas
    FROM i11 t
    UNION ALL
    SELECT 'I12' AS consulta, 1 AS linhas_esperadas, COUNT(*) AS linhas_observadas,
           COUNT(CASE WHEN t.id_evento=1 AND t.total=2 THEN 1 END) AS referencias_encontradas
    FROM i12 t
    UNION ALL
    SELECT 'I13' AS consulta, 500 AS linhas_esperadas, COUNT(*) AS linhas_observadas,
           COUNT(CASE WHEN t.id_edicao=1 AND t.valor_cancelado=100 THEN 1 END) AS referencias_encontradas
    FROM i13 t
    UNION ALL
    SELECT 'I14' AS consulta, 3 AS linhas_esperadas, COUNT(*) AS linhas_observadas,
           COUNT(CASE WHEN t.modalidade='PRESENCIAL' AND t.pessoas=9 THEN 1 END) AS referencias_encontradas
    FROM i14 t
    UNION ALL
    SELECT 'I15' AS consulta, 1000 AS linhas_esperadas, COUNT(*) AS linhas_observadas,
           COUNT(CASE WHEN t.id_evento=1 AND t.canal='INDICACAO' AND t.bruto=270 THEN 1 END) AS referencias_encontradas
    FROM i15 t
    UNION ALL
    SELECT 'I16' AS consulta, 5 AS linhas_esperadas, COUNT(*) AS linhas_observadas,
           COUNT(CASE WHEN t.categoria='Estudante' AND t.situacao='PAGA' AND t.total=2 THEN 1 END) AS referencias_encontradas
    FROM i16 t
    UNION ALL
    SELECT 'I17' AS consulta, 2500 AS linhas_esperadas, COUNT(*) AS linhas_observadas,
           COUNT(CASE WHEN t.id_edicao=2501 AND t.abertura_inscricoes=DATE '2027-01-05' THEN 1 END) AS referencias_encontradas
    FROM i17 t
    UNION ALL
    SELECT 'I18' AS consulta, 2 AS linhas_esperadas, COUNT(*) AS linhas_observadas,
           COUNT(CASE WHEN t.extremo='FECHAMENTO' AND t.categoria='Estudante' AND t.total=1 THEN 1 END) AS referencias_encontradas
    FROM i18 t
    UNION ALL
    SELECT 'I19' AS consulta, 6 AS linhas_esperadas, COUNT(*) AS linhas_observadas,
           COUNT(CASE WHEN t.modalidade='PRESENCIAL' AND t.categoria='Geral' AND t.pagas=834 THEN 1 END) AS referencias_encontradas
    FROM i19 t
    UNION ALL
    SELECT 'I20' AS consulta, 2 AS linhas_esperadas, COUNT(*) AS linhas_observadas,
           COUNT(CASE WHEN t.id_inscricao=2 AND t.posicao=1 AND t.valor_contratado=150 THEN 1 END) AS referencias_encontradas
    FROM i20 t
)
SELECT CURRENT_CATALOG AS base, consulta, linhas_esperadas, linhas_observadas, referencias_encontradas,
       CASE WHEN linhas_observadas=linhas_esperadas AND referencias_encontradas=1
            THEN 'PASSOU' ELSE 'DIVERGIU' END AS resultado
FROM checagens
ORDER BY consulta;

-- LOTE 03 — I21 a I30
WITH
i21 AS (
    SELECT EXTRACT(YEAR FROM e.data_inicio) AS ano,c.nome AS categoria,
           COUNT(DISTINCT p.id_participante) AS pessoas
    FROM edicao e
    JOIN inscricao i ON i.id_edicao = e.id_edicao
    JOIN categoria c ON c.id_categoria = i.id_categoria
    JOIN participante p ON p.id_participante=i.id_participante
    WHERE p.cpf IS NULL
    GROUP BY EXTRACT(YEAR FROM e.data_inicio),c.nome
    ORDER BY ano,c.nome
),
i22 AS (
    SELECT v.id_evento,v.nome AS evento,COUNT(DISTINCT e.id_edicao) AS edicoes_afetadas,
           COUNT(*) AS sem_canal
    FROM evento v
    JOIN edicao e ON e.id_evento = v.id_evento
    JOIN inscricao i ON i.id_edicao = e.id_edicao
    WHERE i.canal_divulgacao IS NULL
    GROUP BY v.id_evento,v.nome
    ORDER BY edicoes_afetadas DESC,sem_canal DESC,v.id_evento
),
i23 AS (
    SELECT e.modalidade,c.nome AS categoria,SUM(i.valor_contratado) AS bruto,
           SUM(c.preco_vigente) AS total_hipotetico,SUM(c.preco_vigente-i.valor_contratado) AS diferenca
    FROM edicao e
    JOIN inscricao i ON i.id_edicao = e.id_edicao
    JOIN categoria c ON c.id_categoria = i.id_categoria
    WHERE i.situacao='PAGA'
    GROUP BY e.modalidade,c.nome
    ORDER BY e.modalidade,diferenca DESC,c.nome
),
i24 AS (
    SELECT i.id_participante,v.nome AS evento,e.modalidade,COUNT(*) AS inscricoes,
           COUNT(CASE WHEN i.situacao='PAGA' THEN 1 END) AS pagas,
           COUNT(CASE WHEN i.situacao='PENDENTE' THEN 1 END) AS pendentes
    FROM evento v
    JOIN edicao e ON e.id_evento = v.id_evento
    JOIN inscricao i ON i.id_edicao = e.id_edicao
    WHERE i.id_participante=1 AND v.id_evento=1
    GROUP BY i.id_participante,v.nome,e.modalidade
    ORDER BY e.modalidade
),
i25 AS (
    SELECT v.nome AS evento,e.id_edicao,c.nome AS categoria,COUNT(*) AS total
    FROM evento v
    JOIN edicao e ON e.id_evento = v.id_evento
    JOIN inscricao i ON i.id_edicao = e.id_edicao
    JOIN categoria c ON c.id_categoria = i.id_categoria
    WHERE v.id_evento=1
      AND i.data_inscricao BETWEEN e.abertura_inscricoes AND e.abertura_inscricoes+INTERVAL '14' DAY
    GROUP BY v.nome,e.id_edicao,c.nome
    ORDER BY e.id_edicao,c.nome
),
i26 AS (
    SELECT v.id_evento,v.nome AS evento,c.nome AS categoria,COUNT(DISTINCT e.id_edicao) AS edicoes
    FROM evento v
    JOIN edicao e ON e.id_evento = v.id_evento
    JOIN inscricao i ON i.id_edicao = e.id_edicao
    JOIN categoria c ON c.id_categoria = i.id_categoria
    GROUP BY v.id_evento,v.nome,c.nome
    HAVING COUNT(DISTINCT e.id_edicao)>=3
    ORDER BY edicoes DESC,v.id_evento,c.nome
),
i27 AS (
    SELECT v.nome AS evento,e.id_edicao,c.nome AS categoria,
           MIN(i.data_inscricao) AS primeira,MAX(i.data_inscricao) AS ultima
    FROM evento v
    JOIN edicao e ON e.id_evento = v.id_evento
    JOIN inscricao i ON i.id_edicao = e.id_edicao
    JOIN categoria c ON c.id_categoria = i.id_categoria
    WHERE v.id_evento=1 AND e.data_inicio BETWEEN DATE '2022-01-01' AND DATE '2022-12-31'
    GROUP BY v.nome,e.id_edicao,c.nome
    ORDER BY c.nome
),
i28 AS (
    SELECT v.id_evento,v.nome AS evento,i.id_participante,COUNT(DISTINCT e.id_edicao) AS edicoes
    FROM evento v
    JOIN edicao e ON e.id_evento = v.id_evento
    JOIN inscricao i ON i.id_edicao = e.id_edicao
    GROUP BY v.id_evento,v.nome,i.id_participante
    HAVING COUNT(DISTINCT e.id_edicao)>1
    ORDER BY v.id_evento,edicoes DESC,i.id_participante
),
i29 AS (
    SELECT v.nome AS evento,e.id_edicao,e.fechamento_inscricoes,
           COUNT(*) AS total,COUNT(DISTINCT i.id_categoria) AS categorias
    FROM evento v
    JOIN edicao e ON e.id_evento = v.id_evento
    JOIN inscricao i ON i.id_edicao = e.id_edicao
    WHERE i.data_inscricao=e.fechamento_inscricoes
    GROUP BY v.nome,e.id_edicao,e.fechamento_inscricoes
    ORDER BY e.fechamento_inscricoes,e.id_edicao
),
i30 AS (
    SELECT v.nome AS evento,e.id_edicao,i.id_inscricao,i.data_inscricao,
           LAG(i.data_inscricao) OVER (ORDER BY i.data_inscricao,i.id_inscricao) AS dia_anterior
    FROM evento v
    JOIN edicao e ON e.id_evento = v.id_evento
    JOIN inscricao i ON i.id_edicao = e.id_edicao
    WHERE e.id_edicao=1
    ORDER BY i.data_inscricao,i.id_inscricao
),
checagens AS (
    SELECT 'I21' AS consulta, 10 AS linhas_esperadas, COUNT(*) AS linhas_observadas,
           COUNT(CASE WHEN t.ano=2022 AND t.categoria='Estudante' AND t.pessoas=251 THEN 1 END) AS referencias_encontradas
    FROM i21 t
    UNION ALL
    SELECT 'I22' AS consulta, 500 AS linhas_esperadas, COUNT(*) AS linhas_observadas,
           COUNT(CASE WHEN t.id_evento=16 AND t.sem_canal=5 THEN 1 END) AS referencias_encontradas
    FROM i22 t
    UNION ALL
    SELECT 'I23' AS consulta, 6 AS linhas_esperadas, COUNT(*) AS linhas_observadas,
           COUNT(CASE WHEN t.modalidade='PRESENCIAL' AND t.categoria='Geral' AND t.diferenca=0 THEN 1 END) AS referencias_encontradas
    FROM i23 t
    UNION ALL
    SELECT 'I24' AS consulta, 2 AS linhas_esperadas, COUNT(*) AS linhas_observadas,
           COUNT(CASE WHEN t.modalidade='HIBRIDA' AND t.inscricoes=1 AND t.pagas=1 AND t.pendentes=0 THEN 1 END) AS referencias_encontradas
    FROM i24 t
    UNION ALL
    SELECT 'I25' AS consulta, 6 AS linhas_esperadas, COUNT(*) AS linhas_observadas,
           COUNT(CASE WHEN t.id_edicao=1 AND t.categoria='Estudante' AND t.total=2 THEN 1 END) AS referencias_encontradas
    FROM i25 t
    UNION ALL
    SELECT 'I26' AS consulta, 1000 AS linhas_esperadas, COUNT(*) AS linhas_observadas,
           COUNT(CASE WHEN t.id_evento=1 AND t.categoria='Estudante' AND t.edicoes=5 THEN 1 END) AS referencias_encontradas
    FROM i26 t
    UNION ALL
    SELECT 'I27' AS consulta, 2 AS linhas_esperadas, COUNT(*) AS linhas_observadas,
           COUNT(CASE WHEN t.categoria='Estudante' AND t.primeira=DATE '2022-01-05' AND t.ultima=DATE '2022-06-19' THEN 1 END) AS referencias_encontradas
    FROM i27 t
    UNION ALL
    SELECT 'I28' AS consulta, 5999 AS linhas_esperadas, COUNT(*) AS linhas_observadas,
           COUNT(CASE WHEN t.id_evento=1 AND t.id_participante=1 AND t.edicoes=2 THEN 1 END) AS referencias_encontradas
    FROM i28 t
    UNION ALL
    SELECT 'I29' AS consulta, 1 AS linhas_esperadas, COUNT(*) AS linhas_observadas,
           COUNT(CASE WHEN t.id_edicao=1 AND t.total=1 AND t.categorias=1 THEN 1 END) AS referencias_encontradas
    FROM i29 t
    UNION ALL
    SELECT 'I30' AS consulta, 6 AS linhas_esperadas, COUNT(*) AS linhas_observadas,
           COUNT(CASE WHEN t.id_inscricao=12000 AND t.dia_anterior=DATE '2022-02-02' THEN 1 END) AS referencias_encontradas
    FROM i30 t
)
SELECT CURRENT_CATALOG AS base, consulta, linhas_esperadas, linhas_observadas, referencias_encontradas,
       CASE WHEN linhas_observadas=linhas_esperadas AND referencias_encontradas=1
            THEN 'PASSOU' ELSE 'DIVERGIU' END AS resultado
FROM checagens
ORDER BY consulta;

-- LOTE 04 — A01 a A10
WITH
a01 AS (
    SELECT v.nome AS evento,e.id_edicao,i.data_inscricao AS dia,COUNT(*) AS novas,
           SUM(COUNT(*)) OVER (ORDER BY i.data_inscricao ROWS UNBOUNDED PRECEDING) AS acumulado
    FROM evento v
    JOIN edicao e ON e.id_evento = v.id_evento
    JOIN inscricao i ON i.id_edicao = e.id_edicao
    WHERE e.id_edicao=1
    GROUP BY v.nome,e.id_edicao,i.data_inscricao
    ORDER BY dia
),
a02 AS (
    SELECT v.id_evento,v.nome AS evento,e.id_edicao,e.data_inicio,COUNT(i.id_inscricao) AS total,
           COUNT(i.id_inscricao)-LAG(COUNT(i.id_inscricao)) OVER (
               PARTITION BY v.id_evento ORDER BY e.data_inicio,e.id_edicao
           ) AS variacao
    FROM evento v
    JOIN edicao e ON e.id_evento = v.id_evento
    LEFT JOIN inscricao i ON i.id_edicao = e.id_edicao
    GROUP BY v.id_evento,v.nome,e.id_edicao,e.data_inicio
    ORDER BY v.id_evento,e.data_inicio,e.id_edicao
),
a03 AS (
    SELECT t.id_edicao,t.categoria,t.valor_pendente,t.pendentes
    FROM (
        SELECT e.id_edicao,c.nome AS categoria,SUM(i.valor_contratado) AS valor_pendente,
               COUNT(*) AS pendentes,
               DENSE_RANK() OVER (PARTITION BY e.id_edicao ORDER BY SUM(i.valor_contratado) DESC) AS posicao
        FROM edicao e
        JOIN inscricao i ON i.id_edicao = e.id_edicao
        JOIN categoria c ON c.id_categoria = i.id_categoria
        WHERE i.situacao='PENDENTE'
        GROUP BY e.id_edicao,c.nome
    ) t
    WHERE t.posicao=1
    ORDER BY t.id_edicao,t.categoria
),
a04 AS (
    SELECT v.nome AS evento,i.canal_divulgacao AS canal,COUNT(*) AS inscricoes,
           SUM(COUNT(*)) OVER () AS total_evento,
           100.00*COUNT(*)/SUM(COUNT(*)) OVER () AS percentual
    FROM evento v
    JOIN edicao e ON e.id_evento = v.id_evento
    JOIN inscricao i ON i.id_edicao = e.id_edicao
    WHERE v.id_evento=1
    GROUP BY v.nome,i.canal_divulgacao
    ORDER BY inscricoes DESC,canal
),
a05 AS (
    SELECT i.id_participante,v.nome AS evento,COUNT(DISTINCT e.id_edicao) AS edicoes,
           SUM(CASE WHEN i.situacao='PAGA' THEN i.valor_contratado ELSE 0 END) AS total_pago
    FROM evento v
    JOIN edicao e ON e.id_evento = v.id_evento
    JOIN inscricao i ON i.id_edicao = e.id_edicao
    WHERE v.id_evento=1
    GROUP BY i.id_participante,v.nome
    HAVING COUNT(DISTINCT e.id_edicao)>1
       AND EXISTS (
           SELECT 1
           FROM inscricao ip JOIN edicao ep ON ep.id_edicao=ip.id_edicao
           WHERE ip.id_participante=i.id_participante AND ep.id_evento=1 AND ip.situacao='PAGA'
       )
    ORDER BY total_pago DESC,i.id_participante
),
a06 AS (
    SELECT t.evento,t.id_edicao,t.total,t.media_ano
    FROM (
        SELECT v.nome AS evento,e.id_edicao,COUNT(i.id_inscricao) AS total,
               AVG(COUNT(i.id_inscricao)) OVER () AS media_ano
        FROM evento v
        JOIN edicao e ON e.id_evento = v.id_evento
        LEFT JOIN inscricao i ON i.id_edicao = e.id_edicao
        WHERE e.data_inicio BETWEEN DATE '2022-01-01' AND DATE '2022-12-31'
        GROUP BY v.nome,e.id_edicao
    ) t
    WHERE t.total>t.media_ano
    ORDER BY t.total DESC,t.id_edicao
),
a07 AS (
    SELECT t.id_evento,t.evento,COUNT(*) AS pessoas_recorrentes_com_preco_anterior
    FROM (
        SELECT v.id_evento,v.nome AS evento,i.id_participante
        FROM evento v
        JOIN edicao e ON e.id_evento=v.id_evento
        JOIN inscricao i ON i.id_edicao=e.id_edicao
        JOIN categoria c ON c.id_categoria=i.id_categoria
        WHERE i.valor_contratado<c.preco_vigente
        GROUP BY v.id_evento,v.nome,i.id_participante
        HAVING COUNT(DISTINCT e.id_edicao)>1
    ) t
    GROUP BY t.id_evento,t.evento
    ORDER BY pessoas_recorrentes_com_preco_anterior DESC,t.id_evento
),
a08 AS (
    SELECT t.id_evento,t.evento,t.bruto,t.bruto_geral,
           100.00*t.bruto/t.bruto_geral AS participacao,t.posicao
    FROM (
        SELECT v.id_evento,v.nome AS evento,SUM(i.valor_contratado) AS bruto,
               SUM(SUM(i.valor_contratado)) OVER () AS bruto_geral,
               ROW_NUMBER() OVER (ORDER BY SUM(i.valor_contratado) DESC,v.id_evento) AS posicao
        FROM evento v
        JOIN edicao e ON e.id_evento = v.id_evento
        JOIN inscricao i ON i.id_edicao = e.id_edicao
        WHERE i.situacao='PAGA'
        GROUP BY v.id_evento,v.nome
    ) t
    WHERE t.posicao<=10
    ORDER BY t.posicao
),
a09 AS (
    SELECT i.id_participante,COUNT(*) AS total,SUM(c.preco_vigente-i.valor_contratado) AS diferenca_para_oferta_atual,
           MIN(e.data_inicio) AS primeira_realizacao,
           MAX(e.data_inicio) AS ultima_realizacao
    FROM inscricao i
    JOIN edicao e ON e.id_edicao=i.id_edicao
    JOIN categoria c ON c.id_categoria=i.id_categoria
    GROUP BY i.id_participante
    HAVING COUNT(DISTINCT c.id_categoria)=(SELECT COUNT(*) FROM categoria)
       AND COUNT(DISTINCT c.id_categoria)>1
    ORDER BY total DESC,i.id_participante
),
a10 AS (
    SELECT t.id_participante,t.evento,t.id_edicao,t.designacao,t.situacao
    FROM (
        SELECT i.id_participante,v.nome AS evento,e.id_edicao,e.designacao,i.situacao,
               ROW_NUMBER() OVER (PARTITION BY i.id_participante ORDER BY i.data_inscricao,i.id_inscricao) AS ordem,
               COUNT(*) OVER (PARTITION BY i.id_participante) AS inscricoes
        FROM evento v
        JOIN edicao e ON e.id_evento = v.id_evento
        JOIN inscricao i ON i.id_edicao = e.id_edicao
        WHERE v.id_evento=1
    ) t
    WHERE t.ordem=1 AND t.inscricoes>1
    ORDER BY t.id_participante
),
checagens AS (
    SELECT 'A01' AS consulta, 6 AS linhas_esperadas, COUNT(*) AS linhas_observadas,
           COUNT(CASE WHEN t.dia=DATE '2022-06-19' AND t.acumulado=6 THEN 1 END) AS referencias_encontradas
    FROM a01 t
    UNION ALL
    SELECT 'A02' AS consulta, 5000 AS linhas_esperadas, COUNT(*) AS linhas_observadas,
           COUNT(CASE WHEN t.id_edicao=501 AND t.total=5 AND t.variacao=-1 THEN 1 END) AS referencias_encontradas
    FROM a02 t
    UNION ALL
    SELECT 'A03' AS consulta, 2500 AS linhas_esperadas, COUNT(*) AS linhas_observadas,
           COUNT(CASE WHEN t.id_edicao=1 AND t.categoria='Geral' AND t.valor_pendente=150 THEN 1 END) AS referencias_encontradas
    FROM a03 t
    UNION ALL
    SELECT 'A04' AS consulta, 6 AS linhas_esperadas, COUNT(*) AS linhas_observadas,
           COUNT(CASE WHEN t.canal='INDICACAO' AND t.inscricoes=5 AND t.total_evento=25 THEN 1 END) AS referencias_encontradas
    FROM a04 t
    UNION ALL
    SELECT 'A05' AS consulta, 4 AS linhas_esperadas, COUNT(*) AS linhas_observadas,
           COUNT(CASE WHEN t.id_participante=1 AND t.edicoes=2 AND t.total_pago=200 THEN 1 END) AS referencias_encontradas
    FROM a05 t
    UNION ALL
    SELECT 'A06' AS consulta, 1 AS linhas_esperadas, COUNT(*) AS linhas_observadas,
           COUNT(CASE WHEN t.id_edicao=1 AND t.total=6 THEN 1 END) AS referencias_encontradas
    FROM a06 t
    UNION ALL
    SELECT 'A07' AS consulta, 500 AS linhas_esperadas, COUNT(*) AS linhas_observadas,
           COUNT(CASE WHEN t.id_evento=1 AND t.pessoas_recorrentes_com_preco_anterior=5 THEN 1 END) AS referencias_encontradas
    FROM a07 t
    UNION ALL
    SELECT 'A08' AS consulta, 10 AS linhas_esperadas, COUNT(*) AS linhas_observadas,
           COUNT(CASE WHEN t.posicao=1 AND t.id_evento=1 AND t.bruto=1120 AND t.bruto_geral=500170 THEN 1 END) AS referencias_encontradas
    FROM a08 t
    UNION ALL
    SELECT 'A09' AS consulta, 2001 AS linhas_esperadas, COUNT(*) AS linhas_observadas,
           COUNT(CASE WHEN t.id_participante=1501 AND t.total=2 THEN 1 END) AS referencias_encontradas
    FROM a09 t
    UNION ALL
    SELECT 'A10' AS consulta, 12 AS linhas_esperadas, COUNT(*) AS linhas_observadas,
           COUNT(CASE WHEN t.id_participante=1 AND t.id_edicao=1 AND t.situacao='PAGA' THEN 1 END) AS referencias_encontradas
    FROM a10 t
)
SELECT CURRENT_CATALOG AS base, consulta, linhas_esperadas, linhas_observadas, referencias_encontradas,
       CASE WHEN linhas_observadas=linhas_esperadas AND referencias_encontradas=1
            THEN 'PASSOU' ELSE 'DIVERGIU' END AS resultado
FROM checagens
ORDER BY consulta;

-- LOTE 05 — A11 a A20
WITH
a11 AS (
    SELECT t.ano,t.modalidade,t.pessoas,t.pessoas_sem_cpf
    FROM (
        SELECT EXTRACT(YEAR FROM e.data_inicio) AS ano,e.modalidade,
               COUNT(DISTINCT i.id_participante) AS pessoas,COUNT(DISTINCT CASE WHEN p.cpf IS NULL THEN p.id_participante END) AS pessoas_sem_cpf,
               DENSE_RANK() OVER (
                   PARTITION BY EXTRACT(YEAR FROM e.data_inicio)
                   ORDER BY COUNT(DISTINCT i.id_participante) DESC
               ) AS posicao
        FROM edicao e
        JOIN inscricao i ON i.id_edicao=e.id_edicao
        JOIN participante p ON p.id_participante=i.id_participante
        GROUP BY EXTRACT(YEAR FROM e.data_inicio),e.modalidade
    ) t
    WHERE t.posicao=1
    ORDER BY t.ano,t.modalidade
),
a12 AS (
    SELECT t.id_edicao,t.categoria,t.id_inscricao,t.dia,t.contratado,t.vigente
    FROM (
        SELECT e.id_edicao,c.nome AS categoria,i.id_inscricao,i.data_inscricao AS dia,
               i.valor_contratado AS contratado,c.preco_vigente AS vigente,
               ROW_NUMBER() OVER (PARTITION BY c.id_categoria ORDER BY i.data_inscricao,i.id_inscricao) AS ordem
        FROM edicao e
        JOIN inscricao i ON i.id_edicao = e.id_edicao
        JOIN categoria c ON c.id_categoria = i.id_categoria
        WHERE e.id_edicao=1
    ) t
    WHERE t.ordem=1
    ORDER BY t.categoria
),
a13 AS (
    SELECT t.id_evento,t.evento,t.id_categoria,t.categoria,t.inscricoes,t.pagas,t.percentual_pago
    FROM (
        SELECT v.id_evento,v.nome AS evento,c.id_categoria,c.nome AS categoria,
               COUNT(*) AS inscricoes,COUNT(CASE WHEN i.situacao='PAGA' THEN 1 END) AS pagas,
               100.00*COUNT(CASE WHEN i.situacao='PAGA' THEN 1 END)/COUNT(*) AS percentual_pago,
               DENSE_RANK() OVER (
                   PARTITION BY v.id_evento
                   ORDER BY 100.00*COUNT(CASE WHEN i.situacao='PAGA' THEN 1 END)/COUNT(*) DESC
               ) AS posicao
        FROM evento v
        JOIN edicao e ON e.id_evento = v.id_evento
        JOIN inscricao i ON i.id_edicao = e.id_edicao
        JOIN categoria c ON c.id_categoria = i.id_categoria
        GROUP BY v.id_evento,v.nome,c.id_categoria,c.nome
    ) t
    WHERE t.posicao=1
    ORDER BY t.id_evento,t.id_categoria
),
a14 AS (
    SELECT v.nome AS evento,e.id_edicao,i.canal_divulgacao AS canal,COUNT(*) AS inscricoes,
           SUM(COUNT(*)) OVER () AS total_informado,
           SUM(COUNT(*)) OVER (
               ORDER BY COUNT(*) DESC,i.canal_divulgacao ROWS UNBOUNDED PRECEDING
           ) AS acumulado_por_volume
    FROM evento v
    JOIN edicao e ON e.id_evento = v.id_evento
    JOIN inscricao i ON i.id_edicao = e.id_edicao
    WHERE e.id_edicao=1 AND i.canal_divulgacao IS NOT NULL
    GROUP BY v.nome,e.id_edicao,i.canal_divulgacao
    ORDER BY inscricoes DESC,canal
),
a15 AS (
    SELECT t.evento,t.id_edicao,t.dia,t.novas
    FROM (
        SELECT v.nome AS evento,e.id_edicao,i.data_inscricao AS dia,COUNT(*) AS novas,
               DENSE_RANK() OVER (PARTITION BY e.id_edicao ORDER BY COUNT(*) DESC) AS pico
        FROM evento v
        JOIN edicao e ON e.id_evento = v.id_evento
        JOIN inscricao i ON i.id_edicao = e.id_edicao
        WHERE e.data_inicio BETWEEN DATE '2022-01-01' AND DATE '2022-12-31'
        GROUP BY v.nome,e.id_edicao,i.data_inscricao
    ) t
    WHERE t.pico=1
    ORDER BY t.id_edicao,t.dia
),
a16 AS (
    SELECT i.id_participante,v.id_evento,v.nome AS evento,COUNT(DISTINCT EXTRACT(YEAR FROM e.data_inicio)) AS anos,
           COUNT(CASE WHEN i.situacao='PENDENTE' THEN 1 END) AS pendencias
    FROM evento v
    JOIN edicao e ON e.id_evento=v.id_evento
    JOIN inscricao i ON i.id_edicao=e.id_edicao
    GROUP BY i.id_participante,v.id_evento,v.nome
    HAVING COUNT(DISTINCT EXTRACT(YEAR FROM e.data_inicio))>1
       AND EXISTS (
           SELECT 1 FROM inscricao ip JOIN edicao ep ON ep.id_edicao=ip.id_edicao
           WHERE ip.id_participante=i.id_participante AND ep.id_evento=v.id_evento AND ip.situacao='PENDENTE'
       )
    ORDER BY pendencias DESC,v.id_evento,i.id_participante
),
a17 AS (
    SELECT v.nome AS evento,c.nome AS categoria,COUNT(*) AS canceladas,
           SUM(i.valor_contratado) AS total_cancelado,
           100.00*SUM(i.valor_contratado)/SUM(SUM(i.valor_contratado)) OVER () AS participacao
    FROM evento v
    JOIN edicao e ON e.id_evento = v.id_evento
    JOIN inscricao i ON i.id_edicao = e.id_edicao
    JOIN categoria c ON c.id_categoria = i.id_categoria
    WHERE v.id_evento=1 AND i.situacao='CANCELADA'
    GROUP BY v.nome,c.nome
    ORDER BY total_cancelado DESC,c.nome
),
a18 AS (
    SELECT v.nome AS evento,e.id_edicao,COUNT(*) AS inscricoes,
           SUM(CASE WHEN i.situacao='PAGA' THEN i.valor_contratado ELSE 0 END) AS bruto,
           SUM(CASE WHEN i.situacao='PAGA' THEN i.valor_contratado ELSE 0 END)/COUNT(*) AS bruto_por_inscricao
    FROM evento v
    JOIN edicao e ON e.id_evento = v.id_evento
    JOIN inscricao i ON i.id_edicao = e.id_edicao
    GROUP BY v.nome,e.id_edicao
    HAVING SUM(CASE WHEN i.situacao='PAGA' THEN i.valor_contratado ELSE 0 END)/COUNT(*) >
           (SELECT SUM(CASE WHEN situacao='PAGA' THEN valor_contratado ELSE 0 END)/COUNT(*) FROM inscricao)
    ORDER BY bruto_por_inscricao DESC,e.id_edicao
),
a19 AS (
    SELECT e.id_edicao,c.nome AS categoria,i.situacao,COUNT(*) AS inscricoes,SUM(i.valor_contratado) AS valor,
           SUM(SUM(i.valor_contratado)) OVER (PARTITION BY c.id_categoria) AS total_categoria,
           100.00*SUM(i.valor_contratado)/SUM(SUM(i.valor_contratado)) OVER (PARTITION BY c.id_categoria) AS percentual
    FROM edicao e
    JOIN inscricao i ON i.id_edicao = e.id_edicao
    JOIN categoria c ON c.id_categoria = i.id_categoria
    WHERE e.id_edicao=1
    GROUP BY e.id_edicao,c.id_categoria,c.nome,i.situacao
    ORDER BY c.nome,valor DESC,i.situacao
),
a20 AS (
    SELECT t.evento,t.id_edicao,t.dia,t.abertura_inscricoes,t.inscricoes_do_dia
    FROM (
        SELECT v.nome AS evento,e.id_edicao,i.data_inscricao AS dia,
               e.abertura_inscricoes,
               COUNT(*) AS inscricoes_do_dia,
               ROW_NUMBER() OVER (PARTITION BY e.id_edicao ORDER BY i.data_inscricao) AS ordem
        FROM evento v
        JOIN edicao e ON e.id_evento = v.id_evento
        JOIN inscricao i ON i.id_edicao = e.id_edicao
        GROUP BY v.nome,e.id_edicao,e.abertura_inscricoes,i.data_inscricao
    ) t
    WHERE t.ordem=5
    ORDER BY t.dia,t.id_edicao
),
checagens AS (
    SELECT 'A11' AS consulta, 8 AS linhas_esperadas, COUNT(*) AS linhas_observadas,
           COUNT(CASE WHEN t.ano=2022 AND t.modalidade='PRESENCIAL' AND t.pessoas=836 THEN 1 END) AS referencias_encontradas
    FROM a11 t
    UNION ALL
    SELECT 'A12' AS consulta, 2 AS linhas_esperadas, COUNT(*) AS linhas_observadas,
           COUNT(CASE WHEN t.categoria='Estudante' AND t.id_inscricao=1 AND t.contratado=100 AND t.vigente=120 THEN 1 END) AS referencias_encontradas
    FROM a12 t
    UNION ALL
    SELECT 'A13' AS consulta, 500 AS linhas_esperadas, COUNT(*) AS linhas_observadas,
           COUNT(CASE WHEN t.id_evento=1 AND t.id_categoria=2 AND t.inscricoes=10 THEN 1 END) AS referencias_encontradas
    FROM a13 t
    UNION ALL
    SELECT 'A14' AS consulta, 3 AS linhas_esperadas, COUNT(*) AS linhas_observadas,
           COUNT(CASE WHEN t.canal='SITE_EVENTO' AND t.inscricoes=3 AND t.total_informado=6 THEN 1 END) AS referencias_encontradas
    FROM a14 t
    UNION ALL
    SELECT 'A15' AS consulta, 2501 AS linhas_esperadas, COUNT(*) AS linhas_observadas,
           COUNT(CASE WHEN t.id_edicao=1 AND t.dia=DATE '2022-06-19' AND t.novas=1 THEN 1 END) AS referencias_encontradas
    FROM a15 t
    UNION ALL
    SELECT 'A16' AS consulta, 2000 AS linhas_esperadas, COUNT(*) AS linhas_observadas,
           COUNT(CASE WHEN t.id_evento=2 AND t.id_participante=2 AND t.pendencias=2 THEN 1 END) AS referencias_encontradas
    FROM a16 t
    UNION ALL
    SELECT 'A17' AS consulta, 2 AS linhas_esperadas, COUNT(*) AS linhas_observadas,
           COUNT(CASE WHEN t.categoria='Estudante' AND t.total_cancelado=500 THEN 1 END) AS referencias_encontradas
    FROM a17 t
    UNION ALL
    SELECT 'A18' AS consulta, 1500 AS linhas_esperadas, COUNT(*) AS linhas_observadas,
           COUNT(CASE WHEN t.id_edicao=1 AND t.bruto=370 THEN 1 END) AS referencias_encontradas
    FROM a18 t
    UNION ALL
    SELECT 'A19' AS consulta, 5 AS linhas_esperadas, COUNT(*) AS linhas_observadas,
           COUNT(CASE WHEN t.categoria='Estudante' AND t.situacao='PAGA' AND t.valor=220 AND t.total_categoria=420 THEN 1 END) AS referencias_encontradas
    FROM a19 t
    UNION ALL
    SELECT 'A20' AS consulta, 1999 AS linhas_esperadas, COUNT(*) AS linhas_observadas,
           COUNT(CASE WHEN t.id_edicao=1 AND t.dia=DATE '2022-02-02' AND t.abertura_inscricoes=DATE '2022-01-05' THEN 1 END) AS referencias_encontradas
    FROM a20 t
)
SELECT CURRENT_CATALOG AS base, consulta, linhas_esperadas, linhas_observadas, referencias_encontradas,
       CASE WHEN linhas_observadas=linhas_esperadas AND referencias_encontradas=1
            THEN 'PASSOU' ELSE 'DIVERGIU' END AS resultado
FROM checagens
ORDER BY consulta;
