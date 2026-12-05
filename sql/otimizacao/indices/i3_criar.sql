-- I3: seleção de uma situação dentro de uma edição.
CREATE INDEX m2_i3_inscricao_edicao_situacao ON public.inscricao (id_edicao, situacao);
