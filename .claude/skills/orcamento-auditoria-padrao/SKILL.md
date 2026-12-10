---
name: orcamento-auditoria-padrao
description: "Audita se o orçamento da obra aberta no AltoQi Visus (Orçamento) atende ao padrão interno do escritório, informado pelo usuário: BDI, estrutura da EAP, tabelas de preço, indicadores de custo, entregáveis obrigatórios e vedações. Só leitura. Use quando o gestor pedir \"audita o orçamento\", \"esse orçamento está no nosso padrão?\", \"o orçamentista seguiu as regras do escritório?\", \"pode ser entregue ao cliente?\", \"revisão do orçamento antes de enviar\" ou variações. Para auditar as regras de quantificação use orcamento-revisar-regras."
---

# Skill: auditoria-orcamento

## Propósito

Auditar um orçamento de obra aberto no Visus contra os padrões internos de qualidade do escritório, gerando um relatório de triagem (✅ / ❌ / ⚠️) por regra — para que gestores e coordenadores saibam se os colaboradores estão entregando dentro dos padrões da empresa antes de enviar ao cliente.

Esta skill vai além de uma análise financeira: ela aplica as **regras internas do escritório**, que ficam configuradas no arquivo `skills/auditoria-orcamento/references/padrao-qualidade.md`. O gestor pode editar esse arquivo para personalizar todos os critérios.

---

## Quando Usar

- Antes de qualquer entrega de orçamento ao cliente
- Em auditorias periódicas de qualidade do escritório
- Quando o gestor quer verificar se o colaborador seguiu os critérios internos
- Para onboarding de novos orçamentistas — verificar se estão aplicando o padrão
- Quando há dúvida sobre BDI, estrutura de EAP, ou indicadores de custo fora do esperado

---

## Fluxo de Execução

### Etapa 1 — Carregar o Padrão de Qualidade do Escritório

Ler o arquivo `skills/auditoria-orcamento/references/padrao-qualidade.md` (Read tool).

Extrair todas as regras organizadas por categoria:
- **BDI** — Regras sobre faixa de BDI, BDI diferenciado, componentes declarados
- **EAP** — Estrutura hierárquica, frentes obrigatórias, itens sem classificação
- **TC** — Tabelas e composições (SINAPI/SICRO, encargos sociais, itens zerados)
- **IN** — Indicadores de custo (custo/m², peso de mão de obra, peso de materiais)
- **EO** — Entregáveis obrigatórios (dados do projeto, modelos BIM, cronograma)
- **VE** — Vedações do escritório (verbas genéricas, BDI sobre equipamentos, etc.)
- **QT** — Qualidade dos quantitativos (itens sem quantidade, unidades inconsistentes)

### Etapa 2 — Identificar a Obra e Obter sessionId

Se o sessionId não estiver disponível no contexto:
1. Chamar `projects-list_sessions` para listar sessões abertas no desktop.
2. Se houver apenas uma sessão, usar automaticamente.
3. Se houver múltiplas, apresentar a lista e pedir escolha.
4. Se não disponível, pedir ao usuário o nome ou ID da obra.

### Etapa 3 — Coletar Dados do Orçamento via Visus

Executar **em paralelo** (primeira rodada):

1. `project-get_data(sessionId)` → nome da obra, cliente, área construída, BDI geral, CUB configurado, cidade/estado — alimenta: EO-01, EO-02, IN-01, IN-02
2. `visus-get_bdi_report(sessionId)` → BDI geral, BDI diferenciado por tipo, componentes — alimenta: BDI-01, BDI-02, BDI-03, BDI-04, VE-03
3. `visus-get_wbs(sessionId)` → estrutura completa da EAP, níveis hierárquicos — alimenta: EAP-01, EAP-02, EAP-03, EAP-04
4. `project-get_models(sessionId)` → modelos BIM vinculados — alimenta: EO-04
5. `visus-get_planning(sessionId)` → cronograma vinculado, datas, atividades — alimenta: EO-03

Segunda rodada (com resultado de `visus-get_columns`):

6. `visus-get_columns(sessionId)` → lista todas as colunas disponíveis
7. `visus-get_cost(sessionId, analit=false, columns=["indice","descricao","unidade","quantidade","valorUnitario","valorTotal","bdi","tabela","codigo","hierarquia","eap"])` → orçamento sintético completo — alimenta: TC-01, TC-02, TC-03, TC-04, IN-03, IN-04, IN-05, VE-01, VE-02, QT-01, QT-02, QT-03

