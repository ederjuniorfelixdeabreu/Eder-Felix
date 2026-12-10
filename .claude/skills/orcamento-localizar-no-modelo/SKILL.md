---
name: orcamento-localizar-no-modelo
description: "Localiza, destaca e enquadra no 3D do AltoQi Visus (Orçamento) os elementos BIM de uma frente da EAP ou atividade do planejamento, pelo MCP, junto com o custo e o período daquela frente. Use quando o usuário pedir \"mostra a frente de fundações no modelo\", \"destaca no 3D\", \"onde está a estrutura no modelo\", \"seleciona os elementos da atividade X\", \"enquadra o modelo\", \"prepara o modelo para apresentação\" ou variações."
---

# Localizar Frente no Modelo BIM

Localiza e destaca no Visus 3D os elementos BIM correspondentes a uma frente de trabalho, atividade do planejamento ou item da EAP.

## Pré-requisito

O Visus 3D deve estar aberto com pelo menos um modelo BIM carregado (`project-get_models` retorna modelos vinculados).

## Obter sessionId

Se não disponível: chamar `projects-list_sessions`.

## Etapa 1 — Identificar a frente solicitada

Chamar em paralelo:
1. `project-get_data(sessionId)` — dados da obra.
2. `project-get_models(sessionId)` — verificar se há modelos BIM carregados.
3. `visus-get_wbs(sessionId)` — hierarquia EAP para localizar a frente pelo nome.
4. `visus-get_planning(sessionId)` — atividades do planejamento para cruzamento.

Se nenhum modelo BIM estiver carregado:
> "ℹ️ Nenhum modelo BIM carregado no projeto. Vincule modelos IFC/BIM no Visus Desktop antes de usar esta skill."

**Busca da frente:**
- Buscar por substring na descrição da EAP (case-insensitive).
- Se encontrar múltiplos resultados, apresentar lista e pedir confirmação.
- Registrar o índice EAP e o nome exato da frente selecionada.

## Etapa 2 — Localizar objetos BIM

Chamar `bim3d-locate_objects(sessionId, query)` onde `query` é o nome/descrição da frente ou palavras-chave extraídas.

Estratégia de busca progressiva:
1. Primeira tentativa: usar o nome exato da frente.
2. Se sem resultados: usar palavras-chave (ex: "fundação" → ["estaca", "bloco", "sapata"]).
3. Se ainda sem resultados: sugerir ao usuário refinar o termo ou verificar se os elementos BIM têm nomenclatura diferente.

## Etapa 3 — Apresentar resultado

```
ELEMENTOS LOCALIZADOS — [Nome da Frente]
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Frente EAP: [índice] — [descrição]
Modelo BIM: [nome do modelo]
Elementos encontrados: [N] objetos destacados no Visus 3D

LOCALIZAÇÃO NO ORÇAMENTO
Custo desta frente: R$ [valor] ([%] do total)
Período: [dataInicio] → [dataFim]
```

Se localizado com sucesso: "✅ Elementos destacados no Visus 3D — verifique o modelo para visualizar a seleção."

Se não localizado: "⚠️ Nenhum elemento BIM encontrado para '[query]'. Verifique se a nomenclatura dos elementos no modelo corresponde às frentes da EAP."

## Dica de uso

Depois de destacar, enquadre a câmera nos elementos com `bim3d-frame_all` (ou no modelo inteiro, se o usuário pedir "mostra tudo").
