---
name: visus-painel-financeiro
description: Gera um painel HTML com a análise financeira da obra aberta no AltoQi Visus pelo MCP — ficha da obra, custo total com e sem BDI, custo por m², orçamento por disciplina da EAP e curva ABC de materiais com classes A/B/C. Use quando o usuário pedir "painel financeiro da obra", "dashboard do orçamento", "resumo financeiro para apresentar ao cliente", "análise de custos com visualização", "me gera um relatório da obra", "mostra tudo sobre os custos em um painel" ou qualquer combinação de custo por disciplina, curva ABC e BDI num só visual. Para uma pergunta pontual (só o BDI, só o custo total, só a ABC), responda direto no chat sem gerar o painel.
metadata:
  version: "1.1"
---

# Painel financeiro da obra (Visus)

Gera um painel HTML autocontido com o resumo financeiro, o orçamento por disciplina e a curva ABC de materiais.

## Como o MCP do Visus se comporta (release 2026-11)

- **Sessão primeiro:** `projects-list_sessions` → `sessionId`. Mais de uma sessão → pergunte qual obra.
- **`bdi` vem como texto no formato brasileiro** (ex.: "27,87"): converta trocando a vírgula por ponto.
- **`wbsFilter` diferencia acentos:** prefira termos curtos ou sem acento e confira o resultado.
- **Para curva ABC, `costType: "material"` é o tipo confiável** em `visus-get_supplies`.

## FASE 1 — Coletar os dados

### 1.1 Obra e BDI
```
projects-list_sessions()                 → sessionId, nome do projeto
project-get_data(sessionId)              → name, client, address, city, state, type, builtArea, landArea, bdi
visus-get_bdi_report(sessionId)          → BDI geral, BDI calculado e fórmula, BDI diferenciado por tipo de custo
```

### 1.2 Disciplinas raiz da EAP
```
visus-get_wbs(sessionId, pageSize: 500)  → itens com hierarchy = 1 (disciplinas raiz): index e description
```

### 1.3 Custo por disciplina
Para cada disciplina raiz:
```
visus-get_cost(sessionId, wbsFilter: "<disciplina>", columns: ["index","description","totalValue"], pageSize: 500)
```
**Não some todas as linhas.** O orçamento devolve itens de vários níveis da EAP (disciplina, grupo, serviço), e o total de um grupo já inclui os filhos. Somar tudo conta o mesmo custo duas ou três vezes. Use o `totalValue` da própria linha da disciplina raiz (o `index` dela). Se essa linha não vier, some só os itens de último nível, os que não têm filhos pelo `index`.

Confira: a soma das disciplinas deve bater com o custo total da obra. Se divergir mais de 1%, avise antes de montar o painel.

### 1.4 Curva ABC de materiais
```
visus-get_supplies(sessionId, costType: "material", abc: true, pageSize: 500)
```
Traga **a lista completa** (pagine se precisar), não só os 10 primeiros. As classes dependem do acumulado sobre o total de materiais: com só 10 itens, o acumulado nunca chega a 70–90% e tudo cai na classe A. O painel mostra os 10 primeiros, mas a classificação usa a lista inteira.

## FASE 2 — Calcular

```
bdi_decimal   = bdi (texto) com "," → "." / 100
custo_total   = soma do totalValue das disciplinas raiz
custo_por_m2  = custo_total / builtArea

Por disciplina:  participacao_pct = total_disciplina / custo_total × 100

Curva ABC (sobre o total de materiais da lista completa):
  pct_individual = valor / total_materiais × 100
  pct_acumulada  = soma progressiva, em ordem decrescente de valor
  Classe A: até 70% acumulado · Classe B: de 70% a 90% · Classe C: acima de 90%
```

**Custo sem BDI:** `custo_total / (1 + bdi_decimal)` só vale se o BDI for único. Se `visus-get_bdi_report` mostrar BDI diferenciado por tipo de custo, não use essa conta: calcule por tipo, ou mostre "não aplicável (BDI diferenciado)".

## FASE 3 — Gerar o HTML

Arquivo HTML único e autocontido (sem dependências externas, exceto Google Fonts).

### Identidade visual
Use a identidade visual do escritório do usuário, se ele tiver uma. Se não, use a paleta do Visus:
```css
--visus-purple:    #A15FE3;  --visus-purple-02: #794AC7;  --visus-purple-04: #5A2B9D;
--visus-purple-07: #2B0B5A;  --visus-purple-08: #1F0543;  --visus-light-01:  #ECDFF9;
--visus-light-02:  #D9BFF4;  --white: #FFFFFF;  --bg: #F7F4FC;  --text-muted: #7A6A90;
```
Fontes: `DM Serif Display` (título da obra), `Inter` (corpo e dados), `Space Mono` (códigos e índices).

### Estrutura
- **Cabeçalho:** nome da obra · tipo · cidade/UF · cliente · área · BDI.
- **Barra lateral** com âncoras: Resumo · EAP · Curva ABC. Inclua "Composição" **só** se o usuário pediu a composição de um serviço específico (nesse caso, colete com `visus-get_cost` e `analit: true` para esse serviço).
- **Resumo:** cards com custo total (destaque), custo sem BDI, custo por m², BDI (fórmula em tooltip) e área construída.
- **EAP:** uma linha por disciplina, ordenadas por valor, com valor em R$, % e barra de progresso. Com mais de 15 disciplinas, agrupe as menores que 1% em "Outros".
- **Curva ABC:** tabela dos 10 maiores com posição, código, descrição, unidade, valor, % individual, % acumulada e classe (badge A/B/C). Abaixo, uma linha com quantos itens há em cada classe na lista completa.

### Comportamentos
- Barras animadas no carregamento (`@keyframes` de 0 até a largura real).
- Navegação por âncoras com rolagem suave; item ativo destacado.
- Valores em R$ no formato brasileiro (`R$ 583.712,29`).
- Responsivo: abaixo de 768 px, a barra lateral vira abas no topo.

Entregue o arquivo pelo mecanismo de apresentação de arquivos do ambiente e, no chat, resuma em 3 linhas: custo total, disciplina de maior peso e os 3 insumos classe A.
