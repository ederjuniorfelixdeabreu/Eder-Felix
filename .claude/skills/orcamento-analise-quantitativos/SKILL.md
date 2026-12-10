---
name: orcamento-analise-quantitativos
description: "Analisa os quantitativos da obra aberta no AltoQi Visus (Orçamento) pelo MCP: quantidades orçadas por frente e serviço, coerência com os custos e índices como concreto e aço por m². Só leitura. Use quando o usuário pedir \"analisa os quantitativos\", \"quanto de concreto está previsto\", \"quanto de aço temos no orçamento\", \"quantidades por frente\", \"índice de concreto por m²\", \"revisão de quantitativos\" ou variações. Para as REGRAS que geram os quantitativos use orcamento-revisar-regras; para o panorama financeiro use orcamento-painel-financeiro."
---

# Análise de Quantitativos

Extrai e analisa os quantitativos completos da obra, agrupando por tipo de insumo, calculando índices por m² e verificando coerência com os custos orçados.

## Obter sessionId

Se não disponível no contexto:
1. Chamar `projects-list_sessions`.
2. Com uma sessão, usar automaticamente. Com múltiplas, pedir escolha.

## Modo de operação

**Modo 1 — Visão geral:** usuário quer entender todos os quantitativos.
**Modo 2 — Insumo específico:** usuário citou um material (ex: "quanto de concreto").
**Modo 3 — Frente específica:** usuário citou uma frente da EAP (ex: "quantitativos da fundação").

## Coleta de dados

Executar em paralelo:
1. `project-get_data(sessionId)` — área construída para cálculo de índices por m².
2. `visus-get_quantitative(sessionId)` — quantitativos detalhados.
3. `visus-get_cost(sessionId, analit=true, columns=["indice","descricao","unidade","quantidade","valorUnitario","valorTotal","hierarquia","eap"])` — orçamento analítico.
4. `visus-get_wbs(sessionId)` — hierarquia EAP para agrupamento por frente.

## Processamento

**Agrupamento por tipo de insumo:**
- Identificar composições por palavra-chave na descrição:
  - Concreto (m³): "concreto", "fck", "bombeado"
  - Aço (kg): "aço", "armadura", "ca-50", "ca-60", "tela soldada"
  - Forma (m²): "forma", "escoramento", "fôrma"
  - Alvenaria (m²): "alvenaria", "tijolo", "bloco"
  - Impermeabilização (m²): "impermeabilização", "manta"

**Índices por m² construído** (se areaConstruida disponível):
- Concreto/m²: total m³ / área → faixa típica: 0,15–0,30 m³/m²
- Aço/m²: total kg / área → faixa típica: 20–60 kg/m²
- Forma/m²: total m² de forma / área → faixa típica: 1,5–3,0 m²/m²

**Verificação de coerência:**
- Para cada composição: verificar se quantidade × valorUnitario ≈ valorTotal (tolerância 1%)
- Sinalizar discrepâncias como alertas.

## Apresentação

```
ANÁLISE DE QUANTITATIVOS — [Nome da Obra]
Área construída: [X] m² | Total de composições: [N]

MATERIAIS PRINCIPAIS — ÍNDICES POR M²
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Material        | Quantidade  | Unid | R$ Total   | Índice/m² | Faixa típica | Status
Concreto        | [valor]     | m³   | R$ [valor] | [Y] m³/m² | 0,15–0,30    | ✅/⚠️
Aço             | [valor]     | kg   | R$ [valor] | [Y] kg/m² | 20–60        | ✅/⚠️
Forma           | [valor]     | m²   | R$ [valor] | [Y] m²/m² | 1,5–3,0      | ✅/⚠️

TOP 10 COMPOSIÇÕES POR VALOR TOTAL
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Cód    | Descrição              | Qtde    | Unid | V. Unit.  | V. Total   | % Total
[cod]  | [descrição]            | [qtde]  | [un] | R$ [valor]| R$ [valor] | [%]

QUANTITATIVOS POR FRENTE EAP
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
[Frente 1] — R$ [valor] | [N] composições
  Concreto: [qtde] m³ | Aço: [qtde] kg | Forma: [qtde] m²
[Frente 2] — R$ [valor] | [N] composições
  ...

⚠️ ALERTAS DE COERÊNCIA
[Se houver]: "[Descrição]": qtde × unit ≠ total (diferença de R$ [Y])
```

Se nenhum quantitativo disponível via `visus-get_quantitative`, usar os campos `quantidade` e `valorUnitario` do orçamento analítico como proxy.
