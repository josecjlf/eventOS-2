# EventOS — Plano de readequação e normalização do Marco 2

**MATA60 · Entrega 2 (OCRA)**  
**Estado:** plano aprovado para implantação do banco revisado. A matriz abaixo registra o ponto de partida. Consulte [readequações](readequacoes.md) para a implementação e o alcance das evidências disponíveis.

## 1. Fontes e ponto de partida

| Fonte | Uso no Marco 2 |
| --- | --- |
| Entrega 1 efetivamente enviada | Base funcional. Diagnóstico ancorado no MER, modelo lógico, DDL, escopo e regras. |
| Barema atualizado, p. 1 | Fonte principal para pesos, níveis cumulativos, quantidades, cenários de indexação e métricas. |
| Caso EventOS, pp. 20–23 e 26–28 | Capítulo 3 para readequação e classificação das consultas. Seção 4.1 para regras gerais. Seção 4.4 para organização do relatório. Seção 4.5 para identificar divergências com o barema atualizado. Páginas na ordem física do PDF. |
| Restrições de SQL, especialmente pp. 3–6 | `CREATE`/`DROP INDEX` constam das exceções. Aplicar as restrições ao SQL entregue. Usar PostgreSQL e pgAdmin para reproduzir o banco e o estudo, sem conexão por linguagem externa. |
| Ficha de avaliação da Entrega 1 e decisões de modelagem da equipe | A ficha fundamenta os ajustes de documentação. A Entrega 1 fornece o esquema de referência, com Inscrição central e catálogo global. |

O diagnóstico partiu da versão entregue no Marco 1 (MIDB). A entrega conserva Evento, Edição, Participante, Categoria global e Inscrição. O recorte reúne RF1, RF3, RF5, RF6, RF9, RF13, RF26, RF27, RF28, RF30 e RE1. Preservar suas interpretações documentadas, inclusive MAD = DATA SUS, salvo mudança de domínio expressamente justificada e aprovada. O RF5 original prevê categorias por edição. Na versão entregue, ele foi refinado para catálogo global. Essa diferença de escopo deve permanecer visível no relatório.

**Contexto da readequação.** A simplificação da gestão e a centralização em Inscrição já integravam o escopo entregue no Marco 1. Essas escolhas reduzem caminhos redundantes e concentram o registro no estado atual da inscrição. A ficha de avaliação da Entrega 1, nas pp. 1–2, apontou falta de diagrama lógico e discussão superficial do minimundo. Na p. 3, a ficha validou a ausência de caminhos redundantes e a separação entre o preço vigente e o contratado. O Marco 2 inclui o [diagrama lógico](../modelos/modelo_logico.png) e aprofunda a justificativa do recorte no relatório, preservando a estrutura examinada. Os problemas de carga, cobertura e acesso descritos adiante são diagnóstico desta revisão.

## 2. Matriz do barema atualizado

Os pesos são por ponto de avaliação. Os níveis indicam condições cumulativas. A última coluna registra a comprovação disponível nesta entrega.