Se disponível e necessário:
8. `visus-get_quantitative(sessionId)` → quantitativos — alimenta: QT-01, QT-02

### Etapa 4 — Aplicar Cada Regra do Padrão de Qualidade

Para cada regra, determinar o status:

| Status | Critério |
|--------|----------|
| ✅ CONFORME | Dado coletado atende à regra do escritório |
| ❌ NÃO CONFORME | Dado viola a regra — deve bloquear entrega ao cliente |
| ⚠️ ATENÇÃO | Dado está na zona de alerta, ou regra requer verificação manual |
| ➖ NÃO APLICÁVEL | Tipologia ou configuração do projeto não se enquadra na regra |

**Regras de verificação manual** (EO-05, VE-04, VE-05): classificar como ⚠️ VERIFICAR MANUALMENTE com orientação ao gestor.

**Cálculos necessários durante a análise:**

Para indicadores de custo (categoria IN):
- Custo direto total = soma de valorTotal de todos os itens
- Custo por m² = custo direto total ÷ areaConstruida (se disponível)
- % mão de obra = soma de itens com tabela "MO" ou tipo mão de obra ÷ custo direto total
- % materiais = soma de itens com tabela "MAT" ou tipo material ÷ custo direto total
- % serviços preliminares = soma de itens do nível 1 da EAP identificado como "preliminares" ÷ custo direto total

Para análise de EAP:
- Contar níveis hierárquicos distintos (campo `hierarquia`)
- Identificar itens com `hierarquia` nula ou vazia (itens sem classificação)
- Verificar presença de frentes obrigatórias (comparar com lista no padrao-qualidade.md)

Para análise de tabelas:
- Agrupar itens por campo `tabela` (SINAPI, SICRO, Própria, etc.)
- Calcular % de itens com tabela reconhecida sobre o total
- Identificar itens com valorUnitario = 0 ou muito baixo (< R$ 0,01)
- Identificar itens com quantidade = 0

Para análise de BDI:
- Extrair BDI geral do relatório BDI
- Verificar se está dentro da faixa do escritório (padrao-qualidade.md)
- Verificar se componentes (administração central, lucro, impostos, risco) estão declarados
- Verificar BDI diferenciado para equipamentos (se aplicável)

Para vedações (categoria VE):
- Calcular % de itens identificados como "verba" no nome sobre custo total
- Verificar se BDI de equipamentos é diferente (menor) do BDI de mão de obra
- Verificar se há itens duplicados (mesmo código aparece mais de uma vez)

### Etapa 5 — Gerar Relatório de Triagem

