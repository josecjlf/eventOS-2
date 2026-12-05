-- Abrir uma conexão real com cada login indicado no roteiro.
-- Salvar a grade dos blocos positivos. Após cada erro, guardar Messages e executar ROLLBACK separado.

-- PA01: eventos_m2_consulta. Uma linha com conta, base e total 12000.
SELECT CURRENT_USER AS usuario, CURRENT_CATALOG AS base, SUM(inscricoes) AS inscricoes
FROM vw_resumo_edicao;

-- PA02: eventos_m2_consulta. Esperado 42501 ao ler CPF.
START TRANSACTION;
SELECT cpf FROM participante WHERE id_participante=1;

-- PA03: eventos_m2_operacao. Uma linha de leitura, inscricao 2 PENDENTE.
SELECT CURRENT_USER AS usuario, CURRENT_CATALOG AS base, id_inscricao,situacao
FROM inscricao WHERE id_inscricao=2;

-- PA04: eventos_m2_operacao. Esperado 42501 ao inserir.
START TRANSACTION;
INSERT INTO inscricao (id_inscricao,id_participante,id_categoria,id_edicao,data_inscricao,valor_contratado)
VALUES (20003,6000,1,2,DATE '2022-01-05',120.00);

-- PA05: eventos_m2_operacao. Esperado 42501 ao reabrir inscrição paga.
START TRANSACTION;
UPDATE inscricao SET situacao='PENDENTE' WHERE id_inscricao=1;

-- PA06: eventos_m2_escrita. Esperado 42501 ao alterar diretamente o valor contratado.
START TRANSACTION;
UPDATE inscricao SET valor_contratado=999.00 WHERE id_inscricao=1;