| Ponto | Peso | Nível e exigência | Artefato e comprovação previstos | Estado |
| --- | ---: | --- | --- | --- |
| P1 — Normalização | 3 | Q1. Plano fundamentado, associado sistematicamente aos requisitos. | Este plano, diagnóstico de chaves/DF e matriz de readequação da seção 5. | Plano concluído e mudanças associadas a RF/RN. |
| P1 | 3 | Q2. Seguir o plano e produzir novas modelagens conceitual e lógica. | MER em Peter Chen reaproveitado da Entrega 1, especificações revisadas, diagrama lógico, dicionário e análise de dependências funcionais. | Estrutura conceitual preservada. O enquadramento como nova modelagem depende da avaliação. |
| P1 | 3 | Q3. Produzir novo banco corrigido e populado conforme o plano. | DDL, carga determinística, correções e logs de execução na base populada. | Execução comprovada nos logs do estudo. O nível depende de Q2. Capturas específicas de implantação ausentes. |
| P2 — Consultas | 4 | Q1. Pelo menos 30 consultas intermediárias, vinculadas a requisito(s) com justificativa. | I01–I30 e [catálogo RF/RE](catalogo_consultas.md), com classificação fundamentada. | SQL e catálogo entregues. Validação em lotes conferida em tela no pgAdmin, sem exportação das grades. |
| P2 | 4 | Q2. Pelo menos 20 avançadas além das intermediárias, sob a mesma exigência de vínculo e justificativa. | A01–A20 e catálogo com o mesmo padrão. | SQL e catálogo entregues. Validação em lotes conferida em tela no pgAdmin, sem exportação das grades. |
| P3 — Otimização | 3 | Q1. Escolher 10 intermediárias e 10 avançadas, descrever sua complexidade e produzir três planos de indexação. | [Seleção](selecao_otimizacao.md) e [planos](indices.md), com análise por consulta, scripts e inventário. | Seleção justificada e três configurações aplicadas na coleta. |
| P3 | 3 | Q2. Medir cada consulta escolhida pelo menos 20 vezes por plano, com baseline sem a indexação experimental. | [Protocolo](protocolo_desempenho.md), piloto, comparadores e lotes identificados por consulta, cenário e repetição. | 1.600 tempos válidos nos quatro cenários. As 60 comparações entre cenários retornaram zero diferenças. As 20 comparações algébricas foram conferidas em tela, sem exportação da grade. |
| P3 | 3 | Q3. Comparar cada plano com o baseline usando speedup médio e desvio padrão. | [Análise de desempenho](resultados_desempenho.md), dados brutos e tabelas de comparação. | Métricas e análise consolidadas no [relatório OCRA](../relatorio/relatorio_ocra.pdf). |

## 3. Diagnóstico do esquema entregue

O DDL declara cinco tabelas e 28 colunas. As 33 restrições nomeadas são 5 PK, 3 UNIQUE, 4 FK simples e 21 CHECK. As capturas M01, M02, M06, M07 e M09 registram a estrutura da Entrega 1. Constituem referência histórica para a comparação com o Marco 2.

Inscrição aponta diretamente para Edição, Participante e Categoria. Edição aponta para Evento. Consultar inscrição e edição exige uma junção lógica. Incluir o nome do evento exige outras tabelas no caminho Inscrição → Edição → Evento, com duas junções no total. Uma consulta que combina as cinco entidades pode ter quatro junções. A quantidade de tabelas decorre dos dados solicitados e o custo depende do plano escolhido pelo SGBD. Manter o caminho pelo evento e evitar copiar `id_evento` para Inscrição atende RF1, RN01 e RN07 sem repetir uma informação que a edição já determina.

### 3.1 Chaves candidatas e dependências funcionais

As DFs abaixo decorrem das regras do recorte e do DDL. A análise usa a definição relacional de DF para atributos aplicáveis. O efeito de `NULL` nos campos opcionais é explicitado à parte. Uma coincidência na população sintética serve para investigar, mas não estabelece uma DF do domínio. A base documental é o inventário de DFs da Entrega 1, conferido contra `PRIMARY KEY`, `UNIQUE` e nulabilidade.

| Relação | Chaves candidatas totais | Base das DFs não triviais conhecidas | Limite semântico |
| --- | --- | --- | --- |
| `evento` | `id_evento` | `id_evento → nome, sigla` | Nome e sigla não têm unicidade declarada. |
| `edicao` | `id_edicao` | `id_edicao → id_evento, designacao, data_inicio, data_fim, modalidade, local_realizacao, abertura_inscricoes, fechamento_inscricoes` | O par evento/designação não é único no recorte. Modalidade determina a aplicabilidade do local, sem determinar seu valor em geral. |
| `participante` | `id_participante` | `id_participante → nome_completo, email, cpf` | CPF identifica um cadastro no subconjunto em que é informado. `UNIQUE(cpf)` admite vários ausentes. Nome e e-mail podem repetir. |
| `categoria` | `id_categoria`, `nome` | `id_categoria → nome, descricao, preco_vigente`; `nome → id_categoria` | O nome obrigatório é globalmente único. A segunda DF e a primeira implicam que o nome também determina descrição e preço vigente. |
| `inscricao` | `id_inscricao`, `(id_participante, id_edicao)` | `id_inscricao → id_participante, id_categoria, id_edicao, data_inscricao, situacao, valor_contratado, canal_divulgacao`; `(id_participante, id_edicao) → id_inscricao` | As duas colunas do par são obrigatórias. Nem participante isolado nem edição isolada determina uma inscrição. A categoria não determina a edição ou o valor contratado. |

