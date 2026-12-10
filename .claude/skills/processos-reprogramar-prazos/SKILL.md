---
name: processos-reprogramar-prazos
description: "Reprograma em lote as datas das tarefas de uma entrega, fase ou empreendimento no AltoQi Visus Processos (Workflow) pelo MCP quando um marco atrasa ou antecipa: desloca início e prazo em N dias (corridos ou úteis) ou para uma nova data, mostra o antes e o depois e grava só após aprovação. GRAVA. Use quando o usuário pedir \"empurra os prazos em 10 dias\", \"o cliente atrasou, reprograma a fase\", \"desloca as tarefas do projeto executivo\", \"ajusta as datas depois do atraso\", \"antecipa as entregas\", \"replaneja o planejador\" ou variações. Para PREVER atraso use processos-tendencia-de-atraso; para cronograma de obra no orçamento use orcamento-replanejamento."
---

# Reprogramar prazos (Processos)

Grava.

## Como o MCP do Visus Processos (Workflow) se comporta (release 2026-11)

- **Nada é inferido.** IDs vêm sempre de uma busca (`workflow_buildings_search`, `workflow_deliveries_search`, `workflow_users_search`, `workflow_tasks_search`). Nomes, datas e valores que vão ser gravados precisam ter sido ditos pelo usuário ou aprovados por ele na pré-visualização.
- **A busca de tarefas mostra poucos campos.** `workflow_tasks_search` costuma devolver só id, nome, estágio, prazo, responsáveis, empreendimento e entrega, mesmo pedindo outros campos em `fields`. Estimativa, fase, pontos e quantidade de apontamentos vêm em `workflow_get_task`, uma chamada por tarefa: avise o volume antes de abrir dezenas de tarefas.
- **Horas trabalhadas** vêm de `workflow_get_time_entries`, que exige período (`filters.date`). Pergunte o período; nunca assuma um.
- **`workflow_update_task` substitui listas.** `assignee_ids` e `tags` trocam a lista inteira: leia a tarefa antes com `workflow_get_task` e envie a lista completa, com o que deve ficar. A fase não muda por essa ferramenta.
- **Não há exclusão** de tarefa, entrega ou empreendimento pelo MCP.
- **Horas e cronômetros** sempre ficam no nome do usuário autenticado no conector.
- **Criações por template são assíncronas** e voltam com status `creating`. Confira depois com a busca correspondente.
- **Toda gravação** passa por uma tabela de pré-visualização e um "sim" explícito do usuário.


## Etapa 1 — Recorte e regra

1. Empreendimento e entrega (buscas). Fase, se for o caso.
2. Regra do deslocamento: N dias corridos, N dias úteis (segunda a sexta; pergunte se há feriados a pular) ou nova data para a primeira tarefa, mantendo os intervalos entre as demais.
3. Quais tarefas entram: só as não concluídas (padrão), só as que começam depois de uma data, ou todas.

## Etapa 2 — Levantar

`workflow_tasks_search` com `delivery_id` (e `phase`, se houver), paginando. Para as tarefas do recorte, a data de início pode não vir na busca: `workflow_get_task` quando precisar.

## Etapa 3 — Pré-visualizar

Tabela: tarefa, responsável, início atual → novo, prazo atual → novo. Destaque as que passam a terminar depois do fim do empreendimento ou caem em fim de semana. Peça um "sim" explícito.

## Etapa 4 — Gravar

`workflow_update_task` com `date_start` e `date_end` (só esses campos). No fim: atualizadas, falhas e o novo prazo final da entrega.
