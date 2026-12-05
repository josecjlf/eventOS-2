# Perfis e operações do Marco 2

Crie os três Login/Group Roles pelo pgAdmin, com login habilitado, senhas locais e sem filiação a papéis privilegiados. Use nomes exclusivos deste Marco e conecte cada conta à base `eventos_marco2_teste`. O proprietário da base aplica [sql/acessos.sql](../sql/acessos.sql) uma vez após criar os papéis, como descrito na [ordem de execução](ordem_execucao.md).

| Perfil | Acesso |
| --- | --- |
| `eventos_m2_consulta` | `SELECT` nas quatro views agregadas. Sem acesso às tabelas de base. |
| `eventos_m2_operacao` | Leitura de Evento, Edição, Categoria e Inscrição. Em Participante, leitura de ID, nome e e-mail de contato. Sem escrita. |
| `eventos_m2_escrita` | Leitura de Edição, Categoria, Inscrição e apenas ID de Participante. `INSERT` nas colunas necessárias de Inscrição, com ID explícito e `DEFAULT` para situação. `UPDATE(situacao)` em Inscrição e `UPDATE(preco_vigente)` em Categoria. Executa OC01–OC04. |
| Proprietário | Implanta, carrega dados, administra cadastros e executa OC05 para mudanças de janela. |

Nenhum dos três papéis do projeto recebe `DELETE`, alteração de vínculos ou alteração de valor contratado. Use contas sem privilégios herdados para reproduzir os testes. A conta de escrita deve ser atribuída ao responsável por seguir [as operações controladas](../sql/operacoes_controladas.sql). O acesso por coluna restringe quem pode escrever. Dentro da conta de escrita, janela, preço inicial e transições continuam dependendo do roteiro. `DEFAULT` fornece o estado inicial quando ele é omitido. `CHECK` valida valores na linha. O proprietário mantém os poderes administrativos da base.

O arquivo de operações é um conjunto de roteiros independentes. Em operação real, confira a linha afetada antes de confirmar. Nos testes, use `testes/casos_validos.sql`, que inclui reversão. Após erro, execute `ROLLBACK`. Para SQLSTATE 40001, desfaça e repita o ato inteiro.
