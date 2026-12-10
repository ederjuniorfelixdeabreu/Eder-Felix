---
name: relatorio-empreendimento
description: "Use SEMPRE que o usuário pedir um relatório consolidado por empreendimento — '% concluído', '% atrasado', 'horas registradas por empreendimento', 'status geral dos projetos', 'relatório mensal de empreendimentos', 'panorama dos contratos ativos', 'fechamento por obra', 'como está o empreendimento X'. Substitui o cruzamento manual de planilhas e exportações."
---

# Relatório consolidado do empreendimento

Para cada empreendimento: % de tarefas concluídas, % em atraso, % sem responsável, horas registradas e horas estimadas pendentes. Substitui o relatório manual que hoje exige cruzar várias planilhas.


## Ambiente: Cowork e claude.ai

Esta skill funciona nos dois. Quando ela disser:
- **perguntar ao usuário**: use a ferramenta de perguntas com opções, se o ambiente tiver uma; se não, pergunte em texto, uma pergunta por vez.
- **entregar o arquivo**: use o mecanismo de entrega de arquivos do ambiente (o cartão de arquivo do chat ou o painel de arquivos do Cowork).
- **agendar**: só ofereça se o ambiente tiver agendamento de tarefas (por exemplo, o Cowork). Se não tiver, não ofereça nem prometa execução recorrente.
- **painel**: no Cowork, pode ser um artifact que recarrega os dados ao abrir; nos demais ambientes, um painel estático com os dados desta execução, avisando que é uma foto do momento.

## Personas
Coordenador · Gerente · Diretoria.

## Entradas — SEMPRE pergunte o que faltar

Padrão: **todos os empreendimentos `status: "active"`**. Se o usuário mencionou um alvo, use-o; se o pedido citar "cliente" ou "empreendimento" sem dizer qual, pergunte ao usuário:
- "Para qual **empreendimento** (ou todos os ativos)?"
- "De algum **cliente** específico?"
- "Qual **período de referência** para as horas? (padrão: mês corrente)"

## Plano de consultas ao MCP

1. `workflow_buildings_search({ status: "active", client: <opcional>, query: <opcional>, limit: 100 })`. Pagine.
2. Para cada `building_id`, **todas** as tarefas (paginando):
   ```
   workflow_tasks_search({
     building_id,
     entity_type: "empreendimento",
     limit: 100,
     fields: ["task_id","name","stage","date_end","estimated_hours","hours_worked","assignees","delivery"]
   })
   ```

## Pós-processamento — métricas por empreendimento

- `total_tarefas`
- `pct_finalizadas` = `stage = Finalizada` / total × 100
- `pct_atrasadas` = (`date_end < hoje` e stage ≠ Finalizada) / total × 100
- `pct_sem_responsavel` = `assignees` vazio / total × 100
- `horas_trabalhadas_total` = Σ das durações de `workflow_get_time_entries({ filters: { building_id, date: <período de referência> } })` — não some o `hours_worked` das tarefas
- `horas_estimadas_pendentes` = Σ `max(0, estimated_hours − hours_worked)` nas não finalizadas
- `progresso_horas` = `horas_trabalhadas / (horas_trabalhadas + horas_estimadas_pendentes)`
- Distribuição por estágio (contagem em Fila / Em execução / Revisão / Finalizada)

## Saída — SEMPRE .xlsx

Gere `.xlsx` com a skill `xlsx`. **Antes**, leia o SKILL.md da skill `xlsx` do ambiente para usar o padrão correto. Abas:

- **Resumo** — uma linha por empreendimento com todas as métricas. Formatação condicional em `pct_atrasadas` (verde < 10%, amarelo 10–25%, vermelho > 25%) e barra de dados em `pct_finalizadas`.
- **Por estágio** — pivot empreendimento × estágio.
- **Tarefas críticas** — atrasadas (top 30 por dias de atraso) com responsável e link.
- **Sem responsável** — tarefas ativas sem `assignees`, por empreendimento.

Salve na pasta de saída do ambiente como `relatorio-empreendimentos-<YYYYMM>.xlsx`. No chat, entregue um **resumo executivo de 3–5 linhas** (portfólio total, pior e melhor empreendimento por atraso, horas totais) + link para o arquivo, e entregue o arquivo pelo mecanismo de arquivos do ambiente.

## Oferta proativa

Ofereça fechamento mensal automático: o agendamento de tarefas do ambiente (se existir) no 1º dia útil do mês.

## Cuidados / edge cases

- Empreendimento com 0 tarefas → "sem dados", evite divisão por zero.
- `building.date_end` no passado ≠ atraso (contrato longo ainda ativo).
- Some `entity_type: "empreendimento"` apenas — não misture `oportunidade`.
- `hours_worked` da busca de tarefas pode vir vazio mesmo com horas lançadas. Quando as horas forem parte da análise, confirme com `workflow_get_time_entries` (filtrando por empreendimento, entrega ou tarefa) e use esse valor; mostre "—" quando não houver dado, nunca 0.
