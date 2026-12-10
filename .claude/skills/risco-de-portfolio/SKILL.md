---
name: risco-de-portfolio
description: "Use SEMPRE que o usuário pedir visão executiva de risco de atraso no portfólio, ranking de empreendimentos por criticidade, 'quais projetos estão em risco', 'onde devo intervir antes que vire crise', 'empreendimentos com risco classificados em crítico/alto/moderado', 'panorama de risco', 'mapa de calor de empreendimentos', 'quais obras estão perigosas'. Visão de portfólio para priorização executiva (foto do risco HOJE)."
---

# Empreendimentos com risco de atraso

Retrato do risco **hoje** em todo o portfólio, classificando cada empreendimento em **Crítico / Alto / Moderado / Saudável**. Diz onde intervir antes que vire crise. (Para *tendência* — está piorando? — use `tendencia-de-atraso`.)


## Ambiente: Cowork e claude.ai

Esta skill funciona nos dois. Quando ela disser:
- **perguntar ao usuário**: use a ferramenta de perguntas com opções, se o ambiente tiver uma; se não, pergunte em texto, uma pergunta por vez.
- **entregar o arquivo**: use o mecanismo de entrega de arquivos do ambiente (o cartão de arquivo do chat ou o painel de arquivos do Cowork).
- **agendar**: só ofereça se o ambiente tiver agendamento de tarefas (por exemplo, o Cowork). Se não tiver, não ofereça nem prometa execução recorrente.
- **painel**: no Cowork, pode ser um artifact que recarrega os dados ao abrir; nos demais ambientes, um painel estático com os dados desta execução, avisando que é uma foto do momento.

## Personas
Gerente · Diretoria.

## Entradas — pergunte só se houver recorte

Padrão: **todos os empreendimentos `status: "active"`**, janela de pressão de **30 dias**. Se o usuário sugerir recorte, confirme com o usuário: "Quer o portfólio inteiro ou só um **cliente/carteira** específico?". Diga qual padrão usou.

## Plano de consultas ao MCP

1. `workflow_buildings_search({ status: "active", client: <opcional>, limit: 100 })`. Pagine.
2. Para cada `building_id`:
   ```
   workflow_tasks_search({
     building_id,
     entity_type: "empreendimento",
     limit: 100,
     fields: ["task_id","stage","date_end","estimated_hours","hours_worked","assignees"]
   })
   ```
   Pagine.

## Pós-processamento — sinais de risco por empreendimento

- `pct_atrasadas` = (`date_end < hoje` e stage ≠ Finalizada) / total ativas.
- `qtd_sem_responsavel` = tarefas ativas com `assignees` vazio.
- `pressao_30d` = tarefas com `date_end` nos próximos 30 dias e stage ≠ Finalizada (pico de entrega).
- `saldo_horas` = Σ `max(0, estimated_hours − hours_worked)` das ativas (estoque de trabalho).
- `dias_para_deadline_contrato` = `building.date_end − hoje` (se futuro).

**Classificação:**
- **Crítico** — `pct_atrasadas > 30%` **ou** (`dias_para_deadline_contrato < 30` **e** `saldo_horas` alto).
- **Alto** — `pct_atrasadas` 15%–30%, **ou** `qtd_sem_responsavel > 3`.
- **Moderado** — `pct_atrasadas` 5%–15%.
- **Saudável** — o resto.

## Saída (máximo de informação)

**Sempre crie um painel**: cards coloridos por nível, filtro por nível e por cliente, e por empreendimento mostre `pct_atrasadas`, `pressao_30d`, `saldo_horas`, `qtd_sem_responsavel` e `dias_para_deadline_contrato`. No Cowork, o painel pode ser um artifact que chama `workflow_buildings_search` + `workflow_tasks_search` ao abrir (o cabeçalho do Cowork já tem botão Recarregar — não recrie). No claude.ai, gere um painel HTML com os dados desta execução, com data e hora da coleta no topo, e diga que para atualizar basta pedir de novo.

No chat, entregue também um **resumo executivo**: contagem por nível, os 3 empreendimentos mais críticos com o fator dominante de cada um, e ação sugerida.

## Oferta proativa

Se o ambiente tiver agendamento de tarefas, ofereça:

> Quer que eu agende esse painel toda segunda 8h e te avise se algum empreendimento virou Crítico?

Se sim, o agendamento de tarefas do ambiente (se existir) com `cronExpression: "0 8 * * 1"` e prompt que reabre a análise e destaca mudanças de nível.

## Cuidados / edge cases

- Não dependa de `priority` (quase sempre `null`).
- Não rode `workflow_get_task` em loop — agregue só com `workflow_tasks_search`.
- Empreendimento com 0 tarefas → marque "sem dados", não classifique como Saudável.
- `building.date_end` no passado ≠ atraso (contrato longo). Use como sinal só se combinado com `saldo_horas` alto.
- `hours_worked` da busca de tarefas pode vir vazio mesmo com horas lançadas. Quando as horas forem parte da análise, confirme com `workflow_get_time_entries` (filtrando por empreendimento, entrega ou tarefa) e use esse valor; mostre "—" quando não houver dado, nunca 0.
