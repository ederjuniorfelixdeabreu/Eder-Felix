---
name: visus-replanejamento
description: Altera a duração ou as datas de atividades do cronograma 4D da obra aberta no AltoQi Visus pelo MCP e mostra o impacto em cascata nas atividades dependentes e na data de conclusão — simulando ou aplicando o replanejamento. Use quando o usuário perguntar "a escavação atrasou 10 dias, o que muda?", "muda a duração da fundação para 15 dias e mostra o impacto", "se o baldrame começar dia 15/05, quando a obra termina?", "simula 2 semanas de atraso na estrutura", "replaneja o cronograma depois do atraso" ou qualquer variação de atraso, nova duração ou nova data com efeito no prazo.
metadata:
  version: "1.1"
---

# Replanejamento com cascata (Visus)

Altera atividades do cronograma 4D e mostra o efeito nas dependentes. **A alteração é real**: muda o projeto aberto. Por isso há confirmação antes de gravar e antes de salvar.

## Regra mais importante: duração preserva a cascata, data fixa quebra

- **Alterar a duração** mantém a atividade ligada às predecessoras, e o Visus recalcula as sucessoras. É o caminho para simular atraso.
- **Informar `startDate` ou `endDate`** desliga o cálculo automático daquela atividade em relação às predecessoras: ela passa a ter data fixa. As sucessoras continuam se movendo, mas se uma predecessora atrasar depois, essa atividade **não acompanha**.

Quando o usuário falar em atraso ("atrasou 10 dias"), traduza para **aumento de duração** da atividade atrasada. Só use data fixa quando ele pedir uma data explicitamente, e avise o efeito antes.

## Passo a passo

### 1. Sessão
`projects-list_sessions()` → `sessionId`. Confirme que o projeto tem planejamento 4D: se `visus-get_planning` não trouxer predecessoras, as datas não propagam. Diga isso e pare.

### 2. Retrato atual
```
visus-get_planning(sessionId, wbsFilter: "<fase citada>", pageSize: 50)
```
Anote o `index` exato da atividade e as datas e a duração atuais. Faça também a leitura completa (`pageSize: 200`, paginando) e **guarde a data de início e fim de todas as atividades**: é a base para o antes × depois e para desfazer.

- Edite sempre **atividades folha** (sem filhas). Alterar o nó pai não propaga para as filhas.
- O `index` deve ser copiado exatamente. Se der "not found", tente com e sem o ponto final (`"3.1."` ↔ `"3.1"`).

### 3. Confirmar antes de gravar
Mostre: atividade, valor atual → novo valor, e se a mudança é de duração (mantém vínculo) ou de data (fixa a atividade). Peça um "sim" explícito.

### 4. Aplicar
```
visus-update_planning(sessionId, activities: [{ index: "X.X.", duration: "N" }])
```
Para data, `startDate` ou `endDate` no formato `YYYY-MM-DD`, só após o aviso da seção acima.

### 5. Medir o impacto
`visus-get_planning(sessionId, pageSize: 200)`, paginando, e compare com o retrato do passo 2: atividades deslocadas, deslocamento em dias e a nova data de conclusão.

### 6. Salvar ou desfazer
A alteração vale para a sessão aberta; só fica permanente com `project-save`. Pergunte ao usuário:
- **Salvar:** `project-save(sessionId)`.
- **Era só simulação:** restaure os valores originais com `visus-update_planning` (a duração antiga, ou as datas antigas se a atividade já tinha data fixa) e confira com uma nova leitura que tudo voltou.

Nunca salve sem pedido explícito.

## Apresentação

```
Replanejamento — Escavação: 5 → 15 dias (+10 dias, vínculo com predecessoras mantido)

Atividades afetadas: 17

Atividade            | Antes       | Depois      | Δ
Escavação            | 06/04–12/04 | 06/04–26/04 | +10d
Fundação e pilares   | 12/04–26/04 | 26/04–08/05 | +10d
...

Nova conclusão: 19/07 (era 06/07)
Ainda não salvo — quer salvar ou desfazer?
```

Destaque as atividades que **não** se moveram mas deveriam (as que têm data fixa): são as que o usuário precisa revisar à mão.
