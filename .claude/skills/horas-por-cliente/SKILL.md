---
name: horas-por-cliente
description: "Use SEMPRE que o usuário pedir horas por cliente, 'horas investidas no cliente X', 'rentabilidade por cliente', 'detalhamento de horas por tipo de entrega', 'cobrança do cliente X', 'análise de margem por cliente', 'quanto a gente entregou pra esse cliente em janeiro'. Suporta cobrança, escopo e análise de rentabilidade por cliente."
---

# Horas por colaborador e por entrega, por cliente

Horas investidas em um cliente num período, detalhadas por colaborador e por tipo de entrega (`planejador` / `processo` / `central`). Peça-chave para diretoria, financeiro e cobrança.


## Ambiente: Cowork e claude.ai

Esta skill funciona nos dois. Quando ela disser:
- **perguntar ao usuário**: use a ferramenta de perguntas com opções, se o ambiente tiver uma; se não, pergunte em texto, uma pergunta por vez.
- **entregar o arquivo**: use o mecanismo de entrega de arquivos do ambiente (o cartão de arquivo do chat ou o painel de arquivos do Cowork).
- **agendar**: só ofereça se o ambiente tiver agendamento de tarefas (por exemplo, o Cowork). Se não tiver, não ofereça nem prometa execução recorrente.
- **painel**: no Cowork, pode ser um artifact que recarrega os dados ao abrir; nos demais ambientes, um painel estático com os dados desta execução, avisando que é uma foto do momento.

## Personas
Gerente · Diretoria.

## Entradas — SEMPRE pergunte o que faltar

Ambos são obrigatórios. Se faltar, pergunte ao usuário:
1. **Cliente** — "Para qual **cliente** você quer o relatório de horas?" (o nome como está cadastrado no Workflow).
2. **Período** — "Qual **período**? (janeiro/2026, Q1, abril...)".

## Plano de consultas ao MCP

As horas vêm dos **lançamentos**, filtrados pela data em que a hora foi registrada — não pelo prazo das tarefas. Somar o `hours_worked` de tarefas filtradas por `date_end` erra o período e o total.

1. `workflow_clients_search({ query: "<nome>" })` para confirmar a grafia do cliente; depois `workflow_buildings_search({ client: "<nome confirmado>", limit: 100 })`. Pagine. (Reúne todos os empreendimentos do cliente.)
2. Para cada empreendimento, lançamentos do período:
   ```
   workflow_get_time_entries({
     filters: { date: { gte: <inicio>, lte: <fim> }, building_id },
     limit: 200
   })
   ```
   Siga o `cursor`. Cada lançamento traz data, início, fim, duração (h), tarefa, colaborador e origem (`manual`/`timer`).
3. **Tipo de entrega** — monte `delivery_id → delivery_type` com `workflow_deliveries_search({ building_id })`. Para ligar cada lançamento à entrega, use as tarefas do empreendimento (`workflow_tasks_search({ building_id, fields: ["task_id","delivery"] })`) cruzando pelo `task_id`; ou, se preferir, consulte `workflow_get_time_entries` por `delivery_id`, uma entrega por vez.
4. **Custo (opcional)** — `workflow_users_search` devolve `price` (custo/hora) de cada colaborador.

## Saída — SEMPRE .xlsx

Gere `.xlsx` com a skill `xlsx` (faça `Read` do SKILL.md do xlsx antes). Abas:
- **Resumo cliente** — cliente · período · empreendimentos atendidos · colaboradores envolvidos · horas totais.
- **Por entrega** — tipo (planejador/processo/central) × horas × % do total.
- **Por colaborador × entrega** — matriz colaboradores × `delivery_type` × horas.
- **Detalhado** — cada lançamento: data · colaborador · empreendimento · entrega · tipo · tarefa · início · fim · horas · origem.
- **Custo/margem (opcional)** — se `users[].price` existir: Σ `horas × price` por colaborador; separe valorado de não valorado.

No chat: framing financeiro em 3–4 linhas (horas totais, distribuição por tipo de entrega, custo estimado se aplicável) + link, entregue pelo mecanismo de arquivos do ambiente.

## Cuidados / edge cases

- `price` pode ser `null` → separe "valorado" de "não valorado"; não some custo de quem não tem preço.
- Lançamentos com duração 0,0 h (cronômetro iniciado e parado na hora) → ignore na soma.
- Os lançamentos ficam em nome do usuário com que o conector MCP foi autenticado; uma conta compartilhada ou de serviço concentrando horas indica lançamentos de outras pessoas — sinalize.
- Cliente com muitos empreendimentos → muitas consultas; avise e ofereça começar pelo empreendimento mais relevante.
- Confirme a grafia do cliente com `workflow_clients_search` antes de buscar os empreendimentos (evita rodar com nome que não bate).
