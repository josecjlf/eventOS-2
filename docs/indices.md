# Índices do baseline

Os índices de integridade decorrem do [DDL](../sql/01_estrutura.sql).

| Origem | Colunas |
| --- | --- |
| `pk_evento` | `evento(id_evento)` |
| `pk_edicao` | `edicao(id_edicao)` |
| `pk_participante` | `participante(id_participante)` |
| `pk_categoria` | `categoria(id_categoria)` |
| `pk_inscricao` | `inscricao(id_inscricao)` |
| `uq_participante_cpf` | `participante(cpf)` |
| `uq_categoria_nome` | `categoria(nome)` |
| `uq_inscricao_participante_edicao` | `inscricao(id_participante,id_edicao)` |

O baseline **B0** mantém essas oito estruturas. Q05 e M05/M06 confirmam as constraints que as originam. Os três planos usam índices B-tree comuns (padrão do PostgreSQL) e são alternativos. Em cada execução, aplicam-se apenas os índices do cenário, com os mesmos dados, consultas e parâmetros de B0.

| Plano | Índice e tabela | Consultas com hipótese de benefício | Custo de manutenção previsto |
| --- | --- | --- | --- |
| I1 — referências | m2_i1_edicao_evento em edicao(id_evento) | I01 e A04 consultam um evento. A chave leva às suas 10 edições. | Uma estrutura para 5.000 edições. Inserções, exclusões e mudança de evento repercutem no índice. |
| I1 — referências | m2_i1_inscricao_edicao em inscricao(id_edicao) | I01, I04, I06, I16, I20, A01, A04 e A12 acessam inscrições de uma ou poucas edições. Permite comparar o custo do acesso indireto por evento. | Uma estrutura para 12.000 inscrições. Chave simples e menor largura. Mantida em inserções, exclusões e mudanças do vínculo. |
| I2 — período | m2_i2_inscricao_edicao_data em inscricao(id_edicao, data_inscricao) | I06 é o caso direto de igualdade por edição e intervalo por data. A01 pode aproveitar a ordem por data. A12 pode usar o prefixo de edição, com ordenação adicional por categoria conforme o plano. | Uma estrutura para 12.000 inscrições, com chave mais larga que a simples. Mantida em inserções, exclusões e alterações de edição/data. |
| I3 — situação | m2_i3_inscricao_edicao_situacao em inscricao(id_edicao, situacao) | I04 e I20 usam edição e situação simultaneamente. I16 pode aproveitar o prefixo de edição. A03 filtra apenas situação, então o benefício é menos provável. | Uma estrutura para 12.000 inscrições. Mudanças de situação, inclusive quitação e cancelamento, também exigem manutenção. |

Ao usar os compostos em I2 ou I3, o índice simples de Inscrição por edição fica fora do cenário. O UNIQUE(id_participante, id_edicao) já atende buscas por participante, como I12. Nenhum plano o duplica. I03, I09, I17, I26, A02, A06, A08, A13, A16 e A18 servem também como contrapontos de maior cobertura. Uma varredura pode ser mais barata, principalmente ao ler grande parte da carga. Os custos de manutenção são qualitativos. O estudo mede as consultas e não mede escrita ou espaço ocupado.

| Plano | Criar | Remover |
| --- | --- | --- |
| I1 | [i1_criar.sql](../sql/otimizacao/indices/i1_criar.sql) | [i1_remover.sql](../sql/otimizacao/indices/i1_remover.sql) |
| I2 | [i2_criar.sql](../sql/otimizacao/indices/i2_criar.sql) | [i2_remover.sql](../sql/otimizacao/indices/i2_remover.sql) |
| I3 | [i3_criar.sql](../sql/otimizacao/indices/i3_criar.sql) | [i3_remover.sql](../sql/otimizacao/indices/i3_remover.sql) |

O [protocolo de medição](protocolo_desempenho.md) aplica cada conjunto dentro da transação de teste e o remove por ROLLBACK ao término. Os scripts de remoção explícita também são usados pelo comparador de resultados, que roda os cenários em sequência dentro da mesma transação. Nenhum deles toca nos índices das chaves.
