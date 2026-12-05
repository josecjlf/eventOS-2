-- EventOS — Marco 2. Consultas avançadas A01–A20.
-- Base: carga oficial do Marco 2, após 01_estrutura.sql e 02_carga.sql.
-- Executar como proprietário na base de teste. Selecione o bloco de interesse.
-- Consulte docs/catalogo_consultas.md e use a validação em lotes em testes/.

-- A01 — Como evoluiu a adesão acumulada da edição ao longo dos dias com inscrições?
-- RF6, RF26
SELECT v.nome AS evento,e.id_edicao,i.data_inscricao AS dia,COUNT(*) AS novas,
       SUM(COUNT(*)) OVER (ORDER BY i.data_inscricao ROWS UNBOUNDED PRECEDING) AS acumulado
FROM evento v
JOIN edicao e ON e.id_evento = v.id_evento
JOIN inscricao i ON i.id_edicao = e.id_edicao
WHERE e.id_edicao=1
GROUP BY v.nome,e.id_edicao,i.data_inscricao
ORDER BY dia;

-- A02 — Como cada edição se compara à edição anterior do mesmo evento em volume de inscrições?
-- RF1, RF26
SELECT v.id_evento,v.nome AS evento,e.id_edicao,e.data_inicio,COUNT(i.id_inscricao) AS total,
       COUNT(i.id_inscricao)-LAG(COUNT(i.id_inscricao)) OVER (
           PARTITION BY v.id_evento ORDER BY e.data_inicio,e.id_edicao
       ) AS variacao
FROM evento v
JOIN edicao e ON e.id_evento = v.id_evento
LEFT JOIN inscricao i ON i.id_edicao = e.id_edicao
GROUP BY v.id_evento,v.nome,e.id_edicao,e.data_inicio
ORDER BY v.id_evento,e.data_inicio,e.id_edicao;

-- A03 — Qual categoria concentra o maior valor pendente em cada edição?
-- RF5, RF9, RF26, RF27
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
ORDER BY t.id_edicao,t.categoria;

-- A04 — Qual é a participação de cada canal no total de inscrições do evento?
-- RF26, RE1
SELECT v.nome AS evento,i.canal_divulgacao AS canal,COUNT(*) AS inscricoes,
       SUM(COUNT(*)) OVER () AS total_evento,
       100.00*COUNT(*)/SUM(COUNT(*)) OVER () AS percentual
FROM evento v
JOIN edicao e ON e.id_evento = v.id_evento
JOIN inscricao i ON i.id_edicao = e.id_edicao
WHERE v.id_evento=1
GROUP BY v.nome,i.canal_divulgacao
ORDER BY inscricoes DESC,canal;

-- A05 — Quanto os participantes que voltaram ao evento já quitaram?
-- RF3, RF13, RF26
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
ORDER BY total_pago DESC,i.id_participante;

-- A06 — Quais edições de 2022 ficaram acima da média de adesão do mesmo ano?
-- RF1, RF26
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
ORDER BY t.total DESC,t.id_edicao;

-- A07 — Quantos cadastros de cada evento contrataram abaixo do preço vigente em pelo menos duas edições?
-- RF1, RF3, RF5, RF26, RF27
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
ORDER BY pessoas_recorrentes_com_preco_anterior DESC,t.id_evento;

-- A08 — Quais são os dez eventos de maior bruto reconhecido, com participação no total?
-- RF13, RF26, RF27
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
ORDER BY t.posicao;

-- A09 — Quais cadastros escolheram todas as categorias do catálogo e em que período ocorreram suas edições?
-- RF3, RF5, RF26, RF27
SELECT i.id_participante,COUNT(*) AS total,SUM(c.preco_vigente-i.valor_contratado) AS diferenca_para_oferta_atual,
       MIN(e.data_inicio) AS primeira_realizacao,
       MAX(e.data_inicio) AS ultima_realizacao
FROM inscricao i
JOIN edicao e ON e.id_edicao=i.id_edicao
JOIN categoria c ON c.id_categoria=i.id_categoria
GROUP BY i.id_participante
HAVING COUNT(DISTINCT c.id_categoria)=(SELECT COUNT(*) FROM categoria)
   AND COUNT(DISTINCT c.id_categoria)>1
ORDER BY total DESC,i.id_participante;

