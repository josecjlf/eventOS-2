-- EventOS — Marco 2. Consultas intermediárias I01–I30.
-- Base: carga oficial do Marco 2, após 01_estrutura.sql e 02_carga.sql.
-- Executar como proprietário na base de teste. Selecione o bloco de interesse.
-- Consulte docs/catalogo_consultas.md e use a validação em lotes em testes/.

-- I01 — Quantas inscrições cada edição do evento recebeu, inclusive as vazias?
-- RF1, RF26
SELECT v.nome AS evento,e.id_edicao,e.designacao,COUNT(i.id_inscricao) AS total
FROM evento v
JOIN edicao e ON e.id_evento = v.id_evento
LEFT JOIN inscricao i ON i.id_edicao = e.id_edicao
WHERE v.id_evento=1
GROUP BY v.nome,e.id_edicao,e.designacao
ORDER BY e.id_edicao;

-- I02 — Como as inscrições se distribuem por situação e ano no evento?
-- RF1, RF9, RF26
SELECT v.nome AS evento,EXTRACT(YEAR FROM e.data_inicio) AS ano,i.situacao,COUNT(*) AS total
FROM evento v
JOIN edicao e ON e.id_evento = v.id_evento
JOIN inscricao i ON i.id_edicao = e.id_edicao
WHERE v.id_evento=1
GROUP BY v.nome,EXTRACT(YEAR FROM e.data_inicio),i.situacao
ORDER BY ano,i.situacao;

-- I03 — Qual é o recebimento bruto atual de cada evento?
-- RF13, RF26, RF27
SELECT v.id_evento,v.nome AS evento,SUM(i.valor_contratado) AS bruto
FROM evento v
JOIN edicao e ON e.id_evento = v.id_evento
JOIN inscricao i ON i.id_edicao = e.id_edicao
WHERE i.situacao='PAGA'
GROUP BY v.id_evento,v.nome
ORDER BY bruto DESC,v.id_evento;

-- I04 — Quanto cada categoria ainda tem pendente na edição escolhida?
-- RF5, RF9, RF26
SELECT e.id_edicao,c.nome AS categoria,COUNT(*) AS total,SUM(i.valor_contratado) AS valor_pendente
FROM edicao e
JOIN inscricao i ON i.id_edicao = e.id_edicao
JOIN categoria c ON c.id_categoria = i.id_categoria
WHERE e.id_edicao=1 AND i.situacao='PENDENTE'
GROUP BY e.id_edicao,c.nome
ORDER BY valor_pendente DESC,c.nome;

-- I05 — Como o cancelamento muda por ano, modalidade e categoria?
-- RF1, RF5, RF9, RF26
SELECT EXTRACT(YEAR FROM e.data_inicio) AS ano,e.modalidade,c.nome AS categoria,
       COUNT(*) AS inscricoes,
       COUNT(CASE WHEN i.situacao='CANCELADA' THEN 1 END) AS canceladas,
       100.00*COUNT(CASE WHEN i.situacao='CANCELADA' THEN 1 END)/COUNT(*) AS percentual_canceladas
FROM edicao e
JOIN inscricao i ON i.id_edicao = e.id_edicao
JOIN categoria c ON c.id_categoria = i.id_categoria
GROUP BY EXTRACT(YEAR FROM e.data_inicio),e.modalidade,c.nome
ORDER BY ano,e.modalidade,c.nome;

-- I06 — Quantas inscrições de janeiro entram por dia na edição escolhida?
-- RF6, RF26
SELECT v.nome AS evento,e.id_edicao,i.data_inscricao AS dia,COUNT(*) AS total
FROM evento v
JOIN edicao e ON e.id_evento = v.id_evento
JOIN inscricao i ON i.id_edicao = e.id_edicao
WHERE e.id_edicao=1 AND i.data_inscricao BETWEEN DATE '2022-01-05' AND DATE '2022-01-31'
GROUP BY v.nome,e.id_edicao,i.data_inscricao
ORDER BY dia;

-- I07 — Quais canais trouxeram inscrições para cada edição do evento?
-- RF26, RE1
SELECT v.nome AS evento,e.id_edicao,i.canal_divulgacao AS canal,COUNT(*) AS total
FROM evento v
JOIN edicao e ON e.id_evento = v.id_evento
JOIN inscricao i ON i.id_edicao = e.id_edicao
WHERE v.id_evento=1
GROUP BY v.nome,e.id_edicao,i.canal_divulgacao
ORDER BY e.id_edicao,canal;

-- I08 — Quais edições com inscrições dependem de uma única quitação reconhecida?
-- RF9, RF13, RF26
SELECT v.nome AS evento,e.id_edicao,COUNT(*) AS inscricoes,
       COUNT(CASE WHEN i.situacao='PAGA' THEN 1 END) AS pagas
