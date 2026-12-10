---
name: axis-cronograma-para-tarefas
description: "Leva as atividades do cronograma 4D da obra no AltoQi Visus (Orçamento) para o AltoQi Visus Processos (Workflow) como tarefas de acompanhamento e medição, cruzando os dois MCPs: escolhe o período (ex.: próximas 4 semanas), cria uma tarefa por atividade com datas, custo previsto e frente da EAP, e não duplica em rodadas seguintes. Lê o Visus e GRAVA no Processos, com aprovação. Use quando o usuário pedir \"cria as tarefas de medição da obra\", \"leva o cronograma para o Workflow\", \"tarefas de acompanhamento das próximas semanas\", \"o time de obra precisa das atividades no Workflow\", \"sincroniza o cronograma com as tarefas\" ou variações."
---

# Cronograma do Visus → tarefas no Processos

## Regras para skills que cruzam MCPs

- **Cada lado com sua sessão.** Eberick, Builder e Visus (Orçamento) abrem sessões próprias: `projects-list_sessions` lista todas; identifique a de cada programa pelo nome do projeto e confirme com o usuário que são da mesma obra. Collab e Processos não usam sessão.
- **Mesma obra, nomes diferentes.** O nome da obra costuma variar entre os sistemas (código num, nome no outro). Mostre o par encontrado e peça confirmação antes de cruzar dados.
- **MCP não conectado não vira "ok".** Se um dos MCPs da skill não estiver disponível, a parte dele aparece como "não verificado", e a skill segue com o que tiver.
- **O Collab só lê.** Nada é gravado no Collab: quando a skill precisa "devolver" algo para lá, entrega o texto para o usuário colar.
- **Gravação só com aprovação**, e só no MCP que grava nessa skill.


## Como o MCP do Visus (Orçamento) se comporta (release 2026-11)

- **Sessão primeiro:** `projects-list_sessions` → `sessionId`. Mais de uma sessão → pergunte qual obra.
- **`bdi` vem como texto no formato brasileiro** (ex.: "27,87"): troque a vírgula por ponto antes de calcular.
- **`wbsFilter` diferencia acentos:** prefira termos curtos ou sem acento e confira o resultado.
- **Colunas do orçamento:** confira as disponíveis com `visus-get_columns` antes de pedir colunas em `visus-get_cost`.
- **Ter regra não significa quantificar:** o que importa é o campo `quantify` da regra e se a prévia (`rules-get_preview`) gera itens.


## Como o MCP do Visus Processos (Workflow) se comporta (release 2026-11)

- **Nada é inferido.** IDs vêm sempre de uma busca (`workflow_buildings_search`, `workflow_deliveries_search`, `workflow_users_search`, `workflow_tasks_search`). Nomes, datas e valores que vão ser gravados precisam ter sido ditos pelo usuário ou aprovados por ele na pré-visualização.
- **A busca de tarefas mostra poucos campos.** `workflow_tasks_search` costuma devolver só id, nome, estágio, prazo, responsáveis, empreendimento e entrega, mesmo pedindo outros campos em `fields`. Estimativa, fase, pontos e quantidade de apontamentos vêm em `workflow_get_task`, uma chamada por tarefa: avise o volume antes de abrir dezenas de tarefas.
- **Horas trabalhadas** vêm de `workflow_get_time_entries`, que exige período (`filters.date`). Pergunte o período; nunca assuma um.
- **`workflow_update_task` substitui listas.** `assignee_ids` e `tags` trocam a lista inteira: leia a tarefa antes com `workflow_get_task` e envie a lista completa, com o que deve ficar. A fase não muda por essa ferramenta.
- **Não há exclusão** de tarefa, entrega ou empreendimento pelo MCP.
- **Horas e cronômetros** sempre ficam no nome do usuário autenticado no conector.
- **Criações por template são assíncronas** e voltam com status `creating`. Confira depois com a busca correspondente.
- **Toda gravação** passa por uma tabela de pré-visualização e um "sim" explícito do usuário.


## Etapa 1 — Origem e destino

1. Sessão do Visus; `project-get_data`.
2. Período (pergunte; ex.: próximas 4 semanas) e frentes, se o usuário quiser filtrar.
3. Empreendimento e entrega no Processos (mesma obra, confirmada) e o responsável por frente.

## Etapa 2 — Atividades

`visus-get_planning` → atividades com início, fim, custo previsto e frente. Fique com as que começam ou estão em andamento no período.

## Etapa 3 — Montar

- **Nome:** `[Obra] <atividade>`.
- **Datas:** as do cronograma.
- **Descrição:** frente da EAP, custo previsto e o lembrete do que registrar (percentual executado e custo real, que vão para o Visus pelas skills orcamento-lancar-avanco-fisico e orcamento-lancar-custo-executado).
- **Checklist opcional:** "medir avanço", "registrar custo", "fotos".
- **Etiqueta de vínculo:** `visus-<identificador da atividade>`.

## Etapa 4 — Evitar duplicata, pré-visualizar e gravar

Busque cada etiqueta; existente fica de fora, mas se as datas mudaram no cronograma, mostre a diferença e ofereça atualizar (`workflow_update_task` com as datas, após "sim"). Tabela de pré-visualização; após "sim", `workflow_create_task`.
