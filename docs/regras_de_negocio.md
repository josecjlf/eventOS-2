# Regras de negócio do Marco 2

Os 14 identificadores e as regras de domínio do [escopo](escopo_requisitos.md) são mantidos. As revisões concentram-se no acesso de RN17 e na demonstração dos mecanismos. As regras de domínio valem independentemente da distribuição sintética usada nos testes.

| RN | Regra vigente | Mecanismo e limite |
| --- | --- | --- |
| RN01 | Edição pertence a um evento. Inscrição liga um participante, uma edição e uma categoria existentes. Cadastros podem existir sem filhos. | PK, FKs simples e NOT NULL. |
| RN02 | Cada participante tem código próprio e CPF opcional, único e com onze dígitos quando informado. Homônimos e e-mails em comum são permitidos. | PK, UNIQUE e CHECK de formato. Sem verificação de autenticidade. |
| RN03 | O catálogo de categorias é global e nome de categoria é único. Edição e Categoria são escolhas independentes da inscrição. | UNIQUE e FKs simples. |
| RN04 | Datas da edição coerentes, local conforme modalidade e criação dentro da janela inclusiva. | CHECK de linha para a edição. OC01 para a janela intertabela. V01 detecta desvios. |
| RN05 | A inscrição nasce PENDENTE e recebe o preço vigente naquele ato. | OC01 copia o preço e omite situação, preenchida pelo DEFAULT. |
| RN06 | Preço e contrato positivos em BRL. PAGA representa quitação administrativa integral. | CHECK e NOT NULL para valores. OC02 reconhece a quitação. |
| RN07 | A dupla participante/edição é única inclusive quando CANCELADA. | UNIQUE e NOT NULL. |
| RN09 | PENDENTE pode ir a PAGA ou CANCELADA. Estados finais não reabrem. Fechamento impede criação posterior, mas não quitação. | CHECK para domínio. OC02/OC03 para transições. |
| RN12 | Cancelar apenas pendentes, preservando registro e unicidade. | OC03, UNIQUE e ausência de DELETE nos papéis do projeto. |
| RN14 | Data, vínculos e valor contratado permanecem. Reajuste de preço vigente só afeta novas inscrições. Janela usada permanece. | Privilégios, OC04, OC05, FKs e diagnósticos parciais. |
| RN15 | Indicadores atuais por situação e recorte gerencial. Bruto atual soma contratos PAGA. Evolução diária conta criações. | Consultas e views em SQL. |
| RN16 | Canal opcional único, conforme domínio do RE1. | CHECK e coluna anulável. |
| RN17 | Dados fictícios, consulta agregada e separação de acesso para leitura operacional e escrita. | GRANT/REVOKE por objeto ou coluna. OC01–OC04 para conta confiável. |
| RN18 | Evidenciar o alcance de cada mecanismo, sem inferir prevenção por um diagnóstico vazio. | Restrições, testes, operações SERIALIZABLE e consultas de conferência. |

Ver [matriz de mecanismos](matriz_regra_mecanismo.md) e [acessos](acessos.md). Data de pagamento, históricos de situação e processamento financeiro permanecem fora do recorte.
