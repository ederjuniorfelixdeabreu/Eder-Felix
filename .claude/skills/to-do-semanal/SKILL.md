---
name: to-do-semanal
description: "Use SEMPRE que o usuário pedir o to-do da semana, 'minhas tarefas dessa semana', 'o que tenho até sexta', 'planning semanal', 'agenda da semana', 'o que fulano tem essa semana', 'tarefas com prazo até o fim da semana', 'monta meu planning'. Recorte semanal de altíssima frequência usado em plannings e reuniões."
---

# To-do da semana

Tarefas com `stage ≠ Finalizada` e `date_end` dentro da semana, prontas para planning. Otimizado para a semana corrente e com gancho de agendamento.


## Ambiente: Cowork e claude.ai

Esta skill funciona nos dois. Quando ela disser:
- **perguntar ao usuário**: use a ferramenta de perguntas com opções, se o ambiente tiver uma; se não, pergunte em texto, uma pergunta por vez.
- **entregar o arquivo**: use o mecanismo de entrega de arquivos do ambiente (o cartão de arquivo do chat ou o painel de arquivos do Cowork).
- **agendar**: só ofereça se o ambiente tiver agendamento de tarefas (por exemplo, o Cowork). Se não tiver, não ofereça nem prometa execução recorrente.
- **painel**: no Cowork, pode ser um artifact que recarrega os dados ao abrir; nos demais ambientes, um painel estático com os dados desta execução, avisando que é uma foto do momento.

## Personas
Coordenador · Gerente · Projetista.

## Entradas — SEMPRE pergunte o que faltar

Confirme com o usuário se ambíguo:

1. **Quem** — "As **suas** tarefas, de uma **pessoa** específica, ou do **time todo**?". Para o próprio usuário, use o e-mail dele se o ambiente informar; se não, pergunte o nome.
2. **Semana** — "Semana **atual**, a **próxima**, ou uma específica?". Padrão: corrente (segunda→domingo).

## Plano de consultas ao MCP

1. **Resolver responsável** (se não for time todo):
   - Por email: `workflow_users_search({ email: "<email>" })`.
   - Por nome: `workflow_users_search({ query: "<nome>" })` (desempate perguntando ao usuário se >1).
2. **Calcular limites da semana** — segunda 00:00 → domingo 23:59 no fuso local (use `bash date` se precisar).
3. **Buscar tarefas**:
   ```
   workflow_tasks_search({
     assignee_ids: [user_id],           // omitir se time todo
     entity_type: "empreendimento",
     date_end: { gte: <segunda>, lte: <domingo> },
     sort: { field: "date_end", direction: "asc" },
     limit: 100,
     fields: ["task_id","name","stage","date_end","estimated_hours","hours_worked","building","delivery","assignees","link"]
   })
   ```
   Pagine. Descarte `stage = "Finalizada"`.

## Saída no chat (máximo de informação)

Tabela **agrupada por dia** (seg→sex, e fim de semana só se houver itens). Por item: tarefa · empreendimento · entrega · estágio · est.(h) · link. Se for "time todo", inclua a coluna **Responsável**.

Cabeçalho com totais: nº de tarefas · Σ horas estimadas restantes · % atrasadas no recorte · dia mais carregado. Marque 🔴 tarefas que já entram a semana atrasadas.

## Oferta proativa

Se o ambiente tiver agendamento de tarefas, ofereça:
> Quer que eu rode esse to-do toda segunda 7h e te mande pronto pro planning?

Se aceitar: o agendamento de tarefas do ambiente (se existir) com `cronExpression: "0 7 * * 1"` e `prompt` autocontido que reexecuta esta skill com os mesmos parâmetros (responsável, escopo).

## Diferença para skills vizinhas

- Período arbitrário (ex.: "janeiro") → use `tarefas-por-responsavel`.
- Foco em hoje/amanhã do time → use `to-do-diario`.

## Cuidados / edge cases

- Semana sem tarefas → diga explicitamente e ofereça olhar a próxima.
- "Time todo" pode retornar volume alto → mantenha a tabela por dia enxuta e resuma por pessoa no cabeçalho.
- `hours_worked` da busca de tarefas pode vir vazio mesmo com horas lançadas. Quando as horas forem parte da análise, confirme com `workflow_get_time_entries` (filtrando por empreendimento, entrega ou tarefa) e use esse valor; mostre "—" quando não houver dado, nunca 0.
- Se o conector MCP estiver autenticado numa conta compartilhada ou de serviço, o e-mail informado pelo ambiente pode não ser o da pessoa. Antes de buscar "as minhas tarefas", confirme o nome de quem está pedindo.
