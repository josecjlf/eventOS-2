-- I2: intervalo de datas dentro de uma edição.
CREATE INDEX m2_i2_inscricao_edicao_data ON public.inscricao (id_edicao, data_inscricao);
