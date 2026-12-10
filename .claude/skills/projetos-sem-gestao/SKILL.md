---
name: projetos-sem-gestao
description: "Use SEMPRE que o usuário pedir para encontrar projetos abandonados, sem dono, sem responsável, 'empreendimentos sem gestão ativa', 'tarefas em atraso sem ninguém atribuído', 'projetos no escuro', 'onde estamos perdendo controle', 'obras sem responsável nas tarefas atrasadas', 'quais projetos ninguém está tocando'. Detecta projetos sem gestão ativa, ponto cego clássico."
---

# Projetos sem gestão

Empreendimentos com tarefas **em atraso e sem nenhum responsável atribuído** — padrão clássico de projeto que perdeu dono. Termina com sugestão de quem assumir.


## Ambiente: Cowork e claude.ai

Esta skill funciona nos dois. Quando ela disser:
- **perguntar ao usuário**: use a ferramenta de perguntas com opções, se o ambiente tiver uma; se não, pergunte em texto, uma pergunta por vez.
- **entregar o arquivo**: use o mecanismo de entrega de arquivos do ambiente (o cartão de arquivo do chat ou o painel de arquivos do Cowork).
- **agendar**: só ofereça se o ambiente tiver agendamento de tarefas (por exemplo, o Cowork). Se não tiver, não ofereça nem prometa execução recorrente.
- **painel**: no Cowork, pode ser um artifact que recarrega os dados ao abrir; nos demais ambientes, um painel estático com os dados desta execução, avisando que é uma foto do momento.

## Personas
Coordenador · Gerente.

## Entradas — pergunte só se houver recorte

Padrão: **todos os empreendimentos `status: "active"`**. Se o usuário restringir a um cliente/carteira, confirme com o usuário. Caso genérico, rode o padrão e diga isso.

## Plano de consultas ao MCP

1. `workflow_buildings_search({ status: "active", limit: 100 })`. Pagine.
2. Para cada `building_id`, tarefas em atraso:
   ```
   workflow_tasks_search({
     building_id,
     entity_type: "empreendimento",
     overdue: true,
     limit: 100,
     fields: ["task_id","name","stage","date_end","assignees","delivery","link"]
   })
   ```
   Pagine.
3. Filtre localmente as com `assignees` vazio/ausente. Conte por empreendimento.
4. **Sugestão de dono** — para cada `delivery` afetado, rode `workflow_tasks_search({ delivery_id })` e tire a **moda** dos `assignees` das demais tarefas (o responsável mais frequente da entrega).

## Saída no chat (máximo de informação)

Tabela de empreendimentos com ≥ 1 tarefa atrasada sem dono:

| Empreendimento | Cliente | Atrasadas s/ dono | Mais antiga (dias) | Entrega afetada | Sugestão de dono |

Abaixo, no máximo 10 **ações imediatas** — uma linha por tarefa crítica com link e o responsável sugerido. Cabeçalho com total de empreendimentos afetados e total de tarefas órfãs.

## Oferta proativa

Se o ambiente tiver agendamento de tarefas, ofereça:

> Quer que eu rode isso toda segunda 8h e te avise se aparecer projeto novo nesse estado?

Se sim: o agendamento de tarefas do ambiente (se existir) com `cronExpression: "0 8 * * 1"`.

## Cuidados / edge cases

- Distinga "sem responsável" (0 `assignees`) de "responsável inativo" — se possível cheque `active` do assignee; um responsável desligado é igualmente um buraco de gestão.
- Empreendimento sem atrasos → não aparece (é o esperado).
- Cruze com `tarefas-em-atraso` quando o usuário quiser o panorama de atraso completo, não só os órfãos.
