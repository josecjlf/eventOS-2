-- Como proprietário, executar um bloco por vez. Guardar a mensagem real e rodar ROLLBACK separado.

-- TI01: 23503, fk_inscricao_participante.
START TRANSACTION;
INSERT INTO inscricao (id_inscricao,id_participante,id_categoria,id_edicao,data_inscricao,valor_contratado)
VALUES (20003,90000,1,2,DATE '2022-01-05',120.00);

-- TI02: 23505, uq_inscricao_participante_edicao. A inscrição 3 já está CANCELADA.
START TRANSACTION;
INSERT INTO inscricao (id_inscricao,id_participante,id_categoria,id_edicao,data_inscricao,valor_contratado)
VALUES (20003,3,2,3,DATE '2022-01-05',150.00);

-- TI03: 23514, ck_inscricao_valor. A dupla pessoa/edição está livre.
START TRANSACTION;
INSERT INTO inscricao (id_inscricao,id_participante,id_categoria,id_edicao,data_inscricao,valor_contratado)
VALUES (20003,6000,1,2,DATE '2022-01-05',-1.00);
