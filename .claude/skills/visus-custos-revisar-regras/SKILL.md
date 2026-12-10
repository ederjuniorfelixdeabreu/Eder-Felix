---
name: visus-custos-revisar-regras
description: Audita as regras de quantificação do projeto aberto no AltoQi Visus pelo MCP, sem alterar nada — entidades IFC sem regra, regras que geram quantidade zero, duplicidade entre regra manual e Pset, unidades incoerentes, marcadores e filtros suspeitos — e entrega uma lista priorizada de correções. Use quando o usuário pedir "quais entidades ainda não têm regra", "revisa as regras do modelo", "o que está sendo contado em dobro", "por que o quantitativo veio zerado", "checagem da quantificação antes do orçamento", "o modelo está pronto para orçar?" ou variações de verificar a configuração de quantificação. Para criar ou corrigir uma regra use visus-custos-regra-quantificacao.
---

# Revisão das regras de quantificação (Visus)

Fotografia da configuração de quantificação. **Só leitura** — usa apenas as 7 tools de consulta de regras.


## Como o MCP do Visus se comporta (release 2026-11)

- **Sessão primeiro:** `projects-list_sessions` → `sessionId`. Mais de uma sessão → pergunte qual projeto.
- **A prévia devolve um item por elemento (e por camada de material), não agregado.** Paredes quantificadas por camada geram vários itens por elemento — dezenas de paredes viram centenas de itens. Agrupe por descrição + unidade e some as quantidades antes de mostrar; nunca despeje a lista bruta. Para entidades grandes, avise o volume antes de pedir a prévia.
- **Use `detail="summary"` em `rules-get_filter_rule`** para entidades com muitos elementos. O modo completo lista todos os filtros e pesa muito.
- **Ter regra não significa quantificar.** É comum todas as entidades aparecerem com `hasFilterRule=true`, inclusive as auxiliares (IfcProject, IfcSite, IfcBuilding, IfcBuildingStorey, IfcSpace). O que importa é o campo `quantify` da regra e se a prévia gera itens.
- **Campo de descrição com propriedade inexistente sai vazio, sem aviso.** Confira cada `propertyId` das descrições contra `rules-get_properties` da entidade.
- **Prefixo e sufixo vazios colam os textos.** Descrições montadas com vários campos sem separador saem como "TipoMaterialH=1,05".
- **Itens associados entram na prévia.** Grupos de propriedades de itens associados (Builder, Eberick) geram itens próprios — por exemplo, disjuntores e tomadas dentro de uma entidade genérica.

## Etapa 1 — Inventário

1. `projects-list_sessions` e `project-get_models` para confirmar projeto e modelos IFC vinculados.
2. `rules-get_entities` → todas as entidades, contagem de elementos e se têm regra. Como quase sempre todas têm regra, a cobertura real se mede pelo `quantify` de cada uma e pela prévia.
3. `rules-get_rules` → regras existentes e métodos disponíveis.
4. Para cada entidade com regra: `rules-get_filter_rule` (modo resumido em entidades grandes), `rules-get_property_groups` e `rules-get_markers`.

Mais de 40 entidades com regra → avise e proponha começar pelas de maior contagem de elementos.

## Etapa 2 — Verificações

| Verificação | Como detectar | Gravidade |
|---|---|---|
| Entidade relevante sem regra | `rules-get_entities` sem regra e sem Pset quantificando; ignore entidades auxiliares (IfcSpace, IfcOpeningElement, anotações) salvo pedido | Alta se for elemento construtivo |
| Quantidade zerada | `rules-get_preview` com maioria dos itens em zero | Alta |
| Contagem em dobro | Mesma grandeza medida por regra manual e por grupo de Pset ativo | Alta |
| Unidade incoerente | Ex.: pilar em m², laje em m sem justificativa | Média |
| Descrição genérica | Descrição sem Type/material, gerando um único item para tipos diferentes | Média |
| Filtro que exclui demais | Linha de medição com filtro que deixa poucos elementos frente ao total | Média |
| Marcador sem uso | Marcador cujo critério não casa com nenhum elemento na prévia | Baixa |
| Descrição vazia | Itens da prévia com `description` vazio — vão para o orçamento sem nome | Alta |
| Campo de descrição inexistente | `propertyId` da descrição que não aparece em `rules-get_properties` | Média |
| Descrição colada | Vários campos de descrição sem prefixo/sufixo separador | Baixa |
| Risco de duplicidade entre entidades | Itens de uma entidade genérica (ex.: IfcBuildingElementProxy com itens associados) do mesmo tipo de uma entidade própria (luminárias, quadros, dispositivos de proteção) | Alta — apontar como risco a conferir, não como duplicidade confirmada |
| Regra ativa em entidade auxiliar | `quantify=true` em IfcProject, IfcSite, IfcBuilding, IfcBuildingStorey ou IfcSpace | Média |

Use `rules-get_preview` apenas nas regras suspeitas e nas entidades pequenas e médias; nas grandes, use a prévia por amostragem só se houver suspeita, e sempre agregue por descrição antes de analisar.

## Etapa 3 — Entregar

1. Uma frase de conclusão ("o modelo está / não está pronto para orçar, por causa de X").
2. Tabela priorizada: entidade | problema | evidência | correção sugerida.
3. Cobertura: % das entidades construtivas com regra e % de elementos cobertos.

Relatório visual → aplique boas práticas de visualização — título que já diz a conclusão, um destaque por gráfico, sem elementos decorativos — e use a identidade visual do escritório do usuário, se ele tiver uma. Pedido rápido → resposta curta no chat.

Termine oferecendo em uma linha corrigir os itens com `visus-custos-regra-quantificacao`. Esta skill não grava nada.