```
╔══════════════════════════════════════════════════════════════╗
║       AUDITORIA DE QUALIDADE DE ORÇAMENTO                   ║
║       [NOME DA OBRA]                                         ║
╚══════════════════════════════════════════════════════════════╝
Data: [DATA]     Auditor: Claude     Responsável: [USUÁRIO]
Cliente: [CLIENTE]     Área: [M²] m²     Custo total: R$ [VALOR]

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
RESUMO EXECUTIVO
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Regras verificadas: [N]
✅ Conformes:      [N]   ❌ Não conformes: [N]
⚠️  Atenção:        [N]   ➖ N/A:           [N]

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
BLOQUEIOS DE ENTREGA ❌  (devem ser corrigidos antes de enviar)
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
[ID]  [Regra]
      Encontrado: [valor]   Exigido: [critério do escritório]
      Ação corretiva: [orientação objetiva]

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
PONTOS DE ATENÇÃO ⚠️  (revisar antes de enviar)
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
[ID]  [Regra]  →  [orientação para o gestor]

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
DETALHAMENTO POR CATEGORIA
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

[ BDI — Benefícios e Despesas Indiretas ]
BDI-01  Faixa do BDI geral ........... [status]  BDI encontrado: [X]%
BDI-02  BDI diferenciado equipamentos . [status]  [detalhe]
BDI-03  Componentes declarados ........ [status]  [detalhe]
BDI-04  BDI sobre materiais ........... [status]  [detalhe]

[ EAP — Estrutura do Orçamento ]
EAP-01  Hierarquia mínima ............. [status]  [N] níveis encontrados
EAP-02  Frentes obrigatórias .......... [status]  [lista de conformes/faltantes]
EAP-03  Itens sem classificação ....... [status]  [N] itens ([%])
EAP-04  Nível de detalhamento ......... [status]  [N] itens totais

[ TC — Tabelas e Composições ]
TC-01  Tabelas reconhecidas ........... [status]  [%] dos itens com SINAPI/SICRO
TC-02  Itens com preço zerado ......... [status]  [N] itens encontrados
TC-03  Encargos sociais ............... [status]  [detalhe]
TC-04  Composições analíticas ......... [status]  [detalhe]

[ IN — Indicadores de Custo ]
IN-01  Custo por m² ................... [status]  R$ [valor]/m² (ref: R$ [min]–R$ [max]/m²)
IN-02  Peso da mão de obra ............ [status]  [%] (ref: [min]%–[max]%)
IN-03  Peso dos materiais ............. [status]  [%] (ref: [min]%–[max]%)
IN-04  Peso dos serviços preliminares . [status]  [%] (ref: [min]%–[max]%)
IN-05  Peso dos serviços de instalações [status]  [%] (ref: [min]%–[max]%)

[ EO — Entregáveis Obrigatórios ]
EO-01  Dados do projeto preenchidos ... [status]  [detalhe de campos faltantes]
EO-02  Área construída informada ...... [status]  [m²]
EO-03  Cronograma vinculado ........... [status]  [detalhe]
EO-04  Modelo BIM vinculado ........... [status]  [detalhe]
EO-05  Memória de cálculo ............. ⚠️ VERIFICAR MANUALMENTE

[ VE — Vedações do Escritório ]
VE-01  Verbas genéricas ............... [status]  [N] itens = [%] do total
VE-02  Itens duplicados ............... [status]  [N] duplicatas encontradas
VE-03  BDI sobre equipamentos ......... [status]  [detalhe]
VE-04  Reajuste embutido .............. ⚠️ VERIFICAR MANUALMENTE
VE-05  Cotações de insumos críticos ... ⚠️ VERIFICAR MANUALMENTE

[ QT — Qualidade dos Quantitativos ]
QT-01  Itens sem quantidade ........... [status]  [N] itens com quantidade = 0
QT-02  Unidades inconsistentes ........ [status]  [detalhe]
QT-03  Completude do orçamento ........ [status]  [N] itens totais

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
PARECER FINAL
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
[✅ APROVADO PARA ENTREGA — orçamento atende ao padrão do escritório]
  OU
[❌ BLOQUEADO — [N] não conformidades devem ser corrigidas antes da entrega]
  → [lista compacta das pendências]
  OU
[⚠️ APROVADO COM RESSALVAS — [N] pontos de atenção registrados]
```

### Etapa 6 — Relatório Word (Opcional)

Se o usuário solicitar ("gera o Word", "exporta o relatório"), invocar a skill `docx` para produzir um arquivo `.docx` com o relatório completo, adequado para anexar ao processo interno da obra.

---

## Separação de Responsabilidades

| Claude verifica automaticamente | Gestor verifica manualmente |
|--------------------------------|------------------------------|
| Faixa de BDI (valor numérico) | Memória de cálculo de quantitativos |
| Hierarquia e níveis da EAP | Cotações de insumos críticos |
| % de itens com tabela reconhecida | Reajuste embutido no preço unitário |
| Itens zerados ou sem quantidade | Consistência de projetos complementares |
| Indicadores de custo por m² | Aprovação técnica pelo responsável |
| Presença de modelos BIM e cronograma | Assinatura e ART/RRT do responsável |
| Verbas genéricas e itens duplicados | Alinhamento com escopo contratual |

---

## Notas ao Gestor

- Este relatório audita o orçamento **no estado atual da obra aberta no Visus**
- Regras marcadas ⚠️ exigem julgamento humano — o Claude orienta, não decide
- Para personalizar os critérios do escritório, editar `skills/auditoria-orcamento/references/padrao-qualidade.md`
- Regras com "Aplicabilidade" restrita são automaticamente marcadas ➖ quando a tipologia não se enquadra
- O parecer "APROVADO" não substitui a revisão técnica do gestor responsável
