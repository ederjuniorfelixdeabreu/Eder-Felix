---
name: builder-auditoria-gas
description: "Audita a instalação de gás (GLP ou GN) modelada no projeto aberto no AltoQi Builder pelo MCP: rede e materiais, válvulas e registros, central ou abrigo de medidores, erros de dimensionamento e itens que dependem de documento (memória com consumo máximo, isométrico, liberação da concessionária), com base na NBR 15526. Só leitura. Use quando o usuário pedir \"audita o projeto de gás\", \"confere a rede de GLP\", \"central de gás\", \"gás natural\", \"NBR 15526\", \"a tubulação de gás está dimensionada?\" ou variações. Para água fria e quente use builder-nbr5626-analise."
---

# Auditoria de gás (Builder)

Só leitura.

## Como o MCP do Builder se comporta (release 2026-11)

- **Sessão primeiro.** Toda tool exige `sessionId`: chame `projects-list_sessions` antes de tudo. Se houver mais de uma sessão, pergunte qual projeto.
- **`builder-search_elements` exige os três filtros**: `application` (tipo de peça), `discipline` e `floor`. Não existe busca "geral": para cobrir um pavimento, itere pelos tipos de peça relevantes da disciplina. Não filtre peças de utilização por `network`, porque elas vêm com rede nula na busca e o filtro esconde tudo; a rede aparece em `builder-get_element_properties`.
- **A busca retorna só GUID, status e link de localização.** Grupo, classe, peça (diâmetro/bitola) e rede só vêm em `builder-get_element_properties`.
- **Pavimentos-tipo repetidos podem vir vazios.** Em edifícios com tipo replicado, os elementos costumam estar só no pavimento modelado. Se um pavimento vier vazio, diga isso em vez de concluir que não há peças.
- **Projeto sem processamento completo.** Se `builder-get_element_pressure` responder que há tubos não dimensionados, ou se condutos vierem com vazão 0 e 0 pontos de contribuição, o projeto precisa ser processado. Processar altera o projeto: só com confirmação do usuário (`builder-execute_processing`).
- **Sem quadros elétricos**, `builder-search_electric_panels` responde `success:false` com "Não foram encontrados quadros". Trate como "não há elétrica neste projeto", não como falha.


## Atenção na primeira execução

Confira em `builder-get_project_context` se a disciplina de gás está modelada e o nome dela. Se não estiver, diga isso e faça só a parte documental, se o usuário quiser.

## Etapa 1 — Referência

Tipo de gás (GLP ou GN), concessionária (para GN) e se há central de GLP. Norma de base: NBR 15526.

## Etapa 2 — Coletar

1. `builder-get_discipline_properties` → premissas (tipo de gás, pressão, perda admissível, potências dos aparelhos).
2. `builder-search_ducts_problematic` por pavimento → erros.
3. `builder-search_elements` por tipo de peça (tubos, registros, pontos de consumo, medidores, central) → `builder-get_element_properties`.
4. Quando houver relatório de dimensionamento do trecho mais longo, `builder-get_element_dimensioning`.

## Etapa 3 — Verificar

| Item | Fonte |
|---|---|
| Rede com material e diâmetro especificados | Builder |
| Erros de dimensionamento | Builder |
| Registros de corte por ponto e por unidade | Builder |
| Central ou abrigo de medidores modelado | Builder |
| Soma das potências e consumo máximo coerentes com as premissas | Builder e memória |
| Isométrico, detalhe de tubulação enterrada, ventilação dos ambientes | documento |
| Liberação da concessionária (GN) | documento |

## Etapa 4 — Entregar

Tabela por item com situação e evidência. O que o MCP não alcança fica "não verificável", nunca conforme.
