---
name: builder-quadro-de-cargas-exportar
description: "Exporta o quadro de cargas de cada quadro elétrico do projeto aberto no AltoQi Builder pelo MCP para uma planilha Excel no formato de prancha e entrega: circuitos, descrição, potências, fases, disjuntor, DR, seção do condutor e totais por fase, um quadro por aba. Só leitura. Use quando o usuário pedir \"quadro de cargas em Excel\", \"exporta os quadros\", \"tabela de cargas do QD para a prancha\", \"planilha dos circuitos\", \"manda o quadro de cargas para o cliente\" ou variações. Para analisar ou auditar os quadros use builder-nbr5410-analise; para equilibrar fases use builder-balanceamento-fases."
---

# Exportar quadro de cargas (Builder)

Entregável, sem interpretação. Só leitura.

## Como o MCP do Builder se comporta (release 2026-11)

- **Sessão primeiro.** Toda tool exige `sessionId`: chame `projects-list_sessions` antes de tudo. Se houver mais de uma sessão, pergunte qual projeto.
- **`builder-search_elements` exige os três filtros**: `application` (tipo de peça), `discipline` e `floor`. Não existe busca "geral": para cobrir um pavimento, itere pelos tipos de peça relevantes da disciplina. Não filtre peças de utilização por `network`, porque elas vêm com rede nula na busca e o filtro esconde tudo; a rede aparece em `builder-get_element_properties`.
- **A busca retorna só GUID, status e link de localização.** Grupo, classe, peça (diâmetro/bitola) e rede só vêm em `builder-get_element_properties`.
- **Pavimentos-tipo repetidos podem vir vazios.** Em edifícios com tipo replicado, os elementos costumam estar só no pavimento modelado. Se um pavimento vier vazio, diga isso em vez de concluir que não há peças.
- **Projeto sem processamento completo.** Se `builder-get_element_pressure` responder que há tubos não dimensionados, ou se condutos vierem com vazão 0 e 0 pontos de contribuição, o projeto precisa ser processado. Processar altera o projeto: só com confirmação do usuário (`builder-execute_processing`).
- **Sem quadros elétricos**, `builder-search_electric_panels` responde `success:false` com "Não foram encontrados quadros". Trate como "não há elétrica neste projeto", não como falha.


## Etapa 1 — Quadros

`builder-get_project_context`, depois `builder-search_electric_panels`. Pergunte se são todos os quadros ou alguns.

## Etapa 2 — Coletar

Para cada quadro:
1. `builder-get_panel_properties` → alimentação, tensão, disjuntor geral, demanda.
2. `builder-get_panel_load_schedule` → circuitos com descrição, potências, fases e proteção.
3. Se o quadro de cargas não trouxer seção do condutor ou DR, complete com `builder-get_circuit_properties` por circuito (avise o volume).

Reproduza os números do Builder, nas unidades dele.

## Etapa 3 — Montar a planilha

Leia a skill de planilhas (xlsx) do ambiente antes de gerar. Uma aba por quadro, com cabeçalho (nome, alimentação, tensão, disjuntor geral) e a tabela de circuitos na ordem do Builder. Totais por fase e total geral com fórmulas, não valores digitados. Aba final "Resumo" com todos os quadros, potência instalada e demanda.

Se alguma coluna não vier do Builder, deixe a coluna vazia e diga quais faltaram.
