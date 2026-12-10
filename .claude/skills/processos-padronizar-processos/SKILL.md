---
name: processos-padronizar-processos
description: "Compara os processos do Visus Processos (Workflow) de vários empreendimentos com um processo-modelo (template da conta ou processo de referência) pelo MCP: etapas faltando ou sobrando, responsáveis vazios, prazos e recorrência divergentes. Com confirmação, alinha os processos ao modelo. GRAVA. Use quando o usuário pedir \"padroniza os processos\", \"os processos de prefeitura estão iguais?\", \"compara os processos com o template\", \"aplica a nova etapa em todos os processos\", \"processo sem responsável nas etapas\" ou variações. Para criar processos novos use processos-montar-empreendimento."
---

# Padronizar processos (Visus Workflow)

Auditoria de processos contra um modelo + correção em lote opcional.

## Etapa 1 — Modelo e alvo

1. Modelo: um processo de referência (`workflow_deliveries_search(delivery_type="processo", query=...)` → `workflow_get_process`) ou um template (`workflow_delivery_templates_search`, seguindo o cursor). O usuário escolhe; não escolha por ele.
2. Alvo: processos do mesmo tipo em outros empreendimentos — `workflow_deliveries_search(delivery_type="processo", query=..., status="active")`. Mostre a lista e confirme quais entram.

## Etapa 2 — Comparar

`workflow_get_process` em cada alvo. Compare pelo **nome da etapa** (normalize maiúsculas, acentos e espaços):
- Etapa do modelo ausente no alvo.
- Etapa extra no alvo.
- `deadline_days` diferente.
- Etapa sem `assignee_id`.
- Recorrência diferente.
- Ordem diferente.

Tabela: empreendimento | processo | divergência | valor no modelo | valor no alvo.

## Etapa 3 — Propor e aplicar (altera dados)

Pergunte o que deve ser alinhado (ex.: adicionar etapas faltantes e corrigir prazos, mas manter etapas extras e responsáveis atuais). Etapas extras **nunca** são removidas sem pedido explícito, porque podem ser exigência local daquela obra.

Monte o plano por processo, com as operações de `steps` (adicionar sem `step_id`; editar com `step_id`; remover com `step_id` + `_action: "remove"`). Responsável de etapa nova: só se o usuário indicar (resolva com `workflow_users_search`).

Após "sim", `workflow_update_process` em cada processo. Falha em uma etapa não aborta as demais: reporte por processo e por etapa.

## Fechamento

Antes × depois: quantos processos alinhados, divergências que permaneceram por decisão do usuário, falhas. Links dos processos alterados.
