---
name: processos-redistribuir-tarefas
description: "Repassa em lote as tarefas de uma pessoa (férias, licença, desligamento, sobrecarga) para outros membros da equipe no AltoQi Visus Processos (Workflow) pelo MCP, sugerindo o destino pela carga atual de cada um, preservando os demais responsáveis de cada tarefa e gravando só após aprovação. GRAVA. Use quando o usuário pedir \"fulano vai sair de férias, redistribui as tarefas\", \"passa as tarefas da Maria para o João\", \"tira as tarefas de quem saiu do time\", \"alivia a carga do projetista X\", \"reatribui as pendências de\" ou variações. Para só VISUALIZAR a carga use processos-alocacao-de-recursos."
---

# Redistribuir tarefas (Processos)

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


## Etapa 1 — Quem sai, por quanto tempo, para quem

1. Pessoa de origem (`workflow_users_search`).
2. Período: só tarefas com prazo dentro de uma janela (férias) ou todas as não concluídas (desligamento).
3. Destino: pessoas indicadas pelo usuário, ou "sugira". Para sugerir, peça o grupo de candidatos (time, disciplina).

## Etapa 2 — Levantar

`workflow_tasks_search` com `assignee_ids=[origem]` e o filtro de prazo, paginando. Ignore tarefas concluídas. Para cada tarefa, `workflow_get_task` → lista completa de responsáveis (necessária para não apagar ninguém na gravação).

## Etapa 3 — Sugerir destino (se pedido)

Para cada candidato, `workflow_tasks_search` com o mesmo período → quantidade de tarefas abertas e com prazo no período. Sugira o candidato com menor carga que já atue na mesma entrega ou empreendimento; se nenhum atuar, o de menor carga geral. A sugestão é ponto de partida: o usuário decide.

## Etapa 4 — Pré-visualizar

Tabela: tarefa, entrega, prazo, responsáveis atuais, responsáveis depois (origem removida, destino incluído, demais mantidos). Mostre a carga de cada destino antes e depois. Peça um "sim" explícito.

## Etapa 5 — Gravar

`workflow_update_task` com `assignee_ids` contendo a lista completa nova. No fim: repassadas, falhas e a carga final por pessoa.
