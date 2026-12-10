---
name: analise-de-gargalo
description: "Use SEMPRE que o usuário pedir para investigar onde o fluxo trava, identificar gargalos, descobrir a causa raiz de atraso recorrente, analisar em que etapa as tarefas mais empacam, ou perguntar 'por que esse processo está atrasando', 'onde estamos perdendo tempo', 'qual etapa está estrangulando o projeto', 'gargalo da aprovação X', 'gargalo do planejador Y', 'em que estágio as tarefas ficam presas'. Diagnóstico que ataca a causa raiz."
---

# Análise de gargalo

Identifica em qual estágio do fluxo (Fila / Em execução / Revisão / Finalizada) as tarefas acumulam tempo acima do esperado, com base em `stage_days` / `stage_transition_dates`. Diagnóstico de causa raiz — termina com hipótese e ação.


## Ambiente: Cowork e claude.ai

Esta skill funciona nos dois. Quando ela disser:
- **perguntar ao usuário**: use a ferramenta de perguntas com opções, se o ambiente tiver uma; se não, pergunte em texto, uma pergunta por vez.
- **entregar o arquivo**: use o mecanismo de entrega de arquivos do ambiente (o cartão de arquivo do chat ou o painel de arquivos do Cowork).
- **agendar**: só ofereça se o ambiente tiver agendamento de tarefas (por exemplo, o Cowork). Se não tiver, não ofereça nem prometa execução recorrente.
- **painel**: no Cowork, pode ser um artifact que recarrega os dados ao abrir; nos demais ambientes, um painel estático com os dados desta execução, avisando que é uma foto do momento.

## Personas
Coordenador · Gerente · Diretoria.

## Entradas — SEMPRE pergunte o que faltar

Confirme com o usuário se faltar:

1. **Alvo** — "Analisar o gargalo de qual **empreendimento** ou de qual **entrega/processo**?" (ex.: o nome de um empreendimento ou de um processo de aprovação). Sem alvo, não rode — o resultado agregando o portfólio inteiro é pouco acionável (ofereça isso só se o usuário insistir em "visão geral").
2. **Janela de análise** — padrão **últimos 90 dias**. Aceite outros valores.

## Plano de consultas ao MCP

1. **Resolver alvo**
   - Empreendimento citado: `workflow_buildings_search({ query: "...", status: "active" })` → `building_id`.
   - Entrega/processo citado: `workflow_deliveries_search({ query: "...", building_id, status: "active" })` → `delivery_id`.
   - Se houver mais de um match, **desempate perguntando ao usuário**.

2. **Listar tarefas do escopo** (paginando):
   ```
   workflow_tasks_search({
     building_id | delivery_id: ...,
     entity_type: "empreendimento",
     limit: 100,
     fields: ["task_id","name","stage","stage_days","date_start","date_end","assignees"]
   })
   ```

3. **Tempo por estágio de cada tarefa** a partir de `stage_days` (chaves de stage com `{start, end}` ISO). Se `end` for null, use **agora** e marque "ainda lá". Se `stage_days` vier vazio numa tarefa antiga, tente `workflow_get_task(task_id)` e use `stage_transition_dates` **se existir** (só nessas). A versão atual do MCP pode devolver só um resumo sem essas datas: nesse caso, deixe a tarefa fora das médias e informe quantas ficaram sem histórico.

## Pós-processamento — agregação

Por estágio nominal (Fila / Em execução / Revisão / Finalizada):
- **média, mediana e p90** de dias de permanência.
- **% de tarefas atualmente presas** ali.
- **Top 5 tarefas** com maior tempo parado no estágio atual.
- **Concentração humana**: nº de pessoas que respondem pelo estágio-gargalo (single point of failure).

Gargalo = estágio com maior **mediana de permanência** + maior **acúmulo atual**. Costuma ser **Revisão**.

## Saída no chat (máximo de informação)

1. **Diagnóstico em uma linha** — qual estágio é o gargalo e por quê.
2. **Tabela por estágio**: nº atual · média · mediana · p90 · maior individual.
3. **Top 5 tarefas presas** — código · nome · estágio · dias parados · responsável (link).
4. **Concentração** — quem segura o gargalo.
5. **Hipótese + ação sugerida** — ex.: "Revisão concentrada em 2 pessoas; redistribua ou faça mutirão de review hoje."

Se o gargalo for **Revisão**, sugira invocar `tarefas-paradas-em-revisao` para o corte acionável item a item.

## Cuidados / edge cases

- Escopo com poucas tarefas (< 8 finalizadas) → medianas são ruído; avise e trate como qualitativo.
- Não confie em `priority` (quase sempre `null`).
- `workflow_get_task` só nas tarefas com `stage_days` ausente — é a chamada cara.
