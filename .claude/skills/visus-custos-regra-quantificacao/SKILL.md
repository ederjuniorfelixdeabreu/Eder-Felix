---
name: visus-custos-regra-quantificacao
description: Cria e edita regras de quantificação do modelo BIM/IFC no AltoQi Visus (janela Regras do modelo) pelas tools rules-* do MCP — identifica a entidade IFC e suas propriedades, verifica o que já é quantificado por regra ou por Pset, propõe descrição, linhas de medição, filtros e marcadores, grava após aprovação, confere a prévia e ajusta até os quantitativos ficarem corretos. Use quando o usuário pedir "cria uma regra de quantificação para paredes", "gera o quantitativo de portas de madeira", "quantifica as lajes por volume", "troca o método de medição da alvenaria", "separa as portas de correr das de abrir", "exclui o drywall da alvenaria", "usa o Type como descrição", "configura marcadores" ou qualquer variação de configurar ou alterar como o Visus mede o modelo. Para auditar a cobertura das regras use visus-custos-revisar-regras.
---

# Regras de quantificação no Visus

Configura **como** o Visus mede o modelo. Lê à vontade; grava só depois da aprovação do usuário.


## Como o MCP do Visus se comporta (release 2026-11)

- **Sessão primeiro:** `projects-list_sessions` → `sessionId`. Mais de uma sessão → pergunte qual projeto.
- **A prévia devolve um item por elemento (e por camada de material), não agregado.** Paredes quantificadas por camada geram vários itens por elemento — dezenas de paredes viram centenas de itens. Agrupe por descrição + unidade e some as quantidades antes de mostrar; nunca despeje a lista bruta. Para entidades grandes, avise o volume antes de pedir a prévia.
- **Use `detail="summary"` em `rules-get_filter_rule`** para entidades com muitos elementos. O modo completo lista todos os filtros e pesa muito.
- **Ter regra não significa quantificar.** É comum todas as entidades aparecerem com `hasFilterRule=true`, inclusive as auxiliares (IfcProject, IfcSite, IfcBuilding, IfcBuildingStorey, IfcSpace). O que importa é o campo `quantify` da regra e se a prévia gera itens.
- **Campo de descrição com propriedade inexistente sai vazio, sem aviso.** Confira cada `propertyId` das descrições contra `rules-get_properties` da entidade.
- **Prefixo e sufixo vazios colam os textos.** Descrições montadas com vários campos sem separador saem como "TipoMaterialH=1,05".
- **Itens associados entram na prévia.** Grupos de propriedades de itens associados (Builder, Eberick) geram itens próprios — por exemplo, disjuntores e tomadas dentro de uma entidade genérica.

## Regras que valem sempre

1. **Sempre começar por `rules-get_entities`.** É obrigatório antes de qualquer operação com regras e diz quais entidades existem, quantos elementos têm e quais já têm regra.
2. **Editar não é recriar.** Para mudar algo numa regra que existe, use as tools granulares (`rules-update_measurement`, `rules-add_measurement_line`, `rules-update_measurement_filter`, `rules-*_description`, `rules-*_marker`, `rules-*_property_group`). `rules-set_rule` substitui a regra inteira — só para regra nova ou quando o usuário pedir para refazer.
3. **Prévia antes de dar por pronto.** Toda alteração termina com `rules-get_preview`. Se a maioria dos itens vier zerada, o método ou a propriedade está errado: corrija antes de seguir.
4. **Não duplicar Pset.** Confira `rules-get_property_groups`: se um Pset já quantifica aquilo, uma regra manual igual conta em dobro.
5. Ao final, `project-save` só se o usuário pedir.

## Etapa 1 — Entender o modelo

1. `projects-list_sessions` para confirmar o projeto aberto.
2. `rules-get_entities` → localize a entidade (ex.: `IFCWALLSTANDARDCASE`, `IFCDOOR`, `IFCSLAB`). Se o usuário falou "paredes", pode haver mais de uma entidade de parede: mostre e pergunte.
3. `rules-get_properties(entidade)` → grupos, propriedades, unidades, valores existentes (Types, materiais) e contagem.
4. `rules-get_rules` → regras existentes e métodos de medição disponíveis para a entidade, com unidade sugerida.
5. `rules-get_property_groups` → o que já é contado automaticamente.
6. Se já existir regra: `rules-get_filter_rule` (use o modo resumido em entidades grandes) e `rules-get_markers`.

## Etapa 2 — Propor

Apresente a proposta em uma tabela simples antes de gravar:

- **Descrição**: qual propriedade vira descrição (geralmente o Type), com prefixo/sufixo.
- **Linhas de medição**: nome, método principal (e alternativos), unidade, multiplicador, categoria de EAP, filtros (layer, type, disciplina, pavimento).
- **Marcadores** (se pedidos): critério de cada um e a quais quantitativos se aplicam.
- **Camadas de material**: se faz sentido quantificar por camada (ex.: revestimento de parede).

Prefira métodos geométricos calculados pelo Visus quando a propriedade do Pset estiver vazia ou inconsistente; prefira o Pset quando ele vier preenchido pelo projetista (ex.: `NetSideArea`). Diga qual foi a escolha e por quê.

## Etapa 3 — Gravar (após "sim")

Antes da primeira alteração, **anote os valores originais** de cada campo que vai mudar (prefixo, sufixo, propriedade, método, filtros). As ferramentas de gravação só respondem "atualizado, use rules-get_filter_rule para conferir", sem mostrar o antes; com os originais anotados, dá para desfazer com segurança se o usuário não gostar do resultado. As alterações valem para a sessão aberta e só ficam permanentes com `project-save`.

Para corrigir descrições coladas, use `rules-update_description` só no prefixo ou sufixo (ex.: " - " antes do material, " - H=" antes da altura), sem apagar e recriar linhas. Um campo que aponta para propriedade inexistente pode ficar onde está — ele sai vazio —, mas diga isso ao usuário e ofereça trocar a propriedade.

- Regra nova: `rules-set_rule`.
- Opções gerais (quantificar, usar Pset, camadas): `rules-update_filter_rule`.
- Ajustes pontuais: as tools granulares da regra 2.
- Marcadores: `rules-set_markers` para criar todos, ou `rules-add_marker`/`rules-update_marker`/`rules-delete_marker` para mexer em um sem perder os outros.

Comandos demorados são acompanhados pelo próprio MCP (`mcp-get_command_status`); aguarde a conclusão antes de pedir a prévia.

## Etapa 4 — Conferir

`rules-get_preview` e apresente: descrição, unidade, quantidade. Compare com uma ordem de grandeza esperada se o usuário der uma (ex.: "deve dar uns 1.200 m² de alvenaria"). Ajuste e repita até ele aprovar. Se pedir para ver no modelo, `bim3d-locate_objects` nos elementos quantificados.

## Fechamento

Liste o que mudou (regra criada, linhas alteradas, marcadores) e o quantitativo final. Ofereça em uma linha a revisão geral das regras com `visus-custos-revisar-regras`.
