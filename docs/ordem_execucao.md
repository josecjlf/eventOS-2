# Como implantar e testar o Marco 2 no pgAdmin

Os valores a seguir são referências para reprodução. As exportações dos checks de implantação e dos retestes de integridade ainda não integram as evidências da Entrega 2. Todos os caminhos são relativos à raiz `eventOS-2/`.

## 1. Criar a base e aplicar os scripts

1. No pgAdmin 4, em uma instância PostgreSQL 17, clique com o botão direito em **Databases → Create → Database**. Crie `eventos_marco2_teste` com codificação UTF-8 e um proprietário que possa criar tabelas e views. Abra a **Query Tool** dessa base como proprietário, com Auto-commit habilitado. Use o botão de abrir arquivo para carregar os scripts.
2. Abra `sql/01_estrutura.sql` e execute **o arquivo inteiro**, uma vez. Confira a mensagem de `COMMIT` sem erros. Esperado: cinco tabelas e seus índices de PK/UNIQUE.
3. Abra `sql/verificacoes_estrutura.sql`. Selecione e execute Q00/Q01/Q02/Q03/Q04/Q05/Q06/Q09 **um por vez** e salve conforme a tabela da seção 2. Q00 deve mostrar `eventos_marco2_teste` e `public`. Q01/Q02/Q04 devem retornar zero linhas. Se houver divergência, interrompa antes da carga e guarde a saída.
4. Abra `sql/02_carga.sql` e execute **o arquivo inteiro**, uma vez. Confira `COMMIT`. O script insere cadastros, inscrições e o caso de reajuste, e ajusta o próximo valor de cada identidade. Em caso de falha, guarde o erro e execute `ROLLBACK` antes de investigar. Evite reaplicar DDL ou carga sobre dados existentes.
5. Execute os checks de população e as verificações da seção 2. Para uma inspeção complementar, `sql/05_metadados.sql` está disponível. M10 é posterior à criação das views. Os blocos Q e M têm sobreposição, por isso a coleta mínima usa os blocos Q listados.
6. No servidor do pgAdmin, em **Login/Group Roles → Create → Login/Group Role**, crie os três papéis novos de [docs/acessos.md](acessos.md). Em **Definition**, escolha senhas locais. Em **Privileges**, habilite apenas **Can login**. Mantenha **Membership** sem filiações privilegiadas. Garanta que consigam conectar à base e usar `public` se esses privilégios padrão tiverem sido restringidos no servidor, sem conceder `CREATE` em `public` aos três. Use nomes novos e contas sem privilégios prévios. Os papéis da Entrega 1 continuam separados.
7. Como proprietário, execute `sql/acessos.sql` **inteiro**. Esperado: `COMMIT` e quatro views. Para testar os papéis, registre uma conexão no pgAdmin para cada login, usando o mesmo host/porta do seu servidor e `eventos_marco2_teste` como base. Confira a base e o login em cada Query Tool. Dar outro nome à aba não altera quem está conectado.

## 2. Conferir estrutura, carga e consultas de referência

Exporte por **Data Output → Save results to file**. Para zero linhas, `checks_sem_linhas.md` deve conter `script`, `bloco`, `resultado esperado` e o `resultado observado` após rodar. Se houver linhas inesperadas, guarde o CSV e registre a divergência. As pastas e nomes abaixo são para novas evidências.

| Arquivo a abrir | Bloco | O que deve aparecer | Onde salvar |
| --- | --- | --- | --- |
| `sql/verificacoes_estrutura.sql` | Q00 | Uma linha para a base nova e `public`. | `evidencias/implantacao/q00.csv` |
| `sql/verificacoes_estrutura.sql` | Q01, Q02, Q04 | Zero linhas em cada bloco. Conferem cinco tabelas, 28 colunas e 33 constraints nomeadas previstas. | `evidencias/implantacao/checks_sem_linhas.md` |
| `sql/verificacoes_estrutura.sql` | Q03, Q05, Q06, Q09 | Q03 mostra os dois monetários com precisão 12 e escala 2. Q05 tem 13 componentes. Q06 mostra Edição → Evento e Inscrição → Participante/Categoria/Edição. Q09 tem cinco identidades BY DEFAULT e o DEFAULT de situação. | `evidencias/implantacao/q03.csv`, `q05.csv`, `q06.csv` e `q09.csv` na mesma pasta. |
| `sql/verificacoes_populacao.sql` | P00 | `evento` 500, `edicao` 5000, `categoria` 2, `participante` 6000, `inscricao` 12000. Total previsto 23502. | `evidencias/implantacao/p00.csv` |
| `sql/verificacoes_populacao.sql` | P05, P06, P07 | P05 mostra Estudante a 100 em 6.000 contratos e a 120 em um, Geral a 150 em 5.999. P06 indica 2.500 edições com inscrições, todas com duas categorias e várias datas, e 2.500 edições vazias. P07 traz 18 combinações de situação e canal, incluindo ausentes. | `evidencias/implantacao/p05.csv`, `p06.csv` e `p07.csv` na mesma pasta. |
| `sql/04_verificacoes.sql` | V01, V06 | V01 sem linhas. V06 registra 4.001 PAGA, 4.000 PENDENTE e 3.999 CANCELADA. A soma dos contratos PAGA é 500170.00. | Anote V01 em `evidencias/implantacao/checks_sem_linhas.md` e exporte `evidencias/implantacao/v06.csv`. |

