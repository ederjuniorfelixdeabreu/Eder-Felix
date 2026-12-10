---
name: processos-qualidade-do-cadastro
description: "Audita a qualidade do cadastro das tarefas no AltoQi Visus Processos (Workflow) pelo MCP: tarefas sem responsável, sem prazo, sem data de início, sem estimativa de horas, sem fase (em planejadores) ou sem etiqueta, por empreendimento e entrega, que deixam os relatórios de atraso, horas e carga pouco confiáveis. Só leitura. Use quando o usuário pedir \"tarefas mal cadastradas\", \"qualidade do cadastro do Workflow\", \"o que falta preencher nas tarefas\", \"tarefas sem estimativa\", \"tarefas sem prazo\", \"higiene das tarefas\", \"por que os relatórios não batem?\" ou variações. Para projetos sem dono e atrasos sem responsável use processos-projetos-sem-gestao."
---

# Qualidade do cadastro de tarefas (Processos)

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

Empreendimento, entrega ou a conta toda. Pergunte se entram só tarefas abertas (padrão). Na conta toda, o volume pode ser alto: proponha começar pelos empreendimentos ativos.

## Etapa 2 — Coletar

1. `workflow_tasks_search` com o recorte, paginando → nome, estágio, prazo, responsáveis, entrega.
2. Os campos que a busca não mostra (estimativa, fase, início, etiquetas) vêm de `workflow_get_task`. Com mais de 80 tarefas, use amostra: até 40 por entrega, escolhidas ao acaso, e diga que os percentuais desses campos são estimados pela amostra.

## Etapa 3 — Verificar

Por tarefa: sem responsável, sem prazo, sem início, sem estimativa, sem fase (só em planejadores), sem etiqueta. Por entrega: percentual de tarefas completas.

## Etapa 4 — Entregar

1. Ranking de entregas pelo percentual de tarefas incompletas.
2. Tabela por campo faltante, com a quantidade.
3. Lista das tarefas abertas com mais campos faltando (link e o que falta).

O preenchimento é decisão de quem gerencia a entrega. Se o usuário quiser completar algo em lote, o campo de datas é tratado em processos-reprogramar-prazos e o de responsável em processos-redistribuir-tarefas.
