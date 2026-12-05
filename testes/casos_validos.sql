-- TV01: executar as três partes na mesma aba, conforme docs/ordem_execucao.md.
-- TV02-TV04: executar até o SELECT, exportar, depois executar o ROLLBACK isolado na mesma aba.

-- TV01 (escrita): foto do preço antes/depois do reajuste global; nova contratação em outra edição.
-- TV01A: iniciar, consultar e exportar a grade antes do reajuste.
START TRANSACTION;
SET TRANSACTION ISOLATION LEVEL SERIALIZABLE;
SELECT 'ANTES' AS etapa, i.id_inscricao, i.id_edicao, i.valor_contratado, c.preco_vigente, i.situacao
FROM inscricao i JOIN categoria c ON c.id_categoria=i.id_categoria
WHERE i.id_inscricao IN (1,12000) ORDER BY i.id_inscricao;

-- TV01B: reajustar, contratar pelo novo preço e exportar a grade na mesma aba.
UPDATE categoria SET preco_vigente=130.00 WHERE id_categoria=1;
INSERT INTO inscricao (id_inscricao,id_participante,id_categoria,id_edicao,data_inscricao,valor_contratado,canal_divulgacao)
SELECT 20001,p.id_participante,c.id_categoria,e.id_edicao,DATE '2022-01-05',c.preco_vigente,'OUTRO'
FROM participante p CROSS JOIN categoria c CROSS JOIN edicao e
WHERE p.id_participante=6000 AND e.id_edicao=2 AND c.id_categoria=1
  AND DATE '2022-01-05' BETWEEN e.abertura_inscricoes AND e.fechamento_inscricoes
  AND NOT EXISTS (SELECT 1 FROM inscricao i WHERE i.id_participante=p.id_participante AND i.id_edicao=e.id_edicao);

SELECT 'DEPOIS' AS etapa, i.id_inscricao, i.id_edicao, i.valor_contratado, c.preco_vigente, i.situacao
FROM inscricao i JOIN categoria c ON c.id_categoria=i.id_categoria
WHERE i.id_inscricao IN (1,12000,20001) ORDER BY i.id_inscricao;
-- TV01C: reverter depois de guardar TV01B.
ROLLBACK;

-- TV02 (escrita): tentativa fora da janela de uma edição sem inscrições. Zero inserções.
START TRANSACTION;
SET TRANSACTION ISOLATION LEVEL SERIALIZABLE;
INSERT INTO inscricao (id_inscricao,id_participante,id_categoria,id_edicao,data_inscricao,valor_contratado)
SELECT 20002,p.id_participante,c.id_categoria,e.id_edicao,DATE '2027-01-04',c.preco_vigente
FROM participante p CROSS JOIN categoria c CROSS JOIN edicao e
WHERE p.id_participante=6000 AND e.id_edicao=2501 AND c.id_categoria=1
  AND DATE '2027-01-04' BETWEEN e.abertura_inscricoes AND e.fechamento_inscricoes
  AND NOT EXISTS (SELECT 1 FROM inscricao i WHERE i.id_participante=p.id_participante AND i.id_edicao=e.id_edicao);
SELECT COUNT(*) AS inseridas FROM inscricao WHERE id_inscricao=20002;
ROLLBACK;

-- TV03 (escrita): quitação/cancelamento válidos, depois tentativas sobre estados finais.
START TRANSACTION;
SET TRANSACTION ISOLATION LEVEL SERIALIZABLE;
UPDATE inscricao SET situacao='PAGA' WHERE id_inscricao=2 AND situacao='PENDENTE';
UPDATE inscricao SET situacao='CANCELADA' WHERE id_inscricao=5 AND situacao='PENDENTE';
UPDATE inscricao SET situacao='CANCELADA' WHERE id_inscricao=2 AND situacao='PENDENTE';
UPDATE inscricao SET situacao='PAGA' WHERE id_inscricao=5 AND situacao='PENDENTE';
SELECT id_inscricao,situacao,valor_contratado FROM inscricao WHERE id_inscricao IN (2,5) ORDER BY id_inscricao;
ROLLBACK;

-- TV04 (proprietário): janela usada permanece; edição sem inscrições pode ser configurada.
START TRANSACTION;
SET TRANSACTION ISOLATION LEVEL SERIALIZABLE;
UPDATE edicao SET abertura_inscricoes=DATE '2022-01-06'
WHERE id_edicao=1 AND NOT EXISTS (SELECT 1 FROM inscricao i WHERE i.id_edicao=edicao.id_edicao);
UPDATE edicao SET abertura_inscricoes=DATE '2027-01-06'
WHERE id_edicao=2501 AND NOT EXISTS (SELECT 1 FROM inscricao i WHERE i.id_edicao=edicao.id_edicao);
SELECT id_edicao,abertura_inscricoes FROM edicao WHERE id_edicao IN (1,2501) ORDER BY id_edicao;
ROLLBACK;
