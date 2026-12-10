---
name: orcamento-lancar-avanco-fisico
description: "Registra o percentual de avanço físico das atividades do planejamento 4D da obra aberta no AltoQi Visus (Orçamento) pelo MCP, com conferência antes de gravar. GRAVA. Use quando o usuário disser \"lança o avanço físico\", \"a atividade está 60% concluída\", \"atualiza o % executado\", \"marca como concluído\", \"registra o progresso de\" ou variações. Para valores em reais use orcamento-lancar-custo-executado."
---

# Lançar Avanço Físico

Registra o percentual de avanço físico (`percentualExecutado`) em atividades do planejamento, permitindo calcular EVM completo com avanço independente do custo registrado.

## ⚠️ Aviso importante

Esta skill **modifica dados** no Visus Desktop. Sempre confirmar com o usuário antes de executar `visus-update_planning`.

## Obter sessionId

Se não disponível: chamar `projects-list_sessions`.

## Etapa 1 — Identificar atividades

Chamar `visus-get_planning(sessionId)` para obter a lista completa de atividades.

**Localização da atividade:**
- Por nome/descrição: busca por substring (case-insensitive).
- Por índice EAP: usar diretamente.
- Múltiplos resultados: apresentar lista e pedir confirmação.

## Etapa 2 — Verificar situação atual

Para cada atividade identificada, apresentar:

```
ATIVIDADE IDENTIFICADA
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Índice:           [indice]
Descrição:        [descricao]
Período:          [dataInicio] → [dataFim]
Custo Planejado:  R$ [custoTotal]
Custo Executado:  R$ [custoGasto] ([% do planejado])
% Físico atual:   [percentualExecutado atual ou "não registrado"]
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Novo % físico a registrar: [valor informado pelo usuário]%

[CPI implícito] = custoGasto / (% físico × custoTotal)
```

Validações:
- % deve ser entre 0 e 100.
- Se % = 100 e custoGasto = 0: alertar "⚠️ Atividade marcada como 100% físico sem custo registrado — lançar custo via `lancar-custo-executado`?"
- Se % < % anterior: "⚠️ Redução de avanço — confirma regressão de [anterior]% para [novo]%?"

Aguardar confirmação explícita.

## Etapa 3 — Registrar avanço

Somente após confirmação:
```
visus-update_planning(
  sessionId,
  atividades: [
    { indice: "[indice]", percentualExecutado: [valor] },
    ...
  ]
)
```

Após atualização: `project-save(sessionId)`.

## Etapa 4 — Apresentar EVM atualizado

Recalcular indicadores com o novo % físico:

```
AVANÇO REGISTRADO ✅
[N] atividade(s) atualizada(s)

RESUMO EVM ATUALIZADO
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Atividade          | % Físico | Custo Plan. | Custo Exec. | CPI impl.
[Descrição]        | [%]      | R$ [valor]  | R$ [valor]  | [valor]

CONSOLIDADO DA OBRA
% Físico médio ponderado: [%]
BCWP estimado:            R$ [valor]
ACWP registrado:          R$ [valor]
CPI consolidado:          [valor]
```

Se `custoGasto` estiver em branco para a atividade, sugerir uso de `lancar-custo-executado` em conjunto.