Cada identificador de coluna única é mínimo. A chave composta de Inscrição é mínima porque um participante pode inscrever-se em mais de uma edição, e uma edição pode receber mais de um participante. Os dois determinantes completos das relações com chaves alternativas fecham sobre todos os respectivos atributos. Assim, as DFs documentadas têm determinantes que são superchaves.

| Forma | Resultado com as regras conhecidas |
| --- | --- |
| 1FN | Tipos escalares e valores únicos por atributo. O canal opcional armazena um único valor; não há listas ou grupos repetidos no recorte. |
| 2FN | Nenhum atributo não primo depende de parte da chave participante/edição. As demais chaves são unitárias. |
| 3FN | Não há dependência transitiva de atributo não primo por determinante que não seja superchave dentro de uma relação. Por exemplo, a descrição de Categoria está na própria Categoria, enquanto Inscrição armazena o vínculo. |
| FNBC | As cinco relações satisfazem FNBC para as DFs não triviais identificadas. O resultado é condicionado às regras atuais e à interpretação dos opcionais. A descoberta de nova regra válida exige reavaliar as chaves e respectivas relações. |

Não foi encontrada DF que justifique decompor uma das cinco relações. A nova modelagem deve explicitar as chaves alternativas, o significado temporal dos valores e o alcance das regras de integridade. Isso constitui uma revisão da modelagem. O atendimento de P1/Q2 depende dos modelos revisados efetivamente produzidos e, se for exigida uma transformação estrutural, do encaminhamento docente indicado na seção 7. Se uma nova DF justificar decomposição, demonstrar junção sem perda e preservação das dependências ou indicar o mecanismo que preservará a regra.

### 3.2 Anomalias e fatos que o esquema precisa distinguir

| Caso | Consequência | Tratamento |
| --- | --- | --- |
| Copiar `id_evento` ou o nome do evento para Inscrição. | A edição determina seu evento. Duas inscrições da mesma edição poderiam apontar para eventos diferentes ou exibir nomes divergentes do cadastro. | Preservar a referência à edição e consultar Evento pela edição. Expor uma consulta ou view quando a equipe precisar simplificar o acesso. |
| Copiar nome e preço vigente de Categoria em toda inscrição como valores sempre atuais. | Um reajuste ou renomeação exigiria atualizar várias linhas. Manter categoria sem inscrições ou retirar a última inscrição poderia criar anomalias de inserção ou exclusão caso o catálogo fosse incorporado à inscrição. | Manter o catálogo independente. Usar a FK para acessar seus dados atuais. |
| Calcular o valor de uma inscrição antiga novamente pelo preço de hoje. | Reajustar Estudante de R$ 100 para R$ 120 reescreveria o significado do contrato antigo. A própria V05 registra, na edição 1, cinco contratos de R$ 100 e um de R$ 120 com preço vigente R$ 120. | Usar `categoria.preco_vigente` como oferta e `inscricao.valor_contratado` como preço efetivamente contratado. Nem a categoria nem o par categoria/edição determina o valor histórico. A carga contém valores diferentes até com a mesma data de inscrição, logo a data sozinha também não permite inferir uma versão de preço. |
| Fundir cadastros com nome/e-mail parecidos. | Cadastros distintos com contato compartilhado seriam confundidos. CPF ausente impede deduplicação universal. | Preservar a PK, nome/e-mail repetíveis e CPF facultativo e único quando presente. |
| Criar índices para solucionar regra de transição ou calendário intertabela. | Índice comum melhora um possível caminho de acesso, mas a validação da regra continua dependendo do mecanismo de integridade adequado. | Testar integridade e desempenho separadamente. |

## 4. Lacunas técnicas verificadas

