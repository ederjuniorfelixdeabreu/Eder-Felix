---
name: processos-acuracia-de-estimativa
description: "Compara horas estimadas e horas realizadas das tarefas no AltoQi Visus Processos (Workflow) pelo MCP, por tipo de tarefa, fase, entrega e pessoa, e mostra onde o time mais erra ao estimar e em que direção, para calibrar orçamentos de horas de próximos projetos. Só leitura. Use quando o usuário pedir \"estimado versus realizado\", \"acurácia das estimativas\", \"quanto erramos nas horas\", \"as tarefas estouram a estimativa?\", \"calibra a estimativa de horas\", \"quanto realmente leva uma tarefa de modelagem\" ou variações. Para horas por pessoa use processos-horas-por-colaborador; para rentabilidade por cliente use processos-horas-por-cliente."
---

# Acurácia de estimativa (Processos)

Só leitura.

## Como o MCP do Visus Processos (Workflow) se comporta (release 2026-11)

- **Nada é inferido.** IDs vêm sempre de uma busca (`workflow_buildings_search`, `workflow_deliveries_search`, `workflow_users_search`, `workflow_tasks_search`). Nomes, datas e valores que vão ser gravados precisam ter sido ditos pelo usuário ou aprovados por ele na pré-visualização.
- **A busca de tarefas mostra poucos campos.** `workflow_tasks_search` costuma devolver só id, nome, estágio, prazo, responsáveis, empreendimento e entrega, mesmo pedindo outros campos em `fields`. Estimativa, fase, pontos e quantidade de apontamentos vêm em `workflow_get_task`, uma chamada por tarefa: avise o volume antes de abrir dezenas de tarefas.
- **Horas trabalhadas** vêm de `workflow_get_time_entries`, que exige período (`filters.date`). Pergunte o período; nunca assuma um.
- **`workflow_update_task` substitui listas.** `assignee_ids` e `tags` trocam a lista inteira: leia a tarefa antes com `workflow_get_task` e envie a lista completa, com o que deve ficar. A fase não muda por essa ferramenta.
- **Não há exclusão** de tarefa, entrega ou empreendimento pelo MCP.
- **Horas e cronômetros** sempre ficam no nome do usuário autenticado no conector.
- **Criações por template são assíncronas** e voltam com status `creating`. Confira depois com a busca correspondente.
- **Toda gravação** passa por uma tabela de pré-visualização e um "sim" explícito do usuário.


## Etapa 1 — Recorte

Período dos apontamentos (obrigatório; pergunte), e opcionalmente empreendimento, entrega ou pessoa.

## Etapa 2 — Coletar

1. `workflow_get_time_entries` com o período e os filtros, paginando → some as horas por `task_id`.
2. Para cada tarefa com horas, `workflow_get_task` → estimativa, fase, entrega, responsáveis e estágio. Avise o volume se passar de 60 tarefas e proponha reduzir o recorte.
3. Tarefas sem estimativa (0 ou vazia) saem do cálculo e são contadas à parte.

Atenção: as horas são as apontadas dentro do período. Para tarefas que começaram antes, o realizado fica parcial; prefira tarefas concluídas, e diga quantas estavam em andamento.

## Etapa 3 — Calcular

Por tarefa: desvio = (realizado − estimado) ÷ estimado. Agregue por tipo de tarefa (agrupe nomes parecidos, como "Modelagem de arquitetura" de vários projetos), fase, entrega e pessoa: mediana do desvio, quantas estouraram mais de 20% e quantas ficaram abaixo de 50% do estimado.

## Etapa 4 — Entregar

1. Visão geral: mediana do desvio e % de tarefas dentro de ±20%.
2. Tipos de tarefa que mais estouram e que mais sobram.
3. Sugestão de fator de correção por tipo de tarefa (mediana do realizado ÷ estimado), deixando claro que é base histórica e não meta.
