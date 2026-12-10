---
name: tendencia-de-atraso
description: "Use SEMPRE que o usuário pedir análise preditiva, 'tendência de atraso', 'projetos que vão atrasar', 'previsão de atraso', 'alerta preditivo de cronograma', 'fatores de risco do empreendimento', 'projetos com risco crescente', 'predizer atraso', 'sinais de atraso futuro', 'o que está piorando'. Caso preditivo de alto valor estratégico que antecipa problemas em vez de só reportar o passado."
---

# Tendência de atraso

Detecta empreendimentos cujo cronograma está **piorando** e gera alertas com fatores de risco. Diferente de `risco-de-portfolio` (foto do risco hoje), este olha a **derivada** — a trajetória.


## Ambiente: Cowork e claude.ai

Esta skill funciona nos dois. Quando ela disser:
- **perguntar ao usuário**: use a ferramenta de perguntas com opções, se o ambiente tiver uma; se não, pergunte em texto, uma pergunta por vez.
- **entregar o arquivo**: use o mecanismo de entrega de arquivos do ambiente (o cartão de arquivo do chat ou o painel de arquivos do Cowork).
- **agendar**: só ofereça se o ambiente tiver agendamento de tarefas (por exemplo, o Cowork). Se não tiver, não ofereça nem prometa execução recorrente.
- **painel**: no Cowork, pode ser um artifact que recarrega os dados ao abrir; nos demais ambientes, um painel estático com os dados desta execução, avisando que é uma foto do momento.

## Personas
Gerente · Diretoria.

## Entradas — pergunte só se houver recorte

Padrão: todos `status: "active"`, janela de comparação de **30 dias**. Se o usuário quiser outra janela ou recorte, confirme com o usuário.

## Plano de consultas ao MCP

1. `workflow_buildings_search({ status: "active", limit: 100 })`. Pagine.
2. Para cada empreendimento, **todas** as tarefas (sem filtro de período — precisamos do histórico):
   ```
   workflow_tasks_search({
     building_id,
     entity_type: "empreendimento",
     limit: 100,
     fields: ["task_id","stage","date_start","date_end","stage_days","hours_worked","estimated_hours","assignees"]
   })
   ```
   Pagine.

## Pós-processamento — sinais preditivos por empreendimento

- **Slip de deadline** — nº de tarefas cuja `date_end` foi adiada na janela. Requer o histórico de alterações da tarefa em `workflow_get_task`; use só nos empreendimentos suspeitos. **Se o histórico não vier** (a versão atual do MCP pode devolver só um resumo da tarefa), descarte este sinal, redistribua o peso dele proporcionalmente entre os demais e diga isso no resultado.
- **Velocity drop** — finalizadas nos últimos 30d / finalizadas nos 30d anteriores. < 1 = desacelerando.
- **Crescimento de revisão** — tarefas em Revisão hoje vs. 30d atrás (via `stage_days` da busca de tarefas).
- **Burn estimativa** — `Σ hours_worked / Σ estimated_hours` em finalizadas > 1.0 (estourando estimativa).
- **Concentração** — % das tarefas ativas em < 2 pessoas (single point of failure).
- **Críticas paradas** — tarefas com `date_end` nos próximos 14d ainda em Fila/Em execução há > N dias.

**Score composto (0–100)**, pesos ajustáveis: Slip 30% · Velocity 25% · Revisão crescente 15% · Burn 15% · Concentração 10% · Críticas paradas 5%.

**Classificação:** > 70 Crítica · 50–70 Alta · 30–50 Moderada · < 30 Estável.

## Saída (máximo de informação)

**Sempre crie um painel** (no Cowork, um artifact que recalcula ao reabrir; no claude.ai, um painel HTML com os dados desta execução e a data da coleta no topo): cada empreendimento como card com sparkline de velocity e badges por sinal; expandir mostra os top 5 fatores de risco específicos daquele empreendimento. No chat, liste os empreendimentos em tendência Crítica/Alta com o **fator dominante** de cada um e a ação sugerida.

## Oferta proativa

Após criar o painel, se o ambiente tiver agendamento, ofereça ronda semanal:
> Quer que eu rode todo domingo 18h e te avise no chat se algum empreendimento subir de nível?

o agendamento de tarefas do ambiente (se existir) com `cronExpression: "0 18 * * 0"`.

## Cuidados / edge cases

- Velocity em baixo volume é ruído → exclua empreendimentos com < 5 finalizadas no período.
- Use `workflow_get_task.history` cirurgicamente, só nos top suspeitos — é a chamada mais cara.
- Deixe claro que é **estimativa de tendência**, não previsão determinística; a ação é revisar cedo, não alarmar.
- `hours_worked` da busca de tarefas pode vir vazio mesmo com horas lançadas. Quando as horas forem parte da análise, confirme com `workflow_get_time_entries` (filtrando por empreendimento, entrega ou tarefa) e use esse valor; mostre "—" quando não houver dado, nunca 0.
