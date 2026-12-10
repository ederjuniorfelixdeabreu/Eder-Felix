---
name: processos-criar-tarefas-em-lote
description: "Transforma uma lista, uma ata de reunião, um escopo de contrato ou uma planilha em tarefas no AltoQi Visus Processos (Workflow) pelo MCP, com fase, responsável, datas, estimativa, prioridade, etiquetas e checklist, sempre com pré-visualização aprovada antes de gravar e sem duplicar tarefas que já existem. GRAVA. Use quando o usuário pedir \"cria essas tarefas no Workflow\", \"transforma a ata em tarefas\", \"lança o escopo como tarefas\", \"importa a planilha de atividades\", \"cria as tarefas do planejador\", \"distribui essas atividades para o time\" ou variações. Para criar a estrutura (empreendimento, planejador, processo, fases) use processos-montar-empreendimento."
---

# Criar tarefas em lote (Processos)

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


## Etapa 1 — Destino

1. Empreendimento (`workflow_buildings_search`) e entrega onde as tarefas vão entrar (`workflow_deliveries_search` com `building_id`). Fases só existem em planejadores.
2. Se a entrega não existir, pare e sugira processos-montar-empreendimento.

## Etapa 2 — Ler a fonte

Lista colada, ata, escopo ou planilha anexada. Extraia uma tarefa por atividade, com o que a fonte disser de responsável, prazo, fase e itens de checklist. Não invente prazo, estimativa ou responsável que a fonte não traga: deixe em branco na pré-visualização e pergunte se o usuário quer preencher.

Responsáveis: converta nomes em IDs com `workflow_users_search`. Nome ambíguo ou não encontrado fica marcado para o usuário resolver.

## Etapa 3 — Evitar duplicata

`workflow_tasks_search` na entrega com `query` pelo nome de cada tarefa. Se já existir tarefa com o mesmo nome (ou quase), marque "já existe" e não crie, a menos que o usuário peça.

## Etapa 4 — Pré-visualizar

Tabela: nº, nome, fase, responsável, início, prazo, estimativa (h), prioridade, etiquetas, itens de checklist, situação (nova, já existe, falta dado). Peça um "sim" explícito. Aceite ajustes e mostre a tabela de novo.

## Etapa 5 — Gravar e confirmar

`workflow_create_task` uma a uma. No fim: criadas (com link), puladas e falhas com o motivo. Estágio e prioridade precisam ser nomes que existem na conta; se a gravação recusar, informe e grave sem o campo, com aviso.