FROM evento v
JOIN edicao e ON e.id_evento = v.id_evento
JOIN inscricao i ON i.id_edicao = e.id_edicao
GROUP BY v.nome,e.id_edicao
HAVING COUNT(CASE WHEN i.situacao='PAGA' THEN 1 END)=1
ORDER BY e.id_edicao;

-- I09 — Quanto os contratos de Estudante ficam abaixo da oferta atual em cada edição?
-- RF5, RF26, RF27
SELECT e.id_edicao,c.nome AS categoria,COUNT(*) AS contratos,
       SUM(c.preco_vigente-i.valor_contratado) AS diferenca
FROM edicao e
JOIN inscricao i ON i.id_edicao = e.id_edicao
JOIN categoria c ON c.id_categoria = i.id_categoria
WHERE c.id_categoria=1 AND i.valor_contratado<c.preco_vigente
GROUP BY e.id_edicao,c.nome
ORDER BY diferenca DESC,e.id_edicao;

-- I10 — Qual é o intervalo histórico de valores contratados por modalidade e categoria?
-- RF5, RF6, RF26, RF27
SELECT e.modalidade,c.nome AS categoria,MIN(i.valor_contratado) AS menor,
       MAX(i.valor_contratado) AS maior,AVG(i.valor_contratado) AS media
FROM edicao e
JOIN inscricao i ON i.id_edicao = e.id_edicao
JOIN categoria c ON c.id_categoria = i.id_categoria
GROUP BY e.modalidade,c.nome
ORDER BY e.modalidade,c.nome;

-- I11 — Que categorias contribuíram para o bruto de cada ano de realização?
-- RF5, RF13, RF26
SELECT EXTRACT(YEAR FROM e.data_inicio) AS ano,c.nome AS categoria,
       SUM(i.valor_contratado) AS bruto,COUNT(*) AS pagas
FROM edicao e
JOIN inscricao i ON i.id_edicao = e.id_edicao
JOIN categoria c ON c.id_categoria = i.id_categoria
WHERE i.situacao='PAGA'
GROUP BY EXTRACT(YEAR FROM e.data_inicio),c.nome
ORDER BY ano,c.nome;

-- I12 — Em quais eventos há inscrições do participante escolhido?
-- RF3, RF1, RF26
SELECT i.id_participante,v.id_evento,v.nome AS evento,COUNT(*) AS total
FROM evento v
JOIN edicao e ON e.id_evento = v.id_evento
JOIN inscricao i ON i.id_edicao = e.id_edicao
WHERE i.id_participante=1
GROUP BY i.id_participante,v.id_evento,v.nome
ORDER BY v.id_evento;

-- I13 — Quanto cada edição de 2022 tem em contratos cancelados?
-- RF9, RF26, RF27
SELECT v.nome AS evento,e.id_edicao,SUM(i.valor_contratado) AS valor_cancelado
FROM evento v
JOIN edicao e ON e.id_evento = v.id_evento
JOIN inscricao i ON i.id_edicao = e.id_edicao
WHERE e.data_inicio BETWEEN DATE '2022-01-01' AND DATE '2022-12-31'
  AND i.situacao='CANCELADA'
GROUP BY v.nome,e.id_edicao
ORDER BY valor_cancelado DESC,e.id_edicao;

-- I14 — Quantas pessoas distintas foram alcançadas por modalidade no evento?
-- RF3, RF1, RF26
SELECT v.nome AS evento,e.modalidade,COUNT(DISTINCT i.id_participante) AS pessoas
FROM evento v
JOIN edicao e ON e.id_evento = v.id_evento
JOIN inscricao i ON i.id_edicao = e.id_edicao
WHERE v.id_evento=1
GROUP BY v.nome,e.modalidade
ORDER BY e.modalidade;

-- I15 — Quanto do bruto de cada evento vem de inscrições com e-mail ou indicação como canal?
-- RF13, RF26, RE1
SELECT v.id_evento,v.nome AS evento,i.canal_divulgacao AS canal,SUM(i.valor_contratado) AS bruto
FROM evento v
JOIN edicao e ON e.id_evento = v.id_evento
JOIN inscricao i ON i.id_edicao = e.id_edicao
WHERE i.situacao='PAGA' AND i.canal_divulgacao IN ('EMAIL','INDICACAO')
GROUP BY v.id_evento,v.nome,i.canal_divulgacao
ORDER BY v.id_evento,canal;

-- I16 — Como os estados se distribuem nas duas categorias da edição?
-- RF5, RF9, RF26
SELECT e.id_edicao,c.nome AS categoria,i.situacao,COUNT(*) AS total
FROM edicao e
JOIN inscricao i ON i.id_edicao = e.id_edicao
JOIN categoria c ON c.id_categoria = i.id_categoria
WHERE e.id_edicao=1
GROUP BY e.id_edicao,c.nome,i.situacao
ORDER BY c.nome,i.situacao;

