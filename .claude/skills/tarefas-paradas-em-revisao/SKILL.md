---
name: tarefas-paradas-em-revisao
description: "Use SEMPRE que o usuário pedir tarefas presas em revisão, 'o que está esperando aprovação', 'tarefas paradas no review', 'review atrasado', 'desbloqueio de revisão', 'tarefas há mais de X dias em revisão', 'fila de revisão acumulada', 'o que tá segurando entrega na revisão'. Etapa que costuma acumular silenciosamente."
---

# Tarefas paradas em revisão

Tarefas presas no estágio **Revisão** há mais de X dias. Aciona desbloqueio direcionado numa etapa que acumula sem alarde.


## Ambiente: Cowork e claude.ai

Esta skill funciona nos dois. Quando ela disser:
- **perguntar ao usuário**: use a ferramenta de perguntas com opções, se o ambiente tiver uma; se não, pergunte em texto, uma pergunta por vez.
- **entregar o arquivo**: use o mecanismo de entrega de arquivos do ambiente (o cartão de arquivo do chat ou o painel de arquivos do Cowork).
- **agendar**: só ofereça se o ambiente tiver agendamento de tarefas (por exemplo, o Cowork). Se não tiver, não ofereça nem prometa execução recorrente.
- **painel**: no Cowork, pode ser um artifact que recarrega os dados ao abrir; nos demais ambientes, um painel estático com os dados desta execução, avisando que é uma foto do momento.

## Personas
Coordenador · Gerente.

## Entradas — pergunte só se ambíguo

Confirme com o usuário se relevante:
1. **Limite mínimo** — "A partir de quantos **dias parados** eu considero preso? (padrão 5)".
2. **Escopo** — "Todos os ativos (padrão), um **empreendimento** ou um **planejador** específico?".

## Plano de consultas ao MCP

1. ```
   workflow_tasks_search({
     stage: "Revisão",
     entity_type: "empreendimento",
     building_id: <opcional>,
     delivery_id: <opcional>,
     limit: 100,
     fields: ["task_id","name","assignees","date_end","building","delivery","stage_days","link"]
   })
   ```
   Pagine.
2. **Dias parados** por tarefa: em `stage_days`, ache a chave de Revisão (geralmente com `end: null` enquanto ainda em Revisão). `dias_parados = agora − start`. Se `stage_days` vier vazio, tente `workflow_get_task(task_id)` e use `stage_transition_dates.review.entered_at` **se existir**; a versão atual do MCP pode devolver só um resumo sem essas datas. Nesse caso, liste a tarefa como "em Revisão, sem data de entrada" num bloco à parte, sem estimar os dias.
3. Filtre `dias_parados >= limite`. Ordene desc.

## Saída no chat (máximo de informação)

Tabela ordenada por `dias_parados` desc:

| Tarefa | Empreendimento | Entrega | Responsável | Dias parados | Deadline original | Link |

Cabeçalho:
- Total acima do limite · maior tempo individual (e quem está com ela).
- **Top 3 responsáveis** com mais itens presos (provável gargalo humano).
- Quantas já passaram do `date_end` (revisão + atraso = risco duplo).

Sugestão final em uma linha:
> Considere uma rodada de revisão dedicada hoje — N tarefas concentradas em K pessoas.

## Oferta proativa

Se o usuário pede esse corte com frequência, ofereça o agendamento de tarefas do ambiente (se existir) semanal.

## Cuidados / edge cases

- `stage_days` ausente em tarefas antigas → `workflow_get_task` só nessas.
- Se o gargalo geral do fluxo ainda não foi diagnosticado, sugira `analise-de-gargalo` para a visão por estágio.
- Revisão vazia acima do limite → responda "nada preso além de N dias", é o cenário bom.
