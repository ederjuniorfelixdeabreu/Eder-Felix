---
name: orcamento-lancar-custo-executado
description: "Registra o custo executado (gasto real) em atividades do planejamento 4D da obra aberta no AltoQi Visus (Orçamento) pelo MCP, com conferência antes de gravar. GRAVA. Use quando o usuário disser \"lança o custo executado\", \"a atividade gastou R$ X\", \"registra o gasto de\", \"atualiza o realizado de\", \"lançamento de medição\", \"registra o que foi gasto em\" ou variações. Para percentual executado use orcamento-lancar-avanco-fisico."
---

# Lançar Custo Executado

Registra o custo gasto real (`custoGasto`) em uma ou mais atividades do planejamento 4D, permitindo acompanhar o avanço físico-financeiro e calcular variações de custo.

## ⚠️ Aviso importante

Esta skill **modifica dados** no Visus Desktop. Sempre confirmar com o usuário antes de executar `visus-update_planning`. Nunca atualizar sem confirmação explícita.

## Obter sessionId

Se não disponível no contexto:
1. Chamar `projects-list_sessions`.
2. Com uma sessão, usar automaticamente. Com múltiplas, pedir escolha.
3. Se indisponível, solicitar o ID diretamente.

## Etapa 1: Identificar atividades

Chamar `visus-get_planning(sessionId)` para obter a lista completa de atividades com seus índices, descrições e `custoTotal` planejado.

**Se o usuário especificou a atividade pelo nome/descrição:**
- Buscar o índice correspondente na lista retornada (busca por substring na descrição).
- Se encontrar múltiplas, apresentar as opções e pedir confirmação.

**Se o usuário especificou pelo índice:**
- Usar diretamente.

**Se o usuário não especificou:**
- Apresentar a lista de atividades com custo planejado > 0 e pedir que escolha.

## Etapa 2: Verificar situação atual

Para cada atividade identificada, mostrar ao usuário:

```
ATIVIDADE IDENTIFICADA
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Índice:          [indice]
Descrição:       [descricao]
Período:         [dataInicio] → [dataFim]
Custo Planejado: R$ [custoTotal]
Custo Executado: R$ [custoGasto atual ou "não registrado"]
Variação atual:  R$ [diferença] ([%])
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Novo valor a lançar: R$ [valor informado pelo usuário]
```

Pedir confirmação explícita antes de prosseguir: "Confirma o lançamento de R$ [valor] como custo executado em [descrição]?"

## Etapa 3: Executar atualização

Somente após confirmação:

```
visus-update_planning(
  sessionId,
  atividades: [
    { indice: "[indice]", custoGasto: [valor] },
    ...
  ]
)
```

**Múltiplos lançamentos:** Se o usuário informou vários de uma vez, montar o array com todas as atividades e executar em uma única chamada.

Após a atualização, chamar `project-save(sessionId)` para persistir as alterações.

## Etapa 4: Apresentar resultado

Após salvar, chamar `visus-get_planning(sessionId)` novamente para confirmar os valores registrados e apresentar o resumo de avanço:

```
LANÇAMENTO REALIZADO ✅
[N] atividade(s) atualizada(s) e salvas

RESUMO DO AVANÇO FINANCEIRO
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Atividade             | Planejado    | Executado    | Variação
[Descrição]           | R$ [valor]   | R$ [valor]   | [+/-R$] ([%])
...

CONSOLIDADO DA OBRA
Custo Total Planejado: R$ [soma custoTotal]
Custo Total Executado: R$ [soma custoGasto]
Variação Total:        R$ [diferença] ([%])
% Executado:           [%]
```

Se `custoGasto > custoTotal` em alguma atividade, emitir alerta: "⚠️ Estouro de custo em [atividade]: planejado R$ [X], executado R$ [Y] (+R$ [diferença])."

Se o usuário quiser lançar também a duração ou predecessores da mesma atividade, incluir esses campos no array da mesma chamada `visus-update_planning`.
