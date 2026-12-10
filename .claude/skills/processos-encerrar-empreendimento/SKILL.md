---
name: processos-encerrar-empreendimento
description: "Conduz o encerramento de um empreendimento no Visus Processos (Workflow) pelo MCP: checklist de pendências (tarefas abertas, atrasadas, sem responsável, cronômetros rodando), resumo de horas e entregas e, com confirmação, finaliza planejadores e processos e muda o status do empreendimento. GRAVA. Use quando o usuário pedir \"encerra o empreendimento\", \"fecha o contrato no Workflow\", \"o projeto acabou, finaliza tudo\", \"checklist de encerramento\", \"posso encerrar?\", \"suspende o empreendimento\" ou variações. Para relatório de andamento sem encerrar use processos-relatorio-empreendimento."
---

# Encerrar empreendimento (Visus Workflow)

Checklist de leitura primeiro; gravação só no fim, com confirmação.

## Etapa 1 — Identificar

`workflow_buildings_search(query=...)`. Mais de um resultado → pergunte. Pergunte também se é **encerramento** (finalizar) ou **suspensão** (pausa).

## Etapa 2 — Checklist (só leitura)

1. Entregas: `workflow_deliveries_search(building_id=...)` → planejadores, processos e centrais com status.
2. Tarefas abertas: `workflow_tasks_search(building_id=..., fields=["task_id","name","stage","assignees","date_end","hours_worked","estimated_hours","delivery","link"])`, seguindo o cursor. Separe: atrasadas (`overdue=true`), sem responsável, em andamento.
3. Processos: `workflow_get_process` em cada processo ativo → etapas ainda não concluídas.
4. Cronômetros: `workflow_active_timers` → algum rodando em tarefa deste empreendimento.
5. Horas: pergunte o período do contrato e consulte `workflow_get_time_entries(filters={date:{gte,lte}, building_id})` para o total final por pessoa e por entrega.

Resultado: semáforo "pode encerrar" / "pendências a resolver", com a lista de bloqueios.

## Etapa 3 — Decidir as pendências

Para tarefas abertas, o usuário decide: concluir no Workflow (feito por ele na plataforma), manter abertas, ou seguir mesmo assim. Esta skill não conclui nem apaga tarefas. Cronômetro rodando: avise o dono; só o próprio usuário pode parar o dele.

## Etapa 4 — Encerrar (altera dados, após "sim")

Mostre o plano e confirme:
- `workflow_update_planner(updates={status:"finished"})` em cada planejador (ou `suspended`).
- `workflow_update_process(updates={status:"finished"})` em cada processo (ou `suspended`).
- `workflow_update_building(status=...)`. Encerramento usa `terminated`; suspensão, `suspended`.

## Fechamento

Resumo de encerramento: entregas finalizadas, horas totais por pessoa e por entrega, pendências que ficaram abertas por decisão do usuário. Ofereça gerar um termo de encerramento em documento.
