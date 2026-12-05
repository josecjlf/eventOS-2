# Dependências funcionais e formas normais — Marco 2

Análise do [esquema revisado](../modelos/modelo_logico.md) sob as regras do recorte. As dependências de negócio são verificadas contra as restrições do [DDL](../sql/01_estrutura.sql). Coincidências da carga sintética não fundamentam novas dependências.

## evento

`id_evento → nome, sigla`.

## edicao

`id_edicao → id_evento, designacao, data_inicio, data_fim, modalidade, local_realizacao, abertura_inscricoes, fechamento_inscricoes`.

## participante

`id_participante → nome_completo, email, cpf`.

## categoria

`id_categoria → nome, descricao, preco_vigente`.

`nome → id_categoria, descricao, preco_vigente`, pela unicidade global do nome obrigatório.

## inscricao

`id_inscricao → id_participante, id_categoria, id_edicao, data_inscricao, situacao, valor_contratado, canal_divulgacao`.

`(id_participante,id_edicao) → id_inscricao, id_categoria, data_inscricao, situacao, valor_contratado, canal_divulgacao`.

## Chaves alternativas e limites

- Categoria: nome é chave alternativa global, com UNIQUE(nome). Não existe coluna id_edicao nessa relação nem superchave de contexto.
- Participante: CPF **quando não nulo** determina o cadastro. Não é chave candidata total porque é opcional. Nome/e-mail não determinam pessoa.
- Inscrição: as referências a edição e categoria são independentes. A dependência `id_categoria → id_edicao` é **falsa** no modelo vigente: a mesma categoria pode aparecer em inscrições de várias edições.
- id_edicao em Inscrição representa sua relação conceitual com Edição e sustenta a unicidade pessoa/edição.
- `id_categoria → valor_contratado` é **falsa**: a mesma categoria tem contratos anteriores e posteriores ao reajuste, em uma ou várias edições. Preço vigente e valor contratado não representam o mesmo fato.
- Datas/local são dependentes da edição atual, sem versões; não permitem reconstituir configurações ou situações passadas.
- Sem CPF informado, duplicação real permanece possível. Não há regra `nome → participante` nem `email → participante`.

## Fechamentos e conclusão

| Relação | Determinantes mínimos que fecham sobre toda a relação | Verificação |
| --- | --- | --- |
| Evento | `id_evento` | Identifica a linha por PK. |
| Edição | `id_edicao` | Identifica a linha por PK. O evento pode ter diversas edições. |
| Participante | `id_participante` | Identifica a linha por PK. CPF facultativo é uma identificação condicional. |
| Categoria | `id_categoria`, `nome` | PK e UNIQUE em coluna obrigatória. Cada chave determina a outra e os demais atributos. |
| Inscrição | `id_inscricao`, `(id_participante,id_edicao)` | PK ou UNIQUE sobre duas colunas obrigatórias. Cada componente da dupla é repetível. |

A classificação cobre 1FN, 2FN, 3FN e FNBC (Forma Normal de Boyce-Codd), considerando as dependências declaradas pelas regras do minimundo.

| Relação | 1FN | 2FN | 3FN | FNBC |
| --- | --- | --- | --- | --- |
| Evento | Atributos escalares; sigla opcional. | Chave candidata simples. | Nome e sigla dependem do identificador, sem dependência transitiva conhecida. | O identificador é superchave para as DFs identificadas. |
| Edição | Datas e demais atributos são escalares. | Chave candidata simples. | Nome e sigla do evento ficam em Evento. A FK identifica o evento, mas não determina os atributos de uma edição. | O identificador da edição determina sua linha. Não há outro determinante não trivial conhecido que não seja superchave. |
| Participante | Cada linha tem um nome, um e-mail e no máximo um CPF. | Chave candidata total simples. | Nome e e-mail podem se repetir. CPF informado identifica a linha, e CPF ausente representa informação desconhecida. | A PK é superchave. A unicidade de CPF é condicional aos valores informados. |
| Categoria | Atributos e preço são escalares. | As duas chaves candidatas são simples. | Nome e ID são chaves. Descrição e preço dependem de cada chave. | Os determinantes mínimos identificados, ID e nome obrigatório, são superchaves. |
| Inscrição | Um participante, uma edição, uma categoria, um contrato e um canal opcional por linha. | Atributos não-chave dependem da dupla participante/edição inteira ou do ID. | Oferta vigente e dados descritivos dos cadastros ficam nas suas relações de origem. | ID e dupla participante/edição são superchaves. Categoria e edição não determinam o valor contratado. |

Com as DFs identificadas, as cinco relações atendem às quatro formas analisadas. A revisão preservou a decomposição já existente.

Copiar `id_evento` para Inscrição acrescentaria a dependência `id_edicao → id_evento` ali. Copiar o preço **vigente** para várias inscrições como informação sempre atual exigiria reescrevê-las quando a categoria fosse reajustada. O contrato é deliberadamente diferente: em V05 há inscrições da mesma categoria e edição com valores contratados de 100 e 120. Por isso, categoria e edição não determinam o contrato. Consulte [plano de readequação](plano_readequacao.md) para as anomalias e as fontes.

O esquema contém oito estruturas únicas decorrentes de 5 PK e 3 UNIQUE. O [inventário do baseline](indices.md) documenta sua finalidade.
