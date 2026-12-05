-- I1: referências simples. Executar na base descartável, no cenário I1.
CREATE INDEX m2_i1_edicao_evento ON public.edicao (id_evento);
CREATE INDEX m2_i1_inscricao_edicao ON public.inscricao (id_edicao);
