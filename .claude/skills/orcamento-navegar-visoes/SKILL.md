---
name: orcamento-navegar-visoes
description: "Lista, troca e analisa as visões do projeto aberto no AltoQi Visus (Orçamento) pelo MCP: qual visão está ativa, quais existem e como fica o orçamento dentro de cada uma. Use quando o usuário pedir \"quais visões existem\", \"muda para a visão X\", \"troca de visão\", \"analisa na visão de fundações\", \"qual a visão ativa\" ou variações."
---

# Navegar entre Visões do Projeto

Lista todas as visões disponíveis, permite trocar de visão e re-analisa o orçamento na visão selecionada.

## O que é uma visão no Visus?

Uma visão é um filtro salvo da EAP — permite trabalhar com um subconjunto da obra (ex: "Torre A", "Fase 1", "Apenas Estrutura"). Cada visão tem seu próprio conjunto de itens e totais.

## Obter sessionId

Se não disponível: chamar `projects-list_sessions`.

## Modo 1 — Listar visões disponíveis

Chamar em paralelo:
1. `project-get_views(sessionId)` — todas as visões salvas (ID, nome, total de itens).
2. `project-get_active_view(sessionId)` — visão atualmente ativa.
3. `project-get_data(sessionId)` — nome da obra.

```
VISÕES DO PROJETO — [Nome da Obra]
Visão ativa: [nome]

VISÕES DISPONÍVEIS
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
#  | Nome da Visão          | Itens EAP | Status
1  | [Visão completa]       | [N]       | ← ATIVA
2  | [Visão X]              | [N]       |
3  | [Visão Y]              | [N]       |
```

Perguntar ao usuário se quer trocar para alguma visão e analisar.

## Modo 2 — Trocar de visão

1. Identificar o ID da visão pelo nome (busca por substring).
2. Se ambíguo, apresentar opções e pedir confirmação.
3. **Informar ao usuário** que a visão mudará no Visus Desktop antes de executar.
4. Chamar `project-switch_view(sessionId, viewId)`.
5. Confirmar: `project-get_active_view(sessionId)`.

```
VISÃO ALTERADA ✅
Agora em: [nome da nova visão] | [N] itens EAP
```

## Modo 3 — Analisar na visão selecionada

Após confirmar a visão, executar análise financeira filtrada:
1. `visus-get_cost(sessionId, analit=false, columns=["indice","descricao","valorTotal","hierarquia"])` — custo da visão ativa.
2. `visus-get_wbs(sessionId)` — EAP da visão.

Apresentar resumo financeiro indicando que os valores são filtrados pela visão.

> ⚠️ A troca de visão altera o estado do Visus Desktop — sempre avisar o usuário antes de executar `project-switch_view`.