1. **Cobertura da população.** Pela fórmula do script de carga, as 12.000 inscrições previstas usam o dia de abertura das respectivas edições. A data é válida, mas a série temporal se reduz a um ponto por edição com inscrições. As expressões `MOD(n-1,2)` e `MOD(n-1,2500)` preservam a mesma paridade. A inscrição adicional 12.000 mantém a categoria Estudante na edição 1. Assim, todas as 2.500 edições populadas têm só uma categoria cada nessa carga, embora a regra aceite ambas. A situação usa módulo 3 e o canal módulo 6, produzindo associação artificial entre situação e canal. A inscrição adicional preserva essa associação ao combinar INDICACAO com PAGA. Essas correlações afetam os cenários de validação e a representatividade da medição. Não são DFs de negócio, violações de integridade ou defeitos de forma normal.
2. **Alcance da escrita operacional.** O script de acessos concede `UPDATE(situacao)` ao operador. Um comando que mude `PAGA` para `PENDENTE` continuaria usando valores válidos de domínio e poderia contornar os predicados de OC02/OC03. De forma parecida, um `INSERT` direto com as colunas autorizadas pode gravar data fora da janela ou valor inicial diferente do preço vigente, embora omita `situacao` e use o `DEFAULT`. Essa análise decorre do SQL e da matriz de mecanismos, sem ensaio no banco. `DG01` detecta a janela depois da escrita. Não há, sem versões de preço ou situação, diagnóstico geral capaz de reconstituir uma cópia incorreta ou uma transição passada.
3. **Desempenho não medido.** O inventário de índices prevê oito estruturas oriundas de PK/UNIQUE. O índice único em `(id_participante, id_edicao)` já atende a unicidade e consultas que começam por participante. A busca por edição isolada, a listagem de edições por evento e as consultas por edição/data serão candidatas a teste. Nas agregações que leem boa parte dos dados, uma varredura sequencial pode ser a melhor escolha. O número de junções não autoriza concluir que a entrega é lenta.
4. **Comprovação da carga.** Os valores 500 eventos, 5.000 edições, duas categorias, 6.000 participantes e 12.000 inscrições são expectativas do SQL entregue. O relatório de testes registra a confirmação do responsável e a ausência de capturas individuais das contagens. Para o Marco 2, exportar os totais na base nova e conservar o contexto. Os CSVs da Entrega 1 não se tornam evidência do Marco 2.

## 5. Plano de mudanças e evidências

| ID | Mudança proposta e fundamento | RF/RE → RN | Artefato futuro e evidência de aceitação |
| --- | --- | --- | --- |
| M2-01 | Revisar a especificação do MER e o lógico com as cinco entidades, os quatro relacionamentos, os opcionais e a independência do catálogo. Registrar chaves alternativas e a condição de CPF informado. Manter a estrutura compatível com as DFs demonstradas. | RF1/RF3/RF5/RF9/RF28 → RN01/RN02/RN03/RN07/RN18 | Figura Peter Chen produzida no BrModelo e reaproveitada da Entrega 1, especificação, lógico, dicionário e DFs. Conferir as quatro FKs e as chaves no DDL e em `INFORMATION_SCHEMA`. |
| M2-02 | Explicitar contrato como fato histórico local à inscrição. Preservar vínculo e valor, inclusive em canceladas. Revisar OC01 e OC04 para demonstrar cópia inicial e reajuste com novo contrato em outra edição. | RF5/RF6/RF13/RF27/RF28 → RN03/RN05/RN06/RN12/RN14 | Caso transacional válido com categoria compartilhada, valor anterior mantido e valor novo aplicado. Exportar resultados antes/depois e pós-reversão. |
| M2-03 | Ampliar a cobertura da carga determinística. Distribuir datas dentro das janelas e ambas as categorias em edições selecionadas. Distribuir canal e situação sem vínculo artificial determinado apenas pelo módulo, conservando casos raros e ausências. Manter volumes de pelo menos 5.000 nas três tabelas já grandes e reservar IDs para retestes. | RF1/RF3/RF5/RF6/RF9/RF26/RF27/RF28/RF30 e RE1 → RN01–RN07/RN09/RN12/RN14–RN18 | Carga e checks novos. Capturar `COUNT` por tabela, intervalo de datas por edição, cruzamentos edição/categoria e situação/canal, CPF facultativo, edições sem inscrições e amostra de contratos após reajuste. Manter valores previstos e observados separados. |
| M2-04 | Reduzir escrita direta de rotina. Propor retirar `INSERT` de Inscrição e `UPDATE(situacao)` da conta comum de operação, e destinar os atos a uma conta de escrita confiável e de privilégio mínimo, com OC01–OC05 como procedimento explícito e OC05 sob a autoridade definida. Validar a separação de papéis antes da adoção. Ela reduz quem pode contornar a rotina e mantém o limite para a conta de escrita. | RF6/RF9/RF13/RF27/RF28/RF30 → RN04–RN07/RN09/RN12/RN14/RN17/RN18 | Matriz de acessos, roteiro pgAdmin e scripts de privilégios. Testar negativa de escrita direta na conta comum, operações permitidas na conta autorizada, quitação/cancelamento condicionados e consulta sem dados pessoais. Caso a equipe precise manter a mesma conta de escrita para o operador, registrar a limitação do protocolo e retestar as recusas pelo procedimento. |
| M2-05 | Readequar as verificações ao banco revisado. Fazer a verificação de referências cobrir também Participante, além de Edição e Categoria. Conferir unicidade do par, janela e preços preservados. Manter casos de exceção executados isoladamente e revertidos. | RF1/RF3/RF5/RF6/RF9/RF27/RF28 → RN01/RN02/RN03/RN04/RN07/RN09/RN12/RN14/RN18 | SQL de verificações, casos válidos/inválidos e diagnóstico. Guardar grades, restrições/SQLSTATE dos erros e pós-condições. Documentar prevenção declarativa, recusa pelo protocolo e detecção. |
| M2-06 | Produzir 50 consultas de negócio com grafo mínimo necessário a cada pergunta. Priorizar indicadores de adesão, situação, valor contratado, janela e extensão. Usar consulta ou view para simplificar leituras frequentes, mantendo a normalização e os privilégios. | RF1/RF3/RF5/RF6/RF9/RF13/RF26/RF27/RF30 e RE1 → RN01–RN07/RN09/RN12/RN14–RN17, conforme a pergunta | Scripts I01–I30 e A01–A20 e catálogo com justificativa individual, tabelas, recursos, entradas e saídas. Comprovar equivalência das versões otimizadas e não expor CPF/e-mail nos resultados gerenciais. |
| M2-07 | Comparar três cenários de índices com o baseline e analisar reescritas por álgebra relacional separadamente. Selecionar consultas por relevância e diversidade de custo. | RF26/RF28 e RE1 → RN15/RN16/RN18 | Matriz de 20 consultas, scripts de cenários, arquivos do pgAdmin, dados de 20 repetições válidas por cenário e comparação no OCRA. |