-- A10 — Qual é a situação atual da primeira inscrição de cada cadastro que voltou ao evento?
-- RF1, RF3, RF9, RF26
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
ORDER BY t.id_participante;

-- A11 — Qual modalidade lidera em pessoas distintas em cada ano, e quantas delas estão sem CPF?
-- RF1, RF3, RF26, RF30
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
ORDER BY t.ano,t.modalidade;

-- A12 — Qual foi o valor contratado da primeira inscrição de cada categoria na edição?
-- RF5, RF6, RF26, RF27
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
ORDER BY t.categoria;

-- A13 — Qual categoria tem maior taxa de quitação dentro de cada evento?
-- RF5, RF13, RF26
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
ORDER BY t.id_evento,t.id_categoria;

-- A14 — Quanto cada canal informado contribuiu para as novas inscrições da edição, em ordem de volume?
-- RF26, RE1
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
ORDER BY inscricoes DESC,canal;

-- A15 — Quais dias registraram o pico de novas inscrições de cada edição em 2022?
-- RF1, RF6, RF26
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
ORDER BY t.id_edicao,t.dia;

-- A16 — Quais cadastros voltaram ao mesmo evento em anos distintos e têm pendências naquele evento?
-- RF1, RF3, RF9, RF26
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
ORDER BY pendencias DESC,v.id_evento,i.id_participante;

-- A17 — Qual categoria concentra os valores cancelados do evento e qual a sua participação?
-- RF5, RF9, RF26, RF27
SELECT v.nome AS evento,c.nome AS categoria,COUNT(*) AS canceladas,
       SUM(i.valor_contratado) AS total_cancelado,
       100.00*SUM(i.valor_contratado)/SUM(SUM(i.valor_contratado)) OVER () AS participacao
FROM evento v
JOIN edicao e ON e.id_evento = v.id_evento
JOIN inscricao i ON i.id_edicao = e.id_edicao
JOIN categoria c ON c.id_categoria = i.id_categoria
WHERE v.id_evento=1 AND i.situacao='CANCELADA'
GROUP BY v.nome,c.nome
ORDER BY total_cancelado DESC,c.nome;

-- A18 — Quais edições têm bruto por inscrição superior ao indicador global?
-- RF13, RF26, RF27
SELECT v.nome AS evento,e.id_edicao,COUNT(*) AS inscricoes,
       SUM(CASE WHEN i.situacao='PAGA' THEN i.valor_contratado ELSE 0 END) AS bruto,
       SUM(CASE WHEN i.situacao='PAGA' THEN i.valor_contratado ELSE 0 END)/COUNT(*) AS bruto_por_inscricao
FROM evento v
JOIN edicao e ON e.id_evento = v.id_evento
JOIN inscricao i ON i.id_edicao = e.id_edicao
GROUP BY v.nome,e.id_edicao
HAVING SUM(CASE WHEN i.situacao='PAGA' THEN i.valor_contratado ELSE 0 END)/COUNT(*) >
       (SELECT SUM(CASE WHEN situacao='PAGA' THEN valor_contratado ELSE 0 END)/COUNT(*) FROM inscricao)
ORDER BY bruto_por_inscricao DESC,e.id_edicao;

-- A19 — Quais estados têm mais peso financeiro dentro de cada categoria da edição?
-- RF5, RF9, RF26, RF27
SELECT e.id_edicao,c.nome AS categoria,i.situacao,COUNT(*) AS inscricoes,SUM(i.valor_contratado) AS valor,
       SUM(SUM(i.valor_contratado)) OVER (PARTITION BY c.id_categoria) AS total_categoria,
       100.00*SUM(i.valor_contratado)/SUM(SUM(i.valor_contratado)) OVER (PARTITION BY c.id_categoria) AS percentual
FROM edicao e
JOIN inscricao i ON i.id_edicao = e.id_edicao
JOIN categoria c ON c.id_categoria = i.id_categoria
WHERE e.id_edicao=1
GROUP BY e.id_edicao,c.id_categoria,c.nome,i.situacao
ORDER BY c.nome,valor DESC,i.situacao;

-- A20 — Quais edições chegaram ao quinto dia distinto de adesão, e em que data?
-- RF1, RF6, RF26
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
ORDER BY t.dia,t.id_edicao;
