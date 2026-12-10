---
name: visus-workflow-apontamento-horas
description: Registra horas no Visus Workflow pelo MCP — iniciar, ver e parar cronômetro, e lançar horas manuais a partir de uma descrição livre do dia ("das 9 às 11 no projeto X, depois reunião até 12h"). Use quando o usuário disser "inicia o cronômetro", "para o timer", "qual timer está rodando", "lança minhas horas de hoje", "apontamento de horas", "registra que trabalhei em", "esqueci de apontar ontem" ou variações de GRAVAR horas. Para RELATÓRIOS de horas use as skills oficiais do Workflow horas-por-colaborador e horas-por-cliente; para carga de trabalho use alocacao-de-recursos.
---

# Apontamento de horas (Visus Workflow)

Só cobre o lado de **escrita**. Relatório e fechamento de horas são das skills oficiais `horas-por-colaborador` e `horas-por-cliente`.


## Como o MCP do Workflow se comporta (release 2026-11)

- **`workflow_tasks_search` devolve também tarefas concluídas.** Não existe campo de status: a situação vem no `stage`, que pode ser "Finalizada", "Fila", "Em execução", "Revisão" ou vazio. Tarefa aberta = `stage` diferente de "Finalizada". Estágio vazio conta como aberta, e vale apontar que está sem estágio.
- **Não há contagem total.** A busca devolve até 100 por página com `next_cursor`. Para saber quantas são, siga o cursor até o fim; em volumes grandes, avise e resuma por entrega em vez de listar tudo.
- **Campos vazios são omitidos.** `hours_worked`, `estimated_hours`, `deadline_days` e recorrência simplesmente não aparecem quando não há valor. Trate como "não informado", nunca como zero.
- **IDs de usuário** saem de `workflow_users_search` (nome ou e-mail). O resultado também traz `price` (custo/hora) e o nível de acesso.

## Regras

1. Nunca presumir data, horário ou tarefa. O MCP proíbe valores inferidos.
2. Lançamentos e cronômetros são sempre do **usuário com que o conector MCP está autenticado** — que pode não ser a pessoa na conversa. Isso acontece, por exemplo, quando o conector foi configurado com uma conta compartilhada ou de serviço. Antes do primeiro lançamento da sessão, consulte `workflow_get_time_entries` do dia filtrando por tarefa ou empreendimento (não por `user_id`) e leia o campo `user` dos lançamentos recentes; se não for a pessoa que está pedindo, **avise antes de gravar** que as horas ficarão em nome dessa conta e que a correção é reconectar o MCP com o login dela. Não é possível lançar horas em nome de outra pessoa.
3. Antes de gravar, mostre o que será lançado e peça confirmação. Exceção: "inicia/para o cronômetro na tarefa X" com tarefa inequívoca já vale como confirmação.

## Cronômetro

- Iniciar: ache a tarefa com `workflow_tasks_search(query=..., assignee_ids=[id do usuário], fields=["task_id","name","stage","building","delivery","link"])` e ignore as de `stage` "Finalizada". Mais de uma → pergunte. Antes de iniciar, `workflow_active_timers(task_id=...)`: o Workflow permite **vários cronômetros simultâneos na mesma tarefa**, então não abra outro se já houver um rodando. Depois `workflow_start_time_tracking`.
- Ver o que está rodando: `workflow_active_timers`.
- Parar: `workflow_stop_time_tracking(timer_id)` com o ID de `workflow_active_timers`. Mais de um ativo → pergunte qual. Informe o tempo total registrado. Os horários voltam em UTC no `started_at` e no horário local no histórico: mostre sempre o local.

## Lançamento manual a partir de texto livre

Converta a descrição do usuário em blocos:

| Data | Início | Fim | Tarefa (busca) | task_id |
|---|---|---|---|---|

1. Horários em 24h (`hh:mm`). "Manhã toda" ou "umas 2 horas" não bastam: peça início e fim.
2. Resolva cada tarefa com `workflow_tasks_search(query=...)`. Ambígua → pergunte; não achou → não lance e avise.
3. Sinalize sobreposição de horários (o Workflow aceita, mas costuma ser erro de digitação).
4. Antes de lançar, consulte `workflow_get_time_entries(filters={date:{gte:dia,lte:dia}, task_id:...})` para não duplicar o que já foi apontado. Filtrar pelo `user_id` da pessoa (vindo de `workflow_users_search`) só funciona se o conector estiver autenticado com o login dela — ver a regra 2.
5. Cronômetro iniciado e parado na hora vira um lançamento de 0,0 h (início igual ao fim). Se houver no dia, mencione; não é possível apagar pelo MCP.
6. Após "sim", `workflow_add_time_entry` para cada bloco; reporte sucesso ou falha por linha e o total do dia.
