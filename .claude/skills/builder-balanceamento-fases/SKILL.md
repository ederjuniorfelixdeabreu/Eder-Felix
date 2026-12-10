---
name: builder-balanceamento-fases
description: "Analisa e corrige o balanceamento de fases dos quadros elétricos do projeto aberto no AltoQi Builder pelo MCP: lê o quadro de cargas de cada quadro, calcula a carga por fase e o desequilíbrio percentual, aponta os circuitos que mais pesam e, com confirmação, reprocessa com balanceamento automático e compara antes e depois. GRAVA no projeto (reprocessamento). Use quando o usuário pedir \"balanceamento de fases\", \"as fases estão equilibradas?\", \"desequilíbrio do QD\", \"balanceia os quadros\", \"carga por fase\", \"fase sobrecarregada\" ou variações. Para auditoria completa da elétrica use builder-nbr5410-analise."
---

# Balanceamento de fases (Builder)

Diagnóstico de leitura + correção opcional via reprocessamento.

## Etapa 1 — Quadros

`builder-get_project_context` → pavimentos. `builder-search_electric_panels` (filtre por pavimento ou tipo se o usuário pedir). Considere só quadros trifásicos ou bifásicos; monofásicos não entram.

## Etapa 2 — Medir

Para cada quadro: `builder-get_panel_load_schedule` → circuitos com potência e fase(s) de ligação; `builder-get_panel_properties` → corrente e disjuntor geral.

Calcule:
- Carga por fase (W ou VA, na unidade que o Builder devolver). Circuitos bifásicos/trifásicos dividem a carga entre as fases a que estão ligados.
- Desequilíbrio = (fase mais carregada − fase menos carregada) ÷ fase mais carregada × 100.
- Referência: até 10% bom; 10–20% atenção; acima de 20% corrigir. Se o escritório tiver outro critério, use o dele e diga qual foi usado.

## Etapa 3 — Mostrar

Tabela: quadro | pavimento | carga A | B | C | desequilíbrio | situação. Para os quadros em atenção ou para corrigir, liste os 3 circuitos de maior carga na fase mais carregada e uma sugestão de remanejamento manual (qual circuito trocar de fase).

## Etapa 4 — Corrigir (opcional, altera o projeto)

Se o usuário quiser o balanceamento automático:
1. Recomende salvar uma cópia antes.
2. Peça confirmação explícita: `builder-execute_processing` na disciplina elétrica com a opção de balancear fases (pergunte se também deve dimensionar circuitos e salvar ao final).
3. A ferramenta só confirma a execução. Refaça a Etapa 2 e apresente o antes × depois por quadro.

Se o automático não resolver algum quadro, devolva a sugestão de remanejamento manual da Etapa 3 para o projetista aplicar no Builder.
