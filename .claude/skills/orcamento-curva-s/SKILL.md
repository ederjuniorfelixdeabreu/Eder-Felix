---
name: orcamento-curva-s
description: "Distribui o custo da obra aberta no AltoQi Visus (Orçamento) ao longo do tempo cruzando o planejamento 4D com o orçamento pelo MCP: curva S, desembolso por mês ou período e pico de gasto. Só leitura. Use quando o usuário pedir \"curva S\", \"custo no tempo\", \"fluxo de caixa da obra\", \"desembolso mensal\", \"quanto vou gastar em março\", \"quando é o pico de gasto\", \"custo por período\", \"4D financeiro\" ou variações. Para custo realizado contra planejado use orcamento-avanco-fisico-financeiro."
---

# Custo vs. Cronograma (Curva S)

Distribui o custo orçado ao longo do prazo da obra usando o planejamento 4D, identificando picos de desembolso, frentes paralelas e gerando a curva S financeira.

## Obter sessionId

Se não disponível no contexto:
1. Chamar `projects-list_sessions`.
2. Com uma sessão, usar automaticamente. Com múltiplas, pedir escolha.
3. Se indisponível, solicitar o ID diretamente.

## Coleta de dados

Executar em paralelo:
1. `project-get_data(sessionId)` — nome, área, datas gerais da obra.
2. `visus-get_planning(sessionId)` — todas as atividades com `custoTotal`, `dataInicio`, `dataFim`, `duracao`.
3. `visus-get_cost(sessionId, analit=false, columns=["indice","descricao","valorTotal","hierarquia"])` — custo total por item para validar e complementar o planejamento.
4. `visus-get_special_days(sessionId)` — feriados e dias não úteis do calendário (para ajuste da linha do tempo).

## Processamento

**Determinar o horizonte temporal:**
- Data de início = menor `dataInicio` entre todas as atividades.
- Data de término = maior `dataFim` entre todas as atividades.
- Duração total = diferença em dias corridos (e dias úteis descontando especiais).

**Distribuição mensal de custo:**
Para cada atividade com `custoTotal > 0`, `dataInicio` e `dataFim` válidos:
- Calcular a duração da atividade em dias.
- Distribuir o `custoTotal` proporcionalmente por dia (custo/dia = custoTotal ÷ duração).
- Para cada mês no horizonte, somar os custos diários das atividades ativas naquele mês.

**Curva S acumulada:**
- Para cada mês: custo acumulado = soma dos custos mensais até aquele mês.
- Percentual acumulado = custo acumulado ÷ custo total × 100.

**Identificar picos:**
- Mês(es) com custo mensal acima de 10% do custo total = "pico de desembolso".
- Identificar atividades responsáveis por cada pico.

**Atividades sem custo no planejamento:**
- Listar atividades com `custoTotal = 0` ou nulo mas que existem no orçamento (`visus-get_cost`).
- Sinalizar como "itens sem vinculação 4D".

## Apresentação

```
CUSTO VS. CRONOGRAMA — [Nome da Obra]
Período: [data início] → [data fim] ([N] meses | [N] dias úteis)
Custo Total Planejado: R$ [valor]

DISTRIBUIÇÃO MENSAL (Curva S)
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Mês/Ano      | R$ Mensal    | %     | R$ Acumulado | % Acum | Barra
[Mês 1]      | R$ [valor]   | [%]   | R$ [valor]   | [%]    | ████░░░░░░
[Mês 2]      | R$ [valor]   | [%]   | R$ [valor]   | [%]    | █████████░
...          |              |       |              |        |
⚠️ [Mês X]   | R$ [valor]   | [%]   | R$ [valor]   | [%]    | PICO

MARCOS FINANCEIROS
- 25% do custo acumulado: [data]
- 50% do custo acumulado: [data]
- 75% do custo acumulado: [data]

TOP 5 ATIVIDADES DE MAIOR CUSTO
[Índice] [Descrição]   | R$ Total   | Período         | % do Total
...

ALERTAS
⚠️ Pico de desembolso em [mês]: R$ [valor] ([%]) — causado por [atividades]
⚠️ [N] atividades sem custo vinculado no planejamento 4D
⚠️ [N] itens de custo sem atividade correspondente no 4D
```

Após o resumo, comentar:
- Perfil da curva (front-loaded, back-loaded, uniforme).
- Meses de maior pressão financeira e suas causas.
- Recomendação de negociação de prazos de pagamento com fornecedores nos meses de pico.

Se o usuário pedir o fluxo de caixa com custo executado (`custoGasto`), orientar a usar a skill `lancar-custo-executado` para registrar os avanços primeiro.
