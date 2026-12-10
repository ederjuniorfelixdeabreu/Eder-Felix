---
name: processos-montar-empreendimento
description: "Monta a estrutura de um empreendimento novo no Visus Processos (Workflow) pelo MCP: empreendimento (contrato), planejadores, processos com etapas e recorrência, fases e equipe, de preferência copiando templates da conta ou da biblioteca AltoQi. GRAVA, sempre com plano aprovado antes. Use quando o usuário pedir \"cria o empreendimento no Workflow\", \"abre o contrato novo\", \"monta o planejador do projeto\", \"cria um processo de aprovação\", \"configura a obra a partir do template\", \"adiciona fases ao planejador\", \"coloca a equipe no planejador\" ou ajustes de estrutura. Para criar as TAREFAS use processos-criar-tarefas-em-lote."
---

# Montar empreendimento no Visus Workflow

Cria e ajusta a estrutura: **empreendimento → entregas (planejador / processo / central) → fases e etapas → equipe**. Todas as ferramentas aqui gravam dados.

## Regras que valem sempre

1. **Nunca inventar valores.** `code` do empreendimento, nomes de planejador/processo, datas e valores contratados vêm do usuário. Ao usar template, o nome novo NÃO é o nome do template — pergunte.
2. **Checar antes de criar.** `workflow_buildings_search` e `workflow_deliveries_search` antes de qualquer criação, para não duplicar.
3. **Plano antes de executar.** Monte o plano completo, mostre, e só grave após "sim" explícito.
4. Criações por template são assíncronas (`status: "creating"`). Informe isso e confira depois com `workflow_deliveries_search(status="creating")` / `workflow_buildings_search`.

## Etapa 1 — Cliente e empreendimento

1. Cliente: `workflow_clients_search` pelo nome. Não existe → avise; o MCP não cria cliente, o usuário cadastra no Workflow.
2. Empreendimento já existe? `workflow_buildings_search(query=..., client=...)`. Se sim, use-o.
3. Novo: pergunte nome, **código** e datas. Ofereça templates com `workflow_building_templates_search` (busque todas as páginas até `next_cursor` nulo; acima de 5 páginas, pergunte antes). Template de empreendimento copia toda a estrutura — nesse caso pule para a Etapa 4.

## Etapa 2 — Entregas

Para cada entrega pedida, defina o tipo:
- **Planejador** (projeto com fases e tarefas): `workflow_create_planner` — modos `blank`, `account_template` ou `altoqi_template`; aceita `date_start`, `contracted_value`, `description`, `user_ids` (até 20).
- **Processo** (fluxo com etapas, ex.: aprovação na prefeitura): `workflow_create_process` — em `blank`, aceita `steps` (nome, `assignee_id`, `deadline_days`) e `recurrence` (`interval` + `period` em dias/semanas/meses).
- **Central** ou cópia de entrega existente: `workflow_create_delivery` (com `template_id` de `workflow_delivery_templates_search`).

Templates: liste com `workflow_delivery_templates_search` e mostre ao usuário; não escolha por ele.

## Etapa 3 — Fases e equipe

- Fases de um planejador: `workflow_create_phase(delivery_id, name)` — uma chamada por fase, na ordem informada.
- Equipe: `workflow_users_search` → IDs → `user_ids` (na criação) ou `workflow_update_planner(user_ids=...)` (aditivo; não remove ninguém).

## Etapa 4 — Ajustes posteriores

- Planejador: `workflow_update_planner` (nome, descrição, início, valor, status `active`/`suspended`/`finished`).
- Processo: primeiro `workflow_get_process` para obter os `step_id`; depois `workflow_update_process` com operações por etapa — adicionar (sem `step_id`), editar (com `step_id`), remover (`step_id` + `_action: "remove"`). Falha em uma etapa não aborta as outras: reporte cada uma.
- Empreendimento: `workflow_update_building` (nome, status, datas, cliente).

## Plano de execução (mostrar antes de gravar)

Tabela com: ordem | ação | ferramenta | parâmetros principais | template (se houver). Exemplo de linha: `2 | Criar planejador "Projeto estrutural" | workflow_create_planner | building_id=<id>, altoqi_template <id>, início 2026-12-01 | Projeto Estrutural padrão`.

## Fechamento

Liste o que foi criado com os links devolvidos (`link`), o que ficou em "creating" e o que falhou. Sugira em uma linha o próximo passo (criar tarefas ou acompanhar o empreendimento com as skills oficiais `processos-relatorio-empreendimento` e `processos-relatorio-planejadores`).
