---
name: orcamento-alerta-estouros
description: "Faz uma varredura em todas as atividades da obra aberta no AltoQi Visus (Orçamento) pelo MCP procurando estouros de custo e desvios contra o planejado, com ranking por gravidade. Só leitura. Use quando o usuário pedir \"tem estouro de custo?\", \"alguma atividade estourou?\", \"alertas de custo\", \"o que está fora do orçamento\", \"check de saúde financeira\", \"atividades com desvio\" ou variações. Para os indicadores consolidados (CPI, SPI) use orcamento-avanco-fisico-financeiro."
---

# Alerta de Estouros de Custo

Varre todas as atividades do planejamento em busca de estouros reais (custoGasto > custoTotal) e riscos potenciais, gerando ranking de criticidade e recomendações.

## Obter sessionId

Se não disponível no contexto:
1. Chamar `projects-list_sessions`.
2. Com uma sessão, usar automaticamente. Com múltiplas, pedir escolha.

## Coleta de dados

Executar em paralelo:
1. `project-get_data(sessionId)` — nome e dados gerais da obra.
2. `visus-get_planning(sessionId)` — todas as atividades com `custoTotal`, `custoGasto`, `dataInicio`, `dataFim`.
3. `visus-get_cost(sessionId, analit=false, columns=["indice","descricao","valorTotal","hierarquia"])` — orçamento para cross-check e cálculo do BAC.

## Classificação de alertas

Para cada atividade com custoGasto registrado:

| Categoria | Critério | Ícone |
|-----------|---------|-------|
| ESTOURO CRÍTICO | custoGasto > custoTotal × 1,10 (>10% acima) | 🔴 |
| ESTOURO | custoGasto > custoTotal (1–10% acima) | 🟠 |
| EM RISCO | custoGasto > custoTotal × 0,85 (>85% consumido, ainda não estourou) | 🟡 |
| OK | custoGasto ≤ custoTotal × 0,85 | 🟢 |

**Atividades encerradas sem registro** (dataFim < hoje E custoGasto = 0 E custoTotal > 0):
- Classificar como: ⚫ SEM REGISTRO

## Cálculo por alerta

Para cada atividade em alerta:
- Valor do estouro: custoGasto - custoTotal
- % de estouro: (custoGasto / custoTotal - 1) × 100
- Impacto no BAC: valor do estouro / BAC × 100
- Saldo exposto (em risco): custoTotal - custoGasto (quanto ainda pode estourar)

## Apresentação

```
RADAR DE ALERTAS FINANCEIROS — [Nome da Obra]
Varredura: [N] atividades analisadas | Data: [hoje]

RESUMO EXECUTIVO
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
🔴 Estouros críticos (>10%):   [N] atividades — R$ [total estouro]
🟠 Estouros (1–10%):           [N] atividades — R$ [total estouro]
🟡 Em risco (>85% consumido):  [N] atividades — R$ [saldo exposto]
⚫ Encerradas sem registro:    [N] atividades — R$ [total não contabilizado]
🟢 OK:                         [N] atividades

IMPACTO TOTAL: R$ [soma estouros] ([%] do orçamento total)

ESTOUROS CRÍTICOS 🔴
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Atividade               | Planejado  | Executado  | Estouro   | %
[Descrição]             | R$ [valor] | R$ [valor] | R$ [valor]| +[%]

EM RISCO 🟡
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Atividade               | Planejado  | Consumido  | Saldo     | % Consumido
[Descrição]             | R$ [valor] | R$ [valor] | R$ [valor]| [%]

ENCERRADAS SEM REGISTRO ⚫
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
[Descrição] | Encerrada em [dataFim] | Custo não registrado: R$ [custoTotal]
```

**Recomendações automáticas:**
- Para cada estouro crítico: "Revisar contrato/medição de [atividade] — estouro de R$ [X]"
- Se total de estouros > 5% do BAC: "⚠️ Acionar reserva de contingência — impacto relevante no orçamento"
- Se há encerradas sem registro: "Lançar custo das atividades encerradas via `lancar-custo-executado`"
- Se nenhuma atividade tem custoGasto: "ℹ️ Nenhum dado de execução encontrado — registre os custos realizados primeiro"
