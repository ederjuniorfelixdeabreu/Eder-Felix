---
name: builder-memorial-calculo
description: "Monta o MEMORIAL DE CÁLCULO de um sistema ou trecho do projeto aberto no AltoQi Builder pelo MCP (barrilete, coluna de água fria, ramal de um pavimento, alimentador, quadro e seus circuitos), reproduzindo os números do relatório de dimensionamento e, na hidráulica, a planilha de pressão das conexões. Só leitura. Use quando o usuário pedir \"memorial de cálculo do barrilete\", \"memória de cálculo da água fria\", \"relatório de cálculo do alimentador\", \"justificativa de cálculo para aprovação\", \"planilha de pressão até o chuveiro do último andar\" ou variações de documento de CÁLCULO. Para memorial DESCRITIVO use builder-memorial-descritivo; para auditoria normativa use builder-nbr5410-analise, builder-nbr5626-analise ou builder-nbr8160-nbr17076-analise."
---

# Memorial de cálculo (Builder)

Documento técnico que mostra **como** cada elemento foi dimensionado, com os números do próprio Builder. Só leitura.

## Etapa 1 — Escopo

`builder-get_project_context` → pavimentos e disciplinas. Pergunte o que falta:
- Disciplina e sistema (ex.: água fria / barrilete; elétrica / alimentador do QD-04).
- Abrangência: um elemento, um pavimento, um sistema inteiro.
- Destino: aprovação em órgão, entrega ao cliente ou uso interno (muda o nível de detalhe).

`builder-get_discipline_properties` → premissas de cálculo (consumo per capita, temperaturas, taxas, fatores). Elas abrem o memorial.

## Etapa 2 — Coletar

- Hidráulica: `builder-search_elements` (disciplina, pavimento, tipo de peça) → para cada elemento relevante, `builder-get_element_dimensioning`. Para pontos críticos (peça mais desfavorável, último pavimento), `builder-get_element_pressure` na conexão.
- Elétrica: `builder-search_electric_panels` → `builder-get_panel_properties` e `builder-get_panel_load_schedule`; circuitos com `builder-search_electric_circuits` + `builder-get_circuit_properties`; condutos com `builder-get_duct_sizing_report`.
- Reproduza os números como o Builder devolve. Não recalcule nem arredonde de outro jeito.

Se algum elemento estiver com erro de dimensionamento, não o omita: registre-o numa seção "Pendências de cálculo" e sugira a skill builder-corrigir-dimensionamento.

## Etapa 3 — Estrutura do memorial

1. Identificação do projeto e do sistema.
2. Normas e premissas adotadas (da Etapa 1).
3. Método de cálculo, em prosa curta (ex.: pesos relativos, vazão provável, perda de carga por Fair-Whipple-Hsiao, conforme o Builder indicar).
4. Tabelas de dimensionamento por trecho/elemento.
5. Verificação do ponto mais desfavorável (pressão disponível × mínima; queda de tensão acumulada).
6. Pendências de cálculo.
7. Responsável técnico (em branco para o usuário preencher).

Formato: documento (Claude Doc quando disponível; Word se pedirem). Use o padrão visual do escritório do usuário; se ele não informar, use um layout técnico neutro.
