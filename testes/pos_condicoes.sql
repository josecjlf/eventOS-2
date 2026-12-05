-- PC01: como proprietário, depois dos retestes. Resultado esperado em docs/ordem_execucao.md.
SELECT CURRENT_CATALOG AS base,CURRENT_USER AS usuario,c.preco_vigente AS preco_estudante,
       (SELECT COUNT(*) FROM inscricao) AS inscricoes,
       (SELECT COUNT(*) FROM inscricao WHERE id_inscricao IN (20001,20002,20003)) AS fixtures_restantes,
       (SELECT situacao FROM inscricao WHERE id_inscricao=1) AS situacao_1,
       (SELECT situacao FROM inscricao WHERE id_inscricao=2) AS situacao_2,
       (SELECT situacao FROM inscricao WHERE id_inscricao=5) AS situacao_5,
       (SELECT valor_contratado FROM inscricao WHERE id_inscricao=1) AS contrato_1,
       (SELECT abertura_inscricoes FROM edicao WHERE id_edicao=2501) AS abertura_2501
FROM categoria c WHERE c.id_categoria=1;