Para investigação, P01 confere discrepâncias de volume, P02/P03 mostram distribuições simples, P04A/B conferem CPF opcional e homônimos, V05 amostra contratos e Q07/Q08 exibem CHECKs e colunas opcionais. `sql/relatorios_nucleo.sql` contém os relatórios de referência trazidos da Entrega 1, executáveis após as views.

Para as 50 consultas do Marco 2, use a [validação em cinco lotes](validacao_consultas.md) como proprietário, após DDL e carga, com os testes que alteram dados revertidos. Os lotes usam as tabelas de base e independem da preparação dos perfis e das views.

## 3. Executar os casos mínimos

Todos os caminhos de saída desta seção começam em `evidencias/testes/`. Em casos que esperam erro **selecione apenas aquele bloco**, rode `START TRANSACTION` com a instrução do teste e guarde a mensagem real do painel **Messages** como `.log`. Em seguida, execute `ROLLBACK;` sozinho, na mesma aba. Se a instrução for aceita inesperadamente, reverta mesmo assim e anote o que ocorreu. Nos casos TV02–TV04, execute até o SELECT, exporte a grade e só então execute o ROLLBACK do bloco.

| Arquivo e bloco | Login e seleção | Esperado | Nome da evidência |
| --- | --- | --- | --- |
| `testes/casos_validos.sql` TV01A/B/C | `eventos_m2_escrita`. Na mesma aba, rode A, exporte A, rode B, exporte B e rode C para reverter. | A: IDs 1 e 12000, contratos 100 e 120 com vigente 120. B: os dois preservam os contratos, ambos mostram vigente 130 e o ID 20001, edição 2, nasce PENDENTE pelo valor 130. | `tv01_antes.csv`, `tv01_depois.csv`. |
| `testes/casos_validos.sql` TV02 | Escrita. Exporte a grade antes do ROLLBACK. | Data anterior à janela da edição 2501 e `inseridas = 0`. | `tv02.csv`. |
| `testes/casos_validos.sql` TV03 | Escrita. Na mesma aba, execute a abertura da transação e depois os quatro UPDATEs individualmente. Rode o SELECT, exporte e reverta. | Nos quatro comandos, `UPDATE 1`, `UPDATE 1`, `UPDATE 0`, `UPDATE 0`. A grade mostra 2 PAGA e 5 CANCELADA durante o teste. | `tv03.csv` e `tv03.log` com as mensagens dos UPDATEs. |
| `testes/casos_validos.sql` TV04 | Proprietário. Exporte a grade antes do ROLLBACK. | Janela da edição 1 permanece em 2022-01-05 e a 2501 passa temporariamente para 2027-01-06. | `tv04.csv`. |
| `testes/casos_invalidos.sql` TI01/TI02/TI03 | Proprietário. Isolar cada erro e reverter. | Respectivamente `23503` FK de Participante, `23505` UNIQUE participante/edição já cancelada e `23514` CHECK de valor positivo. | `ti01.log`, `ti02.log`, `ti03.log`. |
| `testes/acessos.sql` PA01/PA02 | `eventos_m2_consulta`. PA01 simples, PA02 com erro esperado e reversão. | PA01 mostra o login correto e 12000 inscrições agregadas. PA02 recebe `42501` ao ler CPF. | `pa01.csv`, `pa02.log`. |
| `testes/acessos.sql` PA03/PA04/PA05 | `eventos_m2_operacao`. PA03 simples, PA04 e PA05 isolados com reversão. | PA03 mostra inscrição 2 PENDENTE e confirma o login. PA04 e PA05 recebem `42501` por tentativa de inserção e atualização. | `pa03.csv`, `pa04.log`, `pa05.log`. |
| `testes/acessos.sql` PA06 | `eventos_m2_escrita`. Bloco isolado com reversão. | `42501` ao alterar o valor contratado. TV01–TV03 demonstram os atos permitidos nesse perfil. | `pa06.log`. |
| `testes/pos_condicoes.sql` PC01 | Proprietário. Execute depois de reverter todos os casos. | Preço Estudante 120, 12000 inscrições e zero fixtures. IDs 1/2/5 em PAGA/PENDENTE/PENDENTE, contrato 1 em 100, abertura da edição 2501 em 2027-01-05. | `pc01.csv`. |

Após os casos, registre revisão dos scripts, versões do PostgreSQL/pgAdmin, data, base, logins e ocorrências em `evidencias/README.md`. Os resultados antigos estão na Entrega 1. Na base descartável do benchmark, faça a manutenção das estatísticas pelo pgAdmin após a carga, uma vez antes do piloto e dos quatro cenários. A coleta de desempenho está documentada no [protocolo](protocolo_desempenho.md) e nos [resultados](resultados_desempenho.md).
