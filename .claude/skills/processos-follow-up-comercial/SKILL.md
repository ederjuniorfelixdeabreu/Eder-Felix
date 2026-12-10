---
name: processos-follow-up-comercial
description: "Acompanha as tarefas comerciais (ligadas a oportunidades, como apresentação de proposta, retorno ao cliente e envio de orçamento) no AltoQi Visus Processos (Workflow) pelo MCP: abertas, vencidas, paradas no mesmo estágio, sem responsável e por responsável, mais a quantidade de oportunidades por cliente. Só leitura. Use quando o usuário pedir \"follow-ups comerciais\", \"tarefas das oportunidades\", \"propostas pendentes de retorno\", \"o que está atrasado no comercial?\", \"quais clientes têm mais oportunidades?\", \"cobrança do time comercial\" ou variações. As skills de atraso e to-do cobrem as tarefas de empreendimentos; esta cobre as de oportunidades."
---

# Follow-up comercial (Processos)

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


## Limite dos dados (diga ao usuário)

O MCP enxerga as **tarefas** ligadas a oportunidades e a **contagem de oportunidades por cliente**. Não traz valor da oportunidade, etapa do funil nem probabilidade: esta skill não substitui um relatório de funil de vendas.

## Etapa 1 — Coletar

1. `workflow_tasks_search` com `entity_type="oportunidade"`, paginando. Filtros do usuário (responsável, período de prazo) entram aqui.
2. `workflow_clients_search` paginando → clientes e quantidade de oportunidades.

## Etapa 2 — Classificar as tarefas

- **Vencidas:** prazo antes de hoje e estágio não final.
- **Vencem em 7 dias.**
- **Paradas:** muitos dias no mesmo estágio; se a busca não trouxer os dias no estágio, use `workflow_get_task` nas abertas (avise o volume).
- **Sem responsável.**

## Etapa 3 — Entregar

1. Contagem por classificação e por responsável.
2. Lista de vencidas e das que vencem em 7 dias: tarefa, responsável, prazo, link.
3. Ranking de clientes por número de oportunidades.

Se o usuário quiser, uma mensagem de cobrança por responsável, pronta para copiar.