-- I17 — Quais edições estão sem inscrição e quando abre a janela de cada uma?
-- RF1, RF6, RF26
SELECT v.nome AS evento,e.id_edicao,e.designacao,e.abertura_inscricoes
FROM evento v
JOIN edicao e ON e.id_evento = v.id_evento
LEFT JOIN inscricao i ON i.id_edicao = e.id_edicao
GROUP BY v.nome,e.id_edicao,e.designacao,e.abertura_inscricoes
HAVING COUNT(i.id_inscricao)=0
ORDER BY e.abertura_inscricoes,e.id_edicao;

-- I18 — Quantas inscrições da edição ocorreram nos limites da janela, por categoria?
-- RF5, RF6, RF26
SELECT e.id_edicao,c.nome AS categoria,
       CASE WHEN i.data_inscricao=e.abertura_inscricoes THEN 'ABERTURA' ELSE 'FECHAMENTO' END AS extremo,
       COUNT(*) AS total
FROM edicao e
JOIN inscricao i ON i.id_edicao = e.id_edicao
JOIN categoria c ON c.id_categoria = i.id_categoria
WHERE e.id_edicao=1 AND i.data_inscricao IN (e.abertura_inscricoes,e.fechamento_inscricoes)
GROUP BY e.id_edicao,c.nome,
         CASE WHEN i.data_inscricao=e.abertura_inscricoes THEN 'ABERTURA' ELSE 'FECHAMENTO' END
ORDER BY extremo,c.nome;

-- I19 — Qual é a taxa de quitação por modalidade e categoria?
-- RF5, RF13, RF26
SELECT e.modalidade,c.nome AS categoria,COUNT(*) AS inscricoes,
       COUNT(CASE WHEN i.situacao='PAGA' THEN 1 END) AS pagas,
       100.00*COUNT(CASE WHEN i.situacao='PAGA' THEN 1 END)/COUNT(*) AS percentual_pago
FROM edicao e
JOIN inscricao i ON i.id_edicao = e.id_edicao
JOIN categoria c ON c.id_categoria = i.id_categoria
GROUP BY e.modalidade,c.nome
ORDER BY e.modalidade,c.nome;

-- I20 — Em que ordem tratar os pedidos pendentes da edição escolhida?
-- RF9, RF26
SELECT v.nome AS evento,e.id_edicao,i.id_inscricao,i.data_inscricao,i.valor_contratado,
       ROW_NUMBER() OVER (ORDER BY i.data_inscricao,i.id_inscricao) AS posicao
FROM evento v
JOIN edicao e ON e.id_evento = v.id_evento
JOIN inscricao i ON i.id_edicao = e.id_edicao
WHERE e.id_edicao=2 AND i.situacao='PENDENTE'
ORDER BY posicao;

-- I21 — Quantas pessoas sem CPF informado se inscreveram por ano e categoria?
-- RF3, RF5, RF26, RF30
SELECT EXTRACT(YEAR FROM e.data_inicio) AS ano,c.nome AS categoria,
       COUNT(DISTINCT p.id_participante) AS pessoas
FROM edicao e
JOIN inscricao i ON i.id_edicao = e.id_edicao
JOIN categoria c ON c.id_categoria = i.id_categoria
JOIN participante p ON p.id_participante=i.id_participante
WHERE p.cpf IS NULL
GROUP BY EXTRACT(YEAR FROM e.data_inicio),c.nome
ORDER BY ano,c.nome;

-- I22 — Em quantas edições e inscrições de cada evento falta o canal?
-- RF26, RE1
SELECT v.id_evento,v.nome AS evento,COUNT(DISTINCT e.id_edicao) AS edicoes_afetadas,
       COUNT(*) AS sem_canal
FROM evento v
JOIN edicao e ON e.id_evento = v.id_evento
JOIN inscricao i ON i.id_edicao = e.id_edicao
WHERE i.canal_divulgacao IS NULL
GROUP BY v.id_evento,v.nome
ORDER BY edicoes_afetadas DESC,sem_canal DESC,v.id_evento;

-- I23 — Qual é a diferença entre o bruto quitado e o total hipotético com preços de hoje?
-- RF5, RF13, RF26, RF27
SELECT e.modalidade,c.nome AS categoria,SUM(i.valor_contratado) AS bruto,
       SUM(c.preco_vigente) AS total_hipotetico,SUM(c.preco_vigente-i.valor_contratado) AS diferenca
FROM edicao e
JOIN inscricao i ON i.id_edicao = e.id_edicao
JOIN categoria c ON c.id_categoria = i.id_categoria
WHERE i.situacao='PAGA'
GROUP BY e.modalidade,c.nome
ORDER BY e.modalidade,diferenca DESC,c.nome;

