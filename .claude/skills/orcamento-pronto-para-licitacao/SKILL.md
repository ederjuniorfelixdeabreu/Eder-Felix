---
name: orcamento-pronto-para-licitacao
description: "Checklist do orçamento da obra aberta no AltoQi Visus (Orçamento) antes de ir para licitação ou para o cliente público: itens sem quantidade ou sem preço, itens sem origem no modelo BIM, entidades do modelo sem regra de quantificação, tabela de referência e data-base, BDI e seus componentes, estrutura da EAP e cronograma vinculado. Só leitura. Use quando o usuário pedir \"o orçamento está pronto para licitar?\", \"checklist antes da licitação\", \"orçamento para obra pública\", \"o orçamento atende ao BIM obrigatório?\", \"rastreabilidade do orçamento com o modelo\", \"revisão final do orçamento para o edital\" ou variações. Para o padrão interno do escritório use orcamento-auditoria-padrao."
---

# Orçamento pronto para licitação (Orçamento)

Só leitura.

## Como o MCP do Visus (Orçamento) se comporta (release 2026-11)

- **Sessão primeiro:** `projects-list_sessions` → `sessionId`. Mais de uma sessão → pergunte qual obra.
- **`bdi` vem como texto no formato brasileiro** (ex.: "27,87"): troque a vírgula por ponto antes de calcular.
- **`wbsFilter` diferencia acentos:** prefira termos curtos ou sem acento e confira o resultado.
- **Colunas do orçamento:** confira as disponíveis com `visus-get_columns` antes de pedir colunas em `visus-get_cost`.
- **Ter regra não significa quantificar:** o que importa é o campo `quantify` da regra e se a prévia (`rules-get_preview`) gera itens.


## Etapa 1 — Contexto

`project-get_data` e `project-get_models`. Pergunte a tabela de referência e a data-base exigidas pelo contratante (ex.: SINAPI de um mês e estado específicos) e se o edital exige BDI com componentes detalhados.

## Etapa 2 — Coletar

1. `visus-get_columns` → colunas disponíveis.
2. `visus-get_cost(analit=false)` com as colunas de índice, descrição, unidade, quantidade, valor unitário, total, tabela, código e EAP.
3. `visus-get_bdi_report`.
4. `visus-get_wbs`.
5. `visus-get_planning` → existe cronograma vinculado?
6. `rules-get_entities` → entidades do modelo e quais têm regra.
7. `visus-get_quantitative` → itens com origem no modelo.

## Etapa 3 — Verificar

| Item | Regra |
|---|---|
| Itens com quantidade zero ou sem preço | qualquer um é pendência |
| Tabela e código de referência | todo item com tabela e código; tabela e data-base iguais às exigidas |
| Itens sem origem no modelo | liste; verba e itens manuais precisam de justificativa |
| Entidades do modelo sem regra ou que não quantificam | liste as relevantes (paredes, lajes, pisos, esquadrias, instalações) |
| BDI | presente, com componentes, e o mesmo aplicado nos itens |
| EAP | sem itens soltos fora da hierarquia, sem níveis vazios |
| Cronograma | vinculado e coerente com o prazo do edital, se informado |

Rastreabilidade com o modelo é o ponto que diferencia o orçamento BIM: mostre o percentual do valor total que vem de quantitativo do modelo.

## Etapa 4 — Entregar

Placar (pronto, pronto com ressalvas, não pronto), tabela de pendências por gravidade e a lista dos maiores itens sem origem no modelo. Se houver entidades sem regra, sugira orcamento-regra-quantificacao.
