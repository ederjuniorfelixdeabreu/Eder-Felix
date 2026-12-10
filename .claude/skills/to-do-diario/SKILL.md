---
name: to-do-diario
description: "Use SEMPRE que o usuário pedir o to-do do dia, 'o que minha equipe entrega hoje', 'o que vence hoje e amanhã', 'briefing da daily', 'cobranças de hoje', 'preparar daily', 'o que tem pra hoje no time', 'desbloqueios urgentes', 'o que precisa sair hoje'. Uso diário pela liderança em dailies, cobranças e desbloqueios em tempo real."
---

# To-do do dia

O que a equipe precisa entregar **hoje e amanhã**, mais o que já está **em atraso**, organizado por pessoa. Insumo direto para a daily e para cobranças em tempo real.


## Ambiente: Cowork e claude.ai

Esta skill funciona nos dois. Quando ela disser:
- **perguntar ao usuário**: use a ferramenta de perguntas com opções, se o ambiente tiver uma; se não, pergunte em texto, uma pergunta por vez.
- **entregar o arquivo**: use o mecanismo de entrega de arquivos do ambiente (o cartão de arquivo do chat ou o painel de arquivos do Cowork).
- **agendar**: só ofereça se o ambiente tiver agendamento de tarefas (por exemplo, o Cowork). Se não tiver, não ofereça nem prometa execução recorrente.
- **painel**: no Cowork, pode ser um artifact que recarrega os dados ao abrir; nos demais ambientes, um painel estático com os dados desta execução, avisando que é uma foto do momento.

## Personas
Coordenador · Gerente.

## Entradas — pergunte só se houver recorte

Padrão: **hoje + amanhã**, **toda a equipe ativa**. Se o usuário restringir, confirme com o usuário: "Quer o **time inteiro**, uma **equipe/disciplina**, ou um **empreendimento** específico?". Se citar equipe nomeada, peça os nomes ou o empreendimento.

## Plano de consultas ao MCP

1. Calcule `hoje 00:00` e `amanhã 23:59` no fuso local.
2. **Tarefas do recorte hoje+amanhã**:
   ```
   workflow_tasks_search({
     entity_type: "empreendimento",
     building_id: <opcional>,
     date_end: { gte: <hoje>, lte: <amanha> },
     sort: { field: "date_end", direction: "asc" },
     limit: 100,
     fields: ["task_id","name","stage","date_end","assignees","building","delivery","estimated_hours","hours_worked","link"]
   })
   ```
   Filtre `stage ≠ Finalizada`. Pagine.
3. **Tarefas em atraso ainda abertas** — segunda chamada com `overdue: true` (mesmos `fields`). Elas precisam aparecer na daily.

## Saída no chat (máximo de informação)

Estrutura **por responsável** (uma seção por pessoa), cada um com duas listas:
- 🔴 **Atrasadas** (`overdue`) — `[code] nome — empreendimento — estágio` (link).
- 🟡 **Hoje e amanhã** — idem, com o dia.

Resumo executivo no topo (3–4 linhas):
- Total vencendo hoje · amanhã · em atraso.
- Pessoas com > 5 itens (sobrecarga do dia).
- **Tarefas sem responsável** (zero `assignees`) — risco silencioso, liste-as num bloco próprio.
- Empreendimento com mais entregas do dia.

## Oferta proativa

Se o ambiente tiver agendamento de tarefas, ofereça:
> Quer que eu rode esse briefing todo dia útil às 8h pra você abrir a daily com ele na mão?

Se sim: o agendamento de tarefas do ambiente (se existir) com `cronExpression: "0 8 * * 1-5"` e prompt autocontido reexecutando esta skill no mesmo escopo.

## Cuidados / edge cases

- Não esqueça o passo `overdue: true` — sem ele a daily perde os atrasos, que são o mais urgente.
- Dia sem entregas → mostre só o bloco de atrasos + "nada vence hoje/amanhã".
- Tarefa com múltiplos `assignees` aparece na seção de cada um.
- `hours_worked` da busca de tarefas pode vir vazio mesmo com horas lançadas. Quando as horas forem parte da análise, confirme com `workflow_get_time_entries` (filtrando por empreendimento, entrega ou tarefa) e use esse valor; mostre "—" quando não houver dado, nunca 0.
