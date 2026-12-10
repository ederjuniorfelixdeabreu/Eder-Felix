---
name: relatorio-planejadores
description: "Use SEMPRE que o usuário pedir relatório de planejadores, 'lista de planejadores ativos com fases e datas', 'cronograma integrado dos planejadores', 'visão dos planejadores de todos os empreendimentos', 'datas de início e fim por fase', 'planejadores ativos por obra', 'panorama de cronograma'. Consolidação multi-projeto que hoje é manual e tediosa."
---

# Relatório de planejadores

Todos os planejadores (entregas do tipo `planejador`) ativos, com fases e datas de início/fim. Visão integrada de cronograma multi-projeto que hoje é montada na mão.


## Ambiente: Cowork e claude.ai

Esta skill funciona nos dois. Quando ela disser:
- **perguntar ao usuário**: use a ferramenta de perguntas com opções, se o ambiente tiver uma; se não, pergunte em texto, uma pergunta por vez.
- **entregar o arquivo**: use o mecanismo de entrega de arquivos do ambiente (o cartão de arquivo do chat ou o painel de arquivos do Cowork).
- **agendar**: só ofereça se o ambiente tiver agendamento de tarefas (por exemplo, o Cowork). Se não tiver, não ofereça nem prometa execução recorrente.
- **painel**: no Cowork, pode ser um artifact que recarrega os dados ao abrir; nos demais ambientes, um painel estático com os dados desta execução, avisando que é uma foto do momento.

## Personas
Coordenador · Gerente · Diretoria.

## Entradas — pergunte só se houver recorte

Confirme com o usuário se relevante:
- **Status** — "Só empreendimentos **ativos** (padrão) ou incluir **suspensos**?"
- **Cliente** — "De algum **cliente** específico ou todos?"

## Plano de consultas ao MCP

1. `workflow_buildings_search({ status: "active", client?, limit: 100 })`. Pagine.
2. Para cada `building_id`, planejadores:
   ```
   workflow_deliveries_search({
     building_id,
     delivery_type: "planejador",
     status: "active",
     limit: 100
   })
   ```
   Pagine.
3. Para cada `delivery_id` (planejador), tarefas para extrair fases:
   ```
   workflow_tasks_search({
     delivery_id,
     entity_type: "empreendimento",
     limit: 100,
     fields: ["task_id","name","phase","date_start","date_end","stage","assignees"]
   })
   ```
   Pagine.

## Pós-processamento

Agrupe por `(building, delivery, phase)`. Por fase: `date_start` mínimo, `date_end` máximo, duração (dias), qtd de tarefas, % finalizadas, responsáveis distintos. Marque fases com `date_end < hoje` e % concluído < 100 como **atrasadas**.

## Saída — SEMPRE .xlsx

Gere `.xlsx` com a skill `xlsx` (faça `Read` do SKILL.md do xlsx antes). Abas:
- **Planejadores** — empreendimento · cliente · planejador · status · nº fases · nº tarefas · % concluído · início · fim.
- **Fases** — empreendimento · planejador · fase · início · fim · duração · tarefas · % concluído · situação. Inclua **Gantt** (barra horizontal por fase) se viável.
- **Tarefas detalhadas** — para auditoria (opcional).

No chat: 3 linhas de totais (nº empreendimentos · nº planejadores · nº fases distintas · quantas fases atrasadas) + link, entregue pelo mecanismo de arquivos do ambiente.

## Cuidados / edge cases

- `phase = null` → agrupe como "Sem fase".
- `delivery_type` pode aparecer como "Agreement" em `workflow_get_task`; confie no valor canônico de `workflow_deliveries_search.delivery_type`.
- Empreendimento sem planejador ativo → liste em nota "sem planejador ativo" (pode ser um alerta de cadastro).
