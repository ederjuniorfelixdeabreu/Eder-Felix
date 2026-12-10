---
name: orcamento-avanco-fisico-financeiro
description: "Calcula o avanço físico e financeiro da obra aberta no AltoQi Visus (Orçamento) pelo MCP com indicadores de valor agregado (EVM): BCWS, BCWP, ACWP, CPI, SPI, variações e projeção de conclusão (EAC, VAC). Só leitura. Use quando o usuário pedir \"avanço da obra\", \"quanto foi executado\", \"avanço físico-financeiro\", \"EVM\", \"CPI\", \"SPI\", \"gastamos mais que o planejado?\", \"tendência de conclusão\" ou variações. Para lançar o realizado use orcamento-lancar-custo-executado e orcamento-lancar-avanco-fisico."
---

# Avanço Físico-Financeiro (EVM)

Calcula os indicadores de Earned Value Management cruzando planejamento 4D com custo executado, gerando diagnóstico de desempenho de custo e prazo com projeção de conclusão.

## Obter sessionId

Se não disponível no contexto:
1. Chamar `projects-list_sessions` para listar sessões abertas.
2. Com uma sessão, usar automaticamente. Com múltiplas, pedir escolha.

## Coleta de dados

Executar em paralelo:
1. `project-get_data(sessionId)` — nome, área, datas, BDI.
2. `visus-get_planning(sessionId)` — todas as atividades com `custoTotal`, `custoGasto`, `dataInicio`, `dataFim`, `duracao`.
3. `visus-get_cost(sessionId, analit=false, columns=["indice","descricao","valorTotal","hierarquia"])` — orçamento para validar BAC.
4. `visus-get_special_days(sessionId)` — calendário para cálculo de dias úteis.

## Processamento EVM

**Data de referência:** data atual do sistema.

**BCWS — Valor Planejado:**
- Para atividades encerradas (dataFim ≤ hoje): BCWS += custoTotal (100% planejado)
- Para atividades em curso (dataInicio ≤ hoje < dataFim): BCWS += fração proporcional ao período decorrido × custoTotal

**BCWP — Valor Agregado:**
- Para cada atividade com custoGasto > 0: BCWP += custoGasto (proxy de avanço físico)

**ACWP — Custo Real:**
- ACWP = Σ custoGasto de todas as atividades

**Indicadores:**
- CPI = BCWP / ACWP  →  >1 ✅ abaixo do orçamento | =1 ✅ no orçamento | <1 ⚠️ estouro
- SPI = BCWP / BCWS  →  >1 ✅ adiantado | =1 ✅ no prazo | <1 ⚠️ atrasado
- CV = BCWP - ACWP  (variação de custo)
- SV = BCWP - BCWS  (variação de prazo em $)
- BAC = custo total orçado
- EAC = BAC / CPI   (estimativa de custo final)
- VAC = BAC - EAC   (variação esperada ao final)
- ETC = EAC - ACWP  (falta executar)

## Apresentação

```
AVANÇO FÍSICO-FINANCEIRO — [Nome da Obra]
Data de referência: [hoje] | BAC (Orçamento Total): R$ [valor]

CURVA DE AVANÇO
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
              Planejado (BCWS)  Realizado (ACWP)  Agregado (BCWP)
R$:           R$ [valor]       R$ [valor]        R$ [valor]
%:            [%]              [%]               [%]

INDICADORES EVM
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
CPI (Custo):     [valor]  →  [✅ Abaixo do orçamento / ⚠️ Estouro]
SPI (Prazo):     [valor]  →  [✅ Adiantado / ⚠️ Atrasado / ✅ No prazo]
CV (Variação $): R$ [valor]
SV (Variação $): R$ [valor]

PROJEÇÃO DE CONCLUSÃO
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Custo estimado final (EAC): R$ [valor]
Variação esperada (VAC):    R$ [valor] ([%])
Falta executar (ETC):       R$ [valor]

TOP 5 ATIVIDADES — Maior Desvio de Custo
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Atividade              | Planejado  | Executado  | Desvio    | CPI
[Descrição]            | R$ [valor] | R$ [valor] | R$ [valor]| [valor]
```

**Diagnóstico automático:**
- CPI < 0,9: "⚠️ Custo acelerado — tendência de estouro de R$ [|VAC|] ao final"
- SPI < 0,9: "⚠️ Cronograma atrasado — [N]% do valor planejado ainda não executado"
- ACWP = 0: "ℹ️ Nenhum custo executado registrado — use `lancar-custo-executado` para registrar o realizado"
- CPI > 1,1: "✅ Obra abaixo do orçamento — economia projetada de R$ [VAC]"