M2-03, M2-04 e M2-05 corrigem problemas de cobertura da entrega e do mecanismo operacional sem exigir entidades novas. O modelo revisado deve manter o canal em Inscrição, o local condicionado à modalidade e as FKs independentes de Categoria e Edição. Uma eventual necessidade de preço próprio por edição altera RF5/RF6 e RN03 e requer confirmação de domínio. Essa hipótese poderia justificar uma relação de oferta com determinante `(edição, categoria)` para seu preço, mas é exterior ao plano atual.

## 6. Consultas e protocolo previsto para o estudo

### 6.1 Catálogo e seleção

- **Intermediárias:** pelo menos três tabelas base relevantes e dois recursos distintos entre JOIN, GROUP BY, funções de janela e COUNT. **Avançadas:** pelo menos três tabelas base e três entre subconsulta, JOIN, GROUP BY, funções de janela e COUNT (enunciado, pp. 21 e 23). Conferir os recursos efetivamente usados em cada consulta e explicar a contribuição de cada tabela. Diagnósticos, metadados e variantes que só trocam um parâmetro não devem preencher a quota.
- Vincular cada consulta a pelo menos um RF vigente, mencionando RE1 quando pertinente. Por exemplo, comparar adesão por canal e edição atende RF26/RE1. Comparar volume e bruto por categoria atende RF26/RF13. Por data, o valor temporal disponível é a criação da inscrição. O bruto atual soma contratos com situação PAGA, sem atribuir datas de quitação ou reconstruir fluxos passados.
- Escolher dez de cada categoria. Relacionar pergunta, RF/RN, tabelas e junções, filtros e seletividade esperada, agregações, ordenações, janelas, subconsultas e cardinalidade de entrada/saída. Especificar se o custo é hipótese ou observação. Incluir filtros seletivos e agregações abrangentes para avaliar onde um índice ajuda e onde pode ser dispensável.

### 6.2 Três cenários de indexação e álgebra relacional

As configurações executáveis estão em [índices](indices.md). A [trilha de álgebra relacional](algebra_relacional.md) contém as 20 reescritas e seus testes de equivalência. O quadro abaixo registra as hipóteses iniciais usadas no planejamento.

