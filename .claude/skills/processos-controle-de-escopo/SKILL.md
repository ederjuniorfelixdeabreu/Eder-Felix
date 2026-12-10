---
name: processos-controle-de-escopo
description: "Controla o trabalho fora do escopo contratado no AltoQi Visus Processos (Workflow) pelo MCP: identifica as tarefas marcadas como fora de escopo ou aditivo (por etiqueta), soma as horas apontadas nelas por empreendimento e período e monta o resumo para pedir aditivo ao cliente; também marca tarefas novas como fora de escopo, com aprovação. Lê e GRAVA etiquetas. Use quando o usuário pedir \"quanto trabalhamos fora do escopo?\", \"horas de aditivo\", \"o cliente pediu coisa fora do contrato\", \"monta o pedido de aditivo\", \"marca essa tarefa como fora de escopo\", \"escopo cresceu no projeto X\" ou variações. Para rentabilidade geral por cliente use processos-horas-por-cliente."
---

# Controle de escopo (Processos)

## Como o MCP do Visus Processos (Workflow) se comporta (release 2026-11)

- **Nada é inferido.** IDs vêm sempre de uma busca (`workflow_buildings_search`, `workflow_deliveries_search`, `workflow_users_search`, `workflow_tasks_search`). Nomes, datas e valores que vão ser gravados precisam ter sido ditos pelo usuário ou aprovados por ele na pré-visualização.
- **A busca de tarefas mostra poucos campos.** `workflow_tasks_search` costuma devolver só id, nome, estágio, prazo, responsáveis, empreendimento e entrega, mesmo pedindo outros campos em `fields`. Estimativa, fase, pontos e quantidade de apontamentos vêm em `workflow_get_task`, uma chamada por tarefa: avise o volume antes de abrir dezenas de tarefas.
- **Horas trabalhadas** vêm de `workflow_get_time_entries`, que exige período (`filters.date`). Pergunte o período; nunca assuma um.
- **`workflow_update_task` substitui listas.** `assignee_ids` e `tags` trocam a lista inteira: leia a tarefa antes com `workflow_get_task` e envie a lista completa, com o que deve ficar. A fase não muda por essa ferramenta.
- **Não há exclusão** de tarefa, entrega ou empreendimento pelo MCP.
- **Horas e cronômetros** sempre ficam no nome do usuário autenticado no conector.
- **Criações por template são assíncronas** e voltam com status `creating`. Confira depois com a busca correspondente.
- **Toda gravação** passa por uma tabela de pré-visualização e um "sim" explícito do usuário.


## Convenção

O MCP não tem campo de "fora de escopo". A skill usa uma etiqueta: pergunte qual o escritório já usa; se não houver, proponha `fora-de-escopo` e mantenha a mesma em toda a conta.

## Modo 1 — Marcar tarefas

1. Tarefas indicadas pelo usuário (`workflow_tasks_search` por nome ou código).
2. `workflow_get_task` em cada uma → etiquetas atuais.
3. Pré-visualização: tarefa, etiquetas atuais, etiquetas depois (as atuais mais a de escopo). Peça "sim".
4. `workflow_update_task` com a lista completa de etiquetas (a ferramenta substitui a lista).

## Modo 2 — Medir e pedir aditivo

1. Empreendimento e período (obrigatório).
2. `workflow_tasks_search` com `tags=[etiqueta]` e o `building_id`.
3. `workflow_get_time_entries` com o período e o `building_id` → some as horas das tarefas marcadas.
4. Valor: `workflow_users_search` devolve um campo `price` por pessoa, que pode ser o valor da hora cadastrado na conta. Confirme com o usuário se é isso antes de usar; se for, valor = horas de cada pessoa × `price` dela. Sem confirmação ou sem `price`, use o valor da hora que o usuário informar, ou entregue só horas.

Entregue:
- Tabela: tarefa, quando foi pedida (data de início), responsável, horas no período, situação.
- Total de horas e, se houver, valor.
- Um texto de pedido de aditivo para o cliente, com a lista dos serviços, pronto para o usuário revisar e enviar. A skill não envia nada.
