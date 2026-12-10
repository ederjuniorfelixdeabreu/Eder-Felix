---
name: horas-por-colaborador
description: "Use SEMPRE que o usuário pedir horas trabalhadas, apontamento, timesheet, 'quanto cada um trabalhou', 'horas por pessoa por projeto', 'horas em maio', 'fechamento de horas', 'base de produtividade', 'quanto a fulana lançou em janeiro', 'horas no empreendimento X por colaborador'. Base de custo, faturamento e produtividade para fechamento mensal."
---

# Horas por colaborador e empreendimento

Quanto cada colaborador trabalhou em cada empreendimento num período. Alimenta fechamento mensal, timesheet, revisão de margem e produtividade.


## Ambiente: Cowork e claude.ai

Esta skill funciona nos dois. Quando ela disser:
- **perguntar ao usuário**: use a ferramenta de perguntas com opções, se o ambiente tiver uma; se não, pergunte em texto, uma pergunta por vez.
- **entregar o arquivo**: use o mecanismo de entrega de arquivos do ambiente (o cartão de arquivo do chat ou o painel de arquivos do Cowork).
- **agendar**: só ofereça se o ambiente tiver agendamento de tarefas (por exemplo, o Cowork). Se não tiver, não ofereça nem prometa execução recorrente.
- **painel**: no Cowork, pode ser um artifact que recarrega os dados ao abrir; nos demais ambientes, um painel estático com os dados desta execução, avisando que é uma foto do momento.

## Personas
Gerente · Diretoria.

## Entradas — SEMPRE pergunte o que faltar

Confirme com o usuário se faltar:
1. **Período** — "Qual **período**? (mês corrente, maio/2026, Q1, últimos 30 dias)". Padrão: mês corrente.
2. **Recorte** — "Todos os empreendimentos, um **empreendimento**, um **cliente** ou um **colaborador** específico?". Se citar um sem nome, pergunte qual.

## Plano de consultas ao MCP

As horas vêm dos **lançamentos**, filtrados pela data em que a hora foi registrada — não pelas tarefas. Filtrar tarefas pelo prazo (`date_end`) e somar as horas delas erra o período: hora lançada em maio numa tarefa com prazo em junho ficaria fora do relatório de maio.

1. **Resolver o recorte** (só o que o usuário pediu):
   - Colaborador → `workflow_users_search({ query: "<nome>" })` → `user_id` (desempate se houver mais de um).
   - Empreendimento → `workflow_buildings_search({ query: "<nome>" })` → `building_id`.
   - Cliente → `workflow_buildings_search({ client: "<nome>", limit: 100 })` → lista de `building_id`. Pagine.
   - Todos → sem filtro além da data.
2. **Lançamentos do período**:
   ```
   workflow_get_time_entries({
     filters: { date: { gte: <inicio>, lte: <fim> }, user_id?, building_id? },
     limit: 200
   })
   ```
   Siga o `cursor` até o fim. Para um cliente com vários empreendimentos, uma chamada por `building_id`. Cada lançamento traz data, início, fim, duração (h), tarefa, colaborador e origem (`manual` ou `timer`). Cronômetros ainda rodando não entram — avise se `workflow_active_timers` mostrar algum.
3. **Empreendimento e entrega de cada lançamento** — os lançamentos trazem a tarefa; para agrupar por empreendimento/entrega, busque as tarefas envolvidas com `workflow_tasks_search({ building_id, fields: ["task_id","name","building","delivery"] })` e cruze pelo `task_id`. Não use o `hours_worked` da busca de tarefas como valor de horas: ele pode vir vazio mesmo com horas lançadas.

## Saída — SEMPRE .xlsx

Gere `.xlsx` com a skill `xlsx` (faça `Read` do SKILL.md do xlsx antes). Abas:
- **Matriz horas** — linhas = colaboradores, colunas = empreendimentos, valores = horas no período; linha/coluna de total; heat-map.
- **Detalhado** — uma linha por lançamento: colaborador · empreendimento · entrega · tarefa · data · início · fim · horas · origem (manual/cronômetro).
- **Resumo por colaborador** — total de horas · nº de empreendimentos tocados · % do tempo no top-1 · média horas/dia útil.
- **Custo (opcional)** — se `users[].price` existir: `horas × price` por colaborador; separe **valorado** de **não valorado**.

No chat: 4 linhas com totais + link, e entregue o arquivo pelo mecanismo de arquivos do ambiente.

## Oferta proativa

Ofereça fechamento mensal automático via o agendamento de tarefas do ambiente (se existir).

## Cuidados / edge cases

- Lançamentos com duração 0,0 h (cronômetro iniciado e parado na hora) → ignore na soma e informe quantos foram.
- Os lançamentos ficam em nome do usuário com que o conector MCP foi autenticado. Se aparecer uma conta compartilhada ou de serviço concentrando horas, sinalize: provavelmente são horas de outras pessoas lançadas pelo conector.
- `price` pode ser `null` → não custeie essa pessoa; sinalize.
- Período longo e equipe grande → muitos lançamentos; avise o volume e ofereça começar pelo empreendimento ou pela pessoa pedida.