| Cenário | Hipótese inicial de desenho | Comparação futura |
| --- | --- | --- |
| B0 — baseline | Nenhum índice adicional de otimização. Permanecem os índices que sustentam PK e UNIQUE. | Mesmos dados, consultas e parâmetros de I1–I3. |
| I1 — referências | Índices simples nas referências usadas por buscas seletivas, como `edicao(id_evento)` e `inscricao(id_edicao)`. | Listagens por evento ou edição e junções filtradas. |
| I2 — período | Combinar edição e data em `inscricao(id_edicao, data_inscricao)`. Evitar manter junto o índice simples de edição sem justificativa. | Filtros por edição e intervalo e agregação diária. |
| I3 — filtro gerencial | Composto alinhado ao catálogo selecionado. Candidatos `inscricao(id_edicao, situacao)` ou `inscricao(id_edicao, id_categoria)`, conforme os filtros reais. | Comparar recortes por edição mais situação/categoria e medir também consultas que não se beneficiem. |

Esses exemplos são hipóteses para as configurações futuras, sem benefício presumido. Definir a composição exata após escolher as 20 consultas e justificar cada índice. Aplicar um conjunto de cada vez, removendo apenas os índices experimentais do cenário anterior. Registrar os índices efetivamente ativos e manter as tabelas, as estatísticas relevantes, os parâmetros e o SQL comparáveis. O uso de um índice é decisão do PostgreSQL.

**Álgebra relacional.** Atender à seção 3.1 (p. 21) e à estrutura da seção 4.4 (pp. 26–27) com uma análise das mesmas vinte consultas e reescritas pertinentes, usando pelo menos três técnicas distintas no conjunto. As técnicas candidatas são antecipar seleção/projeção, pré-agregar antes da junção preservando a granularidade, expressar testes de existência com semijunção e substituir subconsultas correlacionadas por agrupamento e junção equivalentes. Aplicar cada técnica onde preservar a semântica, considerando `NULL`, duplicidades, cardinalidade, `LEFT JOIN` e chaves. Para casos já simplificados, registrar o exame e a razão para manter a formulação. Verificar equivalência, inclusive ordenação quando relevante. Essa trilha é separada de I1–I3. Se forem medidos efeitos da reescrita, usar o mesmo conjunto de índices nos dois lados e apresentar os resultados em bloco separado.

### 6.3 Medição, evidência e análise

O [protocolo operacional](protocolo_desempenho.md) especifica os arquivos e o procedimento de coleta e recuperação em lotes.

1. Criar a base descartável do Marco 2 e validar estrutura, carga, operações e consultas antes do estudo. Se houver comparação funcional com a Entrega 1, reproduzir a base anterior em outro banco. B0 é o banco revisado, com a mesma população usada pelos três planos.
2. Preparar um piloto com uma intermediária e uma avançada no pgAdmin, usando o mecanismo de diagnóstico permitido. O enunciado cita `EXPLAIN ANALYZE` na p. 21 para avaliação de custo. Usá-lo apenas na coleta de execução das consultas de leitura, separado do SQL de implantação, e registrar a métrica efetivamente disponível. No piloto, verificar se a exportação preserva identificador da consulta, cenário, número da repetição e tempo de execução do servidor. Confirmar a viabilidade de execução em lotes antes de escalar. Sem scripts de conexão externos, funções internas ou resultados simulados.
3. Fixar parâmetros, versão, contexto do banco, volume, sequência dos lotes e procedimento de aquecimento. Excluir aquecimento da amostra. Registrar interferências observadas e erros. Executar **20 repetições válidas por consulta em cada um dos quatro cenários**, para um total mínimo de **1.600 medições de indexação**, separadas de piloto, aquecimento e eventual estudo algébrico adicional. Se um lote falhar, repetir apenas as combinações sem medição válida de acordo com a mesma configuração.
4. Guardar em `evidencias/`, sob nomes identificados por consulta e cenário, os resultados funcionais em CSV, planos e mensagens como arquivos de texto e registros de zero linhas em Markdown. Manter capturas brutas e tabela derivada separadas. Guardar um plano representativo por consulta/cenário e, quando o PostgreSQL mudar de estratégia, documentar a variação. O roteiro posterior vai indicar os caminhos exatos.
5. Comparar primeiro os resultados da consulta, que devem permanecer iguais nos quatro cenários. Calcular o tempo médio de execução e o desvio padrão amostral dos tempos por consulta/cenário. Para o barema, calcular também a média e o desvio padrão amostral dos speedups `tempo_B0 / tempo_plano`, pareando medições da mesma consulta pelo número da repetição de lotes comparáveis. Deixar explícitos o método de pareamento, `n` e a unidade em milissegundos. Não tratar tempo zero com resolução insuficiente como ganho infinito. Obter resolução adequada no piloto ou declarar a limitação. Interpretar regressões e ausência de ganho com os planos observados.