-- I24 — Como se distribui a situação atual das inscrições de um cadastro por modalidade no evento?
-- RF3, RF9, RF13, RF26
SELECT i.id_participante,v.nome AS evento,e.modalidade,COUNT(*) AS inscricoes,
       COUNT(CASE WHEN i.situacao='PAGA' THEN 1 END) AS pagas,
       COUNT(CASE WHEN i.situacao='PENDENTE' THEN 1 END) AS pendentes
FROM evento v
JOIN edicao e ON e.id_evento = v.id_evento
JOIN inscricao i ON i.id_edicao = e.id_edicao
WHERE i.id_participante=1 AND v.id_evento=1
GROUP BY i.id_participante,v.nome,e.modalidade
ORDER BY e.modalidade;

-- I25 — Quantas inscrições de cada categoria entraram nos primeiros 15 dias das edições do evento?
-- RF1, RF5, RF6, RF26
SELECT v.nome AS evento,e.id_edicao,c.nome AS categoria,COUNT(*) AS total
FROM evento v
JOIN edicao e ON e.id_evento = v.id_evento
JOIN inscricao i ON i.id_edicao = e.id_edicao
JOIN categoria c ON c.id_categoria = i.id_categoria
WHERE v.id_evento=1
  AND i.data_inscricao BETWEEN e.abertura_inscricoes AND e.abertura_inscricoes+INTERVAL '14' DAY
GROUP BY v.nome,e.id_edicao,c.nome
ORDER BY e.id_edicao,c.nome;

-- I26 — Em quais eventos uma categoria teve adesão em pelo menos três edições?
-- RF1, RF5, RF26
SELECT v.id_evento,v.nome AS evento,c.nome AS categoria,COUNT(DISTINCT e.id_edicao) AS edicoes
FROM evento v
JOIN edicao e ON e.id_evento = v.id_evento
JOIN inscricao i ON i.id_edicao = e.id_edicao
JOIN categoria c ON c.id_categoria = i.id_categoria
GROUP BY v.id_evento,v.nome,c.nome
HAVING COUNT(DISTINCT e.id_edicao)>=3
ORDER BY edicoes DESC,v.id_evento,c.nome;

-- I27 — Quais foram as primeiras e últimas datas de adesão de cada categoria na edição de 2022?
-- RF1, RF5, RF6, RF26
SELECT v.nome AS evento,e.id_edicao,c.nome AS categoria,
       MIN(i.data_inscricao) AS primeira,MAX(i.data_inscricao) AS ultima
FROM evento v
JOIN edicao e ON e.id_evento = v.id_evento
JOIN inscricao i ON i.id_edicao = e.id_edicao
JOIN categoria c ON c.id_categoria = i.id_categoria
WHERE v.id_evento=1 AND e.data_inicio BETWEEN DATE '2022-01-01' AND DATE '2022-12-31'
GROUP BY v.nome,e.id_edicao,c.nome
ORDER BY c.nome;

-- I28 — Quais cadastros retornaram em mais de uma edição de um mesmo evento?
-- RF1, RF3, RF26
SELECT v.id_evento,v.nome AS evento,i.id_participante,COUNT(DISTINCT e.id_edicao) AS edicoes
FROM evento v
JOIN edicao e ON e.id_evento = v.id_evento
JOIN inscricao i ON i.id_edicao = e.id_edicao
GROUP BY v.id_evento,v.nome,i.id_participante
HAVING COUNT(DISTINCT e.id_edicao)>1
ORDER BY v.id_evento,edicoes DESC,i.id_participante;

-- I29 — Quais edições tiveram adesão no fechamento e quantas categorias apareceram?
-- RF1, RF6, RF26
SELECT v.nome AS evento,e.id_edicao,e.fechamento_inscricoes,
       COUNT(*) AS total,COUNT(DISTINCT i.id_categoria) AS categorias
FROM evento v
JOIN edicao e ON e.id_evento = v.id_evento
JOIN inscricao i ON i.id_edicao = e.id_edicao
WHERE i.data_inscricao=e.fechamento_inscricoes
GROUP BY v.nome,e.id_edicao,e.fechamento_inscricoes
ORDER BY e.fechamento_inscricoes,e.id_edicao;

-- I30 — Qual veio imediatamente antes de cada inscrição na sequência cronológica da edição?
-- RF6, RF26
SELECT v.nome AS evento,e.id_edicao,i.id_inscricao,i.data_inscricao,
       LAG(i.data_inscricao) OVER (ORDER BY i.data_inscricao,i.id_inscricao) AS dia_anterior
FROM evento v
JOIN edicao e ON e.id_evento = v.id_evento
JOIN inscricao i ON i.id_edicao = e.id_edicao
WHERE e.id_edicao=1
ORDER BY i.data_inscricao,i.id_inscricao;
