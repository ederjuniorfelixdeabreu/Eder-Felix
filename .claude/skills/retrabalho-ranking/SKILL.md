---
name: retrabalho-ranking
description: "Use SEMPRE que o usuário pedir ranking de retrabalho, 'quem tem mais retrabalho', 'colaboradores com mais correções', 'taxa de retrabalho por pessoa', 'quem está reentregando muito', 'quem mais precisa de treinamento por retrabalho', 'tarefas que voltaram da revisão'. Apoia decisões de treinamento e gestão de pessoas com dado objetivo, não percepção."
---

# Ranking de retrabalho

Quem na equipe concentra mais tarefas com retrabalho/correção. Base objetiva para treinamento e gestão de pessoas — nunca para punição.


## Ambiente: Cowork e claude.ai

Esta skill funciona nos dois. Quando ela disser:
- **perguntar ao usuário**: use a ferramenta de perguntas com opções, se o ambiente tiver uma; se não, pergunte em texto, uma pergunta por vez.
- **entregar o arquivo**: use o mecanismo de entrega de arquivos do ambiente (o cartão de arquivo do chat ou o painel de arquivos do Cowork).
- **agendar**: só ofereça se o ambiente tiver agendamento de tarefas (por exemplo, o Cowork). Se não tiver, não ofereça nem prometa execução recorrente.
- **painel**: no Cowork, pode ser um artifact que recarrega os dados ao abrir; nos demais ambientes, um painel estático com os dados desta execução, avisando que é uma foto do momento.

## Personas
Coordenador · Gerente · Diretoria.

## Entradas — pergunte só se houver recorte

Padrão: **últimos 90 dias**, todos os colaboradores ativos. Se o usuário quiser outro período ou um empreendimento/equipe, confirme com o usuário: "Qual **período** e qual **escopo** (time todo, empreendimento, disciplina)?".

## Plano de consultas ao MCP

`reworks_count` e `corrections_count` só podem vir de `workflow_get_task`, e **a versão atual do MCP pode não expô-los**: o detalhe da tarefa costuma vir como resumo (nome, estágio, datas, responsáveis, contagens de checklist, comentários e lançamentos). Por isso, antes de rodar o ranking, faça `workflow_get_task` em 3 a 5 tarefas da amostra. Se nenhuma trouxer `reworks_count`/`corrections_count`, **pare** e diga ao usuário que o retrabalho não está disponível pelo MCP nesta versão — não estime a partir de outros campos.

Estratégia em 2 passos para conter custo (quando os campos existirem):

1. **Busca abrangente** das tarefas no período:
   ```
   workflow_tasks_search({
     entity_type: "empreendimento",
     building_id: <opcional>,
     date_end: { gte: <inicio>, lte: <fim> },
     limit: 100,
     fields: ["task_id","name","assignees","building","delivery","stage"]
   })
   ```
   Pagine até esgotar.
2. **Detalhe por tarefa** — `workflow_get_task(task_id)` para cada `task_id`, em paralelo (~10 por vez). Para volumes grandes, divida o trabalho em subagentes, se o ambiente permitir; se não, avise o tempo e processe em lotes.
3. Extraia `reworks_count`, `corrections_count` (trate `null` = 0) e atribua aos `assignees`. Vários responsáveis → distribua o crédito igualmente.

## Pós-processamento — ranking por pessoa

- `total_tarefas_no_periodo`
- `total_retrabalho` = Σ `reworks_count`
- `total_correcoes` = Σ `corrections_count`
- `taxa_retrabalho` = `total_retrabalho / total_tarefas`
- Entrega/estágio onde o retrabalho se concentra (contexto para treinamento)

## Saída — SEMPRE .xlsx

Gere `.xlsx` com a skill `xlsx` (faça `Read` do SKILL.md do xlsx antes). Abas:
- **Ranking** — pessoa · tarefas · retrabalho · correções · taxa · % do total da equipe. Ordem desc por taxa; heatmap na taxa.
- **Detalhe** — cada tarefa com retrabalho > 0: código · nome · empreendimento · entrega · responsável(s) · retrabalho · correções · link.

No chat: top 5 pessoas + leitura crítica em 3 linhas, com **tom de desenvolvimento, não de culpa**. Ex.: "concentração em revisão de compatibilização sugere treinamento no processo, não problema individual". Entregue o arquivo pelo mecanismo de arquivos do ambiente.

## Cuidados / edge cases

- Pessoas com pouquíssimas tarefas → taxa vira ruído; sinalize e não coloque no topo do ranking sem contexto.
- Volume > 500 tarefas → **avise** que rodar `workflow_get_task` em cada uma leva minutos e ofereça amostra primeiro.
- Retrabalho pode ser de causa externa (mudança de escopo do cliente) — deixe isso explícito na leitura.