## 7. Divergências e pontos a confirmar

| Fonte | Diferença | Encaminhamento |
| --- | --- | --- |
| Barema atualizado, p. 1, versus enunciado, §§ 3.1 e 4.5, pp. 21 e 27–28 | A rubrica atual exige três planos de indexação. O enunciado anterior também descreve álgebra relacional e a comparação com consultas sem alteração. | Os três planos são de índices. Produzir material de álgebra separado para a seção 4.4. Confirmar com o docente se ele também exige uma bateria completa de 20 repetições para a trilha algébrica. Isso aumentaria o número de medições, sem bloquear as fases de readequação ou consultas. |
| Barema atualizado, p. 1, termo baseline sem indexação | Interpretar a expressão de modo compatível com as PK/UNIQUE da mesma implantação. | Retirar os índices experimentais e manter os de integridade em todos os cenários. Confirmar antes da coleta se houver orientação docente exigindo literalmente a ausência de todos os índices. Essa interpretação precisaria de outro protocolo, pois alterar as chaves também alteraria as garantias do banco. |
| Barema atualizado, p. 1, P1/Q2 | Pede novas modelagens. As DFs atuais sustentam FNBC no recorte e a orientação de centralizar Inscrição já foi aplicada antes da Entrega 1. | Adotar a revisão documentada com a mesma estrutura, reaproveitar a exportação do BrModelo e explicar as mudanças de implantação no relatório. A avaliação decide se isso satisfaz a exigência de novas modelagens. A equipe segue com as demais etapas. |
| Enunciado, § 4.4, p. 26 | O texto introdutório menciona Entrega 1 e Quadro 2, embora o título e o Quadro 3 identifiquem a Entrega 2. As duas linhas de otimização também repetem a numeração de plano. | Usar as seções do quadro da Entrega 2 para o OCRA. Aplicar o formato SBC conforme a regra geral da p. 22. Usar a numeração dos três planos conforme o barema atualizado. |

## 8. Ordem de implementação após aprovação

| Ordem | Trabalho | Condição para avançar |
| ---: | --- | --- |
| 1 | Revisar este plano. Incorporar feedback adicional, se disponível, identificando fonte e impacto. | Escopo e decisões de readequação aprovados. |
| 2 | Revisar a especificação do MER, lógico, dicionário, DFs e matriz RF/RN. Reaproveitar a figura do BrModelo correspondente à estrutura preservada. | Figura, especificação, lógico e regras descrevem os mesmos fatos e restrições. |
| 3 | Preparar DDL, carga, papéis e verificações do Marco 2. Reproduzir a base descartável em PostgreSQL/pgAdmin. | Contagens e metadados exportados. Retestes das alterações executados e identificados. |
| 4 | Construir e verificar as 50 consultas. Selecionar e justificar as 20 do estudo. | Consultas classificadas, executáveis e com resultados funcionais conferidos. |
| 5 | Preparar três conjuntos de índices, reescritas por álgebra e roteiro de execução isolada por cenário. Rodar o piloto e ajustar exportação e parâmetros. | Cenários reproduzíveis, equivalência validada e captura de tempos viável. |
| 6 | Medir B0 e I1–I3, registrar valores brutos e produzir a análise. | Número de repetições suficiente, comparações válidas e divergências explicadas. |
| 7 | Montar relatório OCRA e anexos conforme § 4.4. | Relatório inclui melhorias/normalização, novo banco, consultas, álgebra relacional, três planos de indexação, análise de desempenho e tutorial de reprodução. Verificar figuras legíveis, fontes e acesso aos anexos. |

A sequência de implantação e conferência está em [ordem_execucao.md](ordem_execucao.md). O [protocolo de desempenho](protocolo_desempenho.md) reproduz os quatro cenários com a mesma carga do Marco 2.
