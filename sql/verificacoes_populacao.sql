-- Executar os blocos separadamente após a carga, antes dos testes.
-- P00: quantidades e requisito de pelo menos três tabelas com 5000 linhas.
SELECT 'evento' AS tabela, COUNT(*) AS quantidade FROM evento
UNION ALL
SELECT 'edicao' AS tabela, COUNT(*) AS quantidade FROM edicao
UNION ALL
SELECT 'participante' AS tabela, COUNT(*) AS quantidade FROM participante
UNION ALL
SELECT 'categoria' AS tabela, COUNT(*) AS quantidade FROM categoria
UNION ALL
SELECT 'inscricao' AS tabela, COUNT(*) AS quantidade FROM inscricao
ORDER BY tabela;
-- P01: diferença versus carga determinística. Zero linhas.
SELECT tabela,obtido,esperado FROM (
SELECT 'evento' AS tabela,COUNT(*) AS obtido,500 AS esperado FROM evento
UNION ALL
SELECT 'edicao' AS tabela,COUNT(*) AS obtido,5000 AS esperado FROM edicao
UNION ALL
SELECT 'participante' AS tabela,COUNT(*) AS obtido,6000 AS esperado FROM participante
UNION ALL
SELECT 'categoria' AS tabela,COUNT(*) AS obtido,2 AS esperado FROM categoria
UNION ALL
SELECT 'inscricao' AS tabela,COUNT(*) AS obtido,12000 AS esperado FROM inscricao
) AS contagens WHERE obtido<>esperado;
-- P02: estados. PAGA 4001, PENDENTE 4000, CANCELADA 3999.
SELECT situacao,COUNT(*) AS quantidade FROM inscricao GROUP BY situacao ORDER BY situacao;
-- P03: SITE_EVENTO 1996, REDE_SOCIAL 2002, EMAIL 2001, INDICACAO 2002, OUTRO 2001, NULL 1998.
SELECT canal_divulgacao,COUNT(*) AS quantidade FROM inscricao GROUP BY canal_divulgacao ORDER BY canal_divulgacao;
-- P04A: CPF opcional; 1200 sem CPF.
SELECT COUNT(*) AS sem_cpf FROM participante WHERE cpf IS NULL;
-- P04B: homônimos; dois Alex com contato comum e CPFs diferentes.
SELECT id_participante,nome_completo,email,cpf FROM participante WHERE id_participante IN (1,2) ORDER BY id_participante;
-- P05: distribuição por categoria/valor. Estudante 6000 de 100 e 1 de 120; Geral 5999 de 150.
SELECT c.nome,c.preco_vigente,i.valor_contratado,COUNT(*) AS quantidade
FROM inscricao i JOIN categoria c ON c.id_categoria=i.id_categoria
GROUP BY c.nome,c.preco_vigente,i.valor_contratado
ORDER BY c.nome,i.valor_contratado;

-- P06: cobertura das edições; esperado 5000 / 2500 / 2500 / 2500 / 2500 nessa ordem.
WITH cobertura AS (
    SELECT e.id_edicao, COUNT(i.id_inscricao) AS inscricoes,
           COUNT(DISTINCT i.id_categoria) AS categorias,
           COUNT(DISTINCT i.data_inscricao) AS dias
    FROM edicao e LEFT JOIN inscricao i ON i.id_edicao=e.id_edicao
    GROUP BY e.id_edicao
)
SELECT COUNT(*) AS edicoes,
       COUNT(CASE WHEN inscricoes>0 THEN 1 END) AS com_inscricoes,
       COUNT(CASE WHEN inscricoes=0 THEN 1 END) AS sem_inscricoes,
       COUNT(CASE WHEN categorias=2 THEN 1 END) AS com_duas_categorias,
       COUNT(CASE WHEN dias>1 THEN 1 END) AS com_datas_distintas
FROM cobertura;

-- P07: cada situação ocorre com os cinco canais e com ausência de canal; 18 linhas.
SELECT situacao,canal_divulgacao,COUNT(*) AS quantidade
FROM inscricao GROUP BY situacao,canal_divulgacao ORDER BY situacao,canal_divulgacao;
