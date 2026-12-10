---
name: tarefas-por-responsavel
description: "Use SEMPRE que o usuário pedir a lista de tarefas de uma pessoa específica em um período, ou perguntar 'o que o fulano tem pra entregar', 'tarefas atribuídas ao X', 'lista do beltrano em janeiro', 'o que fulano deve fazer', 'pendências do projetista Y', 'quais tarefas o fulano tem em janeiro'. Consulta operacional de altíssima frequência usada por coordenadores, gerentes e o próprio projetista."
---

# Tarefas por responsável e período

Lista completa das tarefas de uma pessoa num período — define o foco de trabalho dela. Consulta operacional de altíssima frequência.


## Ambiente: Cowork e claude.ai

Esta skill funciona nos dois. Quando ela disser:
- **perguntar ao usuário**: use a ferramenta de perguntas com opções, se o ambiente tiver uma; se não, pergunte em texto, uma pergunta por vez.
- **entregar o arquivo**: use o mecanismo de entrega de arquivos do ambiente (o cartão de arquivo do chat ou o painel de arquivos do Cowork).
- **agendar**: só ofereça se o ambiente tiver agendamento de tarefas (por exemplo, o Cowork). Se não tiver, não ofereça nem prometa execução recorrente.
- **painel**: no Cowork, pode ser um artifact que recarrega os dados ao abrir; nos demais ambientes, um painel estático com os dados desta execução, avisando que é uma foto do momento.

## Personas
Coordenador · Gerente · Projetista.

## Entradas — SEMPRE pergunte o que faltar

Extraia da fala do usuário e, se faltar **quem** ou **período**, pergunte ao usuário:

1. **Quem** — nome ou parte do nome. Se o usuário não disse, pergunte: "De qual **responsável** você quer as tarefas?" (ou "as suas próprias?").
2. **Período** — "esta semana", "janeiro", "próximos 10 dias", intervalo. Se faltar: "Qual **período**? (semana atual, um mês, um intervalo)".
3. **Status** — padrão `≠ Finalizada`. Só inclua concluídas se o usuário pedir "tudo, inclusive concluídas".
4. **Empreendimento** (opcional) — se citado, filtre por `building_id`.

## Plano de consultas ao MCP

1. **Resolver o nome em `user_id`**
   `workflow_users_search({ query: "<nome>", active: true })`. Se vier mais de um, **desempate perguntando ao usuário** mostrando `nome + email`. Se o usuário pediu "minhas tarefas", use o e-mail do usuário, se o ambiente informar, via `workflow_users_search({ email })`.

2. **Buscar tarefas**
   ```
   workflow_tasks_search({
     assignee_ids: [user_id],
     entity_type: "empreendimento",
     date_end: { gte: <inicio_periodo>, lte: <fim_periodo> },
     sort: { field: "date_end", direction: "asc" },
     limit: 100,
     fields: ["task_id","name","stage","date_end","estimated_hours","hours_worked","building","delivery","priority","link"]
   })
   ```
   Pagine via `cursor`. Filtre localmente `stage = "Finalizada"` (salvo se pediram tudo).

## Saída no chat (máximo de informação)

Tabela markdown **agrupada por empreendimento**, ordenada por `date_end` asc:

| Empreendimento | Tarefa | Entrega | Estágio | Vence | Est. (h) | Trab. (h) | Link |

Use o `link` como hyperlink no código/nome da tarefa. Marque com 🔴 as com `date_end < hoje`.

Rodapé com **resumo**: total de tarefas · % em atraso · Σ horas estimadas restantes · empreendimento com mais itens · próxima tarefa a vencer.

## Oferta proativa

Se o recorte for útil de forma recorrente ("me manda isso toda segunda"), ofereça o agendamento de tarefas do ambiente (se existir).

## Quando delegar para outra skill

- Pergunta sobre **si mesmo + semana** ("o que tenho essa semana") → prefira `to-do-semanal` (formato planning + agendamento).
- Foco em **hoje/amanhã** do time → `to-do-diario`.

## Cuidados / edge cases

- Nome ambíguo (duas pessoas com o mesmo nome) → sempre desempate antes de rodar a busca de tarefas.
- Pessoa sem tarefas no período → responda explicitamente "nenhuma tarefa no recorte" em vez de tabela vazia.
- `estimated_hours`/`hours_worked` podem ser `null` → mostre "—" em vez de 0 enganoso.
- `hours_worked` da busca de tarefas pode vir vazio mesmo com horas lançadas. Quando as horas forem parte da análise, confirme com `workflow_get_time_entries` (filtrando por empreendimento, entrega ou tarefa) e use esse valor; mostre "—" quando não houver dado, nunca 0.
- Se o conector MCP estiver autenticado numa conta compartilhada ou de serviço, o e-mail informado pelo ambiente pode não ser o da pessoa. Antes de buscar "as minhas tarefas", confirme o nome de quem está pedindo.
