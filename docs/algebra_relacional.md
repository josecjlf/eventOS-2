# Reescritas por álgebra relacional

A [versão reescrita das 20 consultas](../sql/otimizacao/consultas_algebra.sql) responde às mesmas perguntas, com as mesmas colunas, parâmetros e critérios de ordenação do [catálogo](catalogo_consultas.md). As letras abaixo identificam técnicas aplicadas às consultas. A complexidade final depende do plano do PostgreSQL, que pode transformar versões diferentes de SQL no mesmo plano.

- **Seleção e projeção antecipadas:** restringir a entrada e levar apenas as colunas necessárias às agregações e janelas. Aplicadas, por exemplo, em I04, I06, I20 e A12.
- **Agregação antecipada:** reduzir o número de linhas antes de buscar rótulos e demais atributos nas tabelas de cadastro. Aplicada em I03, I09, I12, A02, A08, A13 e A18, entre outras.
- **Semijunção e antijunção:** usar existência ou ausência quando interessa apenas saber se há uma correspondência. Aplicadas em A06 e I17.
- **Eliminação de subconsulta redundante:** usar um agregado do mesmo grupo para responder à condição de existência, como em A16. Em A18, obter a referência global por janela sobre os subtotais já calculados.

| ID | Transformação | Condição de equivalência |
| --- | --- | --- |
| I01 | Substituir a junção externa seguida de `COUNT` por contagem correlacionada por edição. | Ao contar somente as inscrições da edição, `COUNT(*)` na subconsulta também devolve zero quando não há filhos. Mede outra formulação, com possível custo por busca repetida. |
| I03 | Somar valores PAGA por edição antes de buscar Evento. | Soma dos subtotais preserva o bruto, pois cada edição pertence a um evento. |
| I04 | Filtrar pendentes da edição e agrupar por categoria antes de juntar os cadastros. | O nome de categoria é único e as FKs garantem um cadastro por vínculo. |
| I06 | Filtrar o intervalo e agrupar por edição/dia antes dos rótulos. | Mesmo conjunto de datas e mesma janela inclusiva. |
| I09 | Agrupar os contratos que estão abaixo da oferta atual antes de juntar Edição. | Mantém categoria, valor contratado e diferença como na consulta original. |
| I12 | Contar por participante/evento e juntar o nome do evento depois. | A FK da edição determina o evento, cujo ID determina o nome. |
| I16 | Agregar edição/categoria/situação sobre Inscrição antes dos rótulos. | Grupo por categoria equivale ao grupo pelo nome único. |
| I17 | Usar `NOT EXISTS` no lugar de `LEFT JOIN` e `HAVING COUNT(...)=0`. | A PK de Inscrição é obrigatória. Contagem zero equivale a não haver filho. |
| I20 | Filtrar edição/situação e calcular a fila antes das junções. | FKs asseguram uma correspondência em cada cadastro. Mesmo desempate por ID. |
| I26 | Deduplicar pares edição/categoria antes das junções e usar `COUNT(*)`. | A deduplicação preserva uma linha por edição/categoria. Cada edição determina um evento. |
| A01 | Agrupar por dia e calcular acumulado antes das junções descritivas. | A janela continua somando um total por dia, com a mesma ordem e quadro. |
| A02 | Pré-contar inscrições por edição, preencher zeros e só então aplicar `LAG`. | Edições vazias permanecem na sequência. O primeiro `LAG` de cada evento continua NULL. |
| A03 | Pré-agregar pendências e ranquear antes de trazer nome de categoria. | O ranking mantém o mesmo grupo, soma, partição e política de empate. |
| A04 | Agrupar canais e calcular o denominador antes de juntar Evento. | O grupo de canal NULL permanece, e entra no mesmo total do evento. |
| A06 | Restringir edições por ano, usar semijunção para contar inscrições e recolocar as edições vazias antes da média. | A população que define a média inclui todas as edições do ano, também as vazias. |
| A08 | Somar bruto por edição/evento e calcular o ranking antes de buscar o nome. | O total global antecede o corte de dez posições, e o desempate por ID permanece. |
| A12 | Encontrar por janela a primeira inscrição de cada categoria, antes das junções. | Mantém a ordenação por data e ID, e busca o mesmo preço atual no cadastro. |
| A13 | Somar contagens por edição/categoria antes de classificar por evento. | A taxa usa os totais somados, preservando denominadores e empates. |
| A16 | Usar a contagem condicional já calculada no grupo em lugar do `EXISTS` correlacionado. | O grupo inclui todas as inscrições do mesmo participante/evento. Pendência positiva equivale à existência. |
| A18 | Calcular referência global somando os subtotais por edição, na mesma passagem que calcula as taxas. | Mantém o numerador e o denominador globais. A referência pondera todas as inscrições, inclusive as não pagas no denominador. |

## Como conferir

Na Query Tool do pgAdmin, execute inteiro [equivalencia_algebra.sql](../testes/otimizacao/equivalencia_algebra.sql) após DDL e carga, como proprietário. Esperado: **20 linhas `IGUAL` e todas as diferenças em zero**. O script compara todas as colunas com `EXCEPT ALL` nos dois sentidos, incluindo multiplicidade e NULL. A comparação também inclui a posição segundo a chave determinística de ordenação declarada para cada saída. São as mesmas chaves dos dois `ORDER BY` correspondentes; em A04, a ordenação crescente inclui NULL por último.

Em [conferir_cenarios.psql](../testes/otimizacao/conferir_cenarios.psql), o mesmo procedimento compara os resultados das 20 consultas originais em B0 com I1, I2 e I3, na mesma transação e com a mesma população. O procedimento captura a referência em tabelas temporárias e reverte ao fim. Veja o [protocolo](protocolo_desempenho.md) para rodar e guardar a grade.

As reescritas ficam fora dos lotes de indexação. Caso haja medição algébrica, compare original e reescrita no mesmo ambiente e com a mesma configuração de índices, em série de coleta própria. As 20 comparações entre as consultas originais e as reescritas apresentaram IGUAL na grade do pgAdmin, conferida em tela. Essa grade não foi exportada. O [registro das evidências](../evidencias/desempenho/README.md) também indica o log das 60 comparações entre cenários de indexação.
