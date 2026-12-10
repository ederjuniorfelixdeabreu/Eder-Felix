---
name: tarefas-em-atraso
description: "Use SEMPRE que o usuário pedir tarefas em atraso, lista de atrasos, 'quem está atrasado', 'cobrar atrasos', 'tarefas vencidas', 'priorizar atrasos', 'agrupado por pessoa com total de atrasadas', 'colaboradores com itens vencidos', 'panorama de atraso'. Visão clássica de cobrança e priorização."
---

# Tarefas em atraso

Tarefas `stage ≠ Finalizada` com `date_end < hoje`, agrupadas por responsável com total de atrasadas. Visão clássica de cobrança e priorização.


## Ambiente: Cowork e claude.ai

Esta skill funciona nos dois. Quando ela disser:
- **perguntar ao usuário**: use a ferramenta de perguntas com opções, se o ambiente tiver uma; se não, pergunte em texto, uma pergunta por vez.
- **entregar o arquivo**: use o mecanismo de entrega de arquivos do ambiente (o cartão de arquivo do chat ou o painel de arquivos do Cowork).
- **agendar**: só ofereça se o ambiente tiver agendamento de tarefas (por exemplo, o Cowork). Se não tiver, não ofereça nem prometa execução recorrente.
- **painel**: no Cowork, pode ser um artifact que recarrega os dados ao abrir; nos demais ambientes, um painel estático com os dados desta execução, avisando que é uma foto do momento.

## Personas
Coordenador · Gerente.

## Entradas — pergunte só se houver recorte

Padrão: **todos os empreendimentos ativos**. Se o usuário restringir, confirme com o usuário: "Todos os empreendimentos, um **empreendimento** ou um **cliente** específico?".

## Plano de consultas ao MCP

1. **Filtro nativo `overdue: true`** (a API já cruza `date_end < hoje` e stage ≠ Finalizada):
   ```
   workflow_tasks_search({
     overdue: true,
     entity_type: "empreendimento",
     building_id: <opcional>,
     limit: 100,
     fields: ["task_id","name","stage","date_end","assignees","building","delivery","link"]
   })
   ```
   Pagine.
2. Distribua cada tarefa para todos os seus `assignees`. Tarefas sem `assignees` vão para um bloco **"Sem responsável"** (tratamento dedicado em `projetos-sem-gestao`).

## Pós-processamento — por pessoa

- `qtd_atrasadas`
- `dias_max_atraso` = maior `(hoje − date_end)`
- `qtd_critico` = atrasos > 30 dias
- Empreendimentos afetados por pessoa

## Saída no chat (máximo de informação)

Placar no topo: total geral de atrasadas · pessoas afetadas · **tarefas sem responsável** (destaque). Depois, seções por responsável ordenadas por `qtd_atrasadas` desc:

```
### Responsável (N atrasadas · máx X dias · Y críticas)
| Tarefa | Empreendimento | Entrega | Estágio | Vencia em | Atraso (dias) | Link |
```

## Oferta proativa

Ofereça mensagens de cobrança prontas:
> Quer que eu monte uma mensagem curta e respeitosa de cobrança por pessoa, com as 3 mais urgentes de cada uma?

E, se recorrente, um o agendamento de tarefas do ambiente (se existir) (ex.: segunda 8h).

## Cuidados / edge cases

- Bloco "Sem responsável" é o mais perigoso — coloque no topo em destaque.
- Atraso muito antigo (> 90 dias) pode ser tarefa esquecida/duplicada — sinalize para revisão de cadastro, não só cobrança.
- Mantenha o tom de cobrança respeitoso; o objetivo é desbloquear, não expor.
