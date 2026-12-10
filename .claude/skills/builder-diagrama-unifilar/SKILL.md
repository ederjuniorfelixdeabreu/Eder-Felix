---
name: builder-diagrama-unifilar
description: "Desenha um diagrama unifilar esquemático de um quadro elétrico do projeto aberto no AltoQi Builder pelo MCP: alimentação, proteção geral, DR, barramento e cada circuito com disjuntor, seção do condutor, potência e fase, em HTML/SVG para revisão e conversa com o cliente. Só leitura; não substitui a prancha do Builder. Use quando o usuário pedir \"unifilar do QD\", \"diagrama unifilar\", \"desenha o quadro\", \"esquema do quadro de distribuição\", \"mostra o unifilar para o cliente\" ou variações. Para a tabela em Excel use builder-quadro-de-cargas-exportar."
---

# Diagrama unifilar esquemático (Builder)

Visual para revisão. Só leitura.

## Como o MCP do Builder se comporta (release 2026-11)

- **Sessão primeiro.** Toda tool exige `sessionId`: chame `projects-list_sessions` antes de tudo. Se houver mais de uma sessão, pergunte qual projeto.
- **`builder-search_elements` exige os três filtros**: `application` (tipo de peça), `discipline` e `floor`. Não existe busca "geral": para cobrir um pavimento, itere pelos tipos de peça relevantes da disciplina. Não filtre peças de utilização por `network`, porque elas vêm com rede nula na busca e o filtro esconde tudo; a rede aparece em `builder-get_element_properties`.
- **A busca retorna só GUID, status e link de localização.** Grupo, classe, peça (diâmetro/bitola) e rede só vêm em `builder-get_element_properties`.
- **Pavimentos-tipo repetidos podem vir vazios.** Em edifícios com tipo replicado, os elementos costumam estar só no pavimento modelado. Se um pavimento vier vazio, diga isso em vez de concluir que não há peças.
- **Projeto sem processamento completo.** Se `builder-get_element_pressure` responder que há tubos não dimensionados, ou se condutos vierem com vazão 0 e 0 pontos de contribuição, o projeto precisa ser processado. Processar altera o projeto: só com confirmação do usuário (`builder-execute_processing`).
- **Sem quadros elétricos**, `builder-search_electric_panels` responde `success:false` com "Não foram encontrados quadros". Trate como "não há elétrica neste projeto", não como falha.


## Etapa 1 — Quadro

`builder-search_electric_panels` → pergunte qual quadro (ou se quer um por quadro).

## Etapa 2 — Coletar

`builder-get_panel_properties` e `builder-get_panel_load_schedule`; para dados que faltarem por circuito (DR, seção, curva), `builder-get_circuit_properties`.

## Etapa 3 — Desenhar

HTML autocontido com SVG gerado a partir dos dados (sem bibliotecas externas):
- Topo: alimentação (origem, condutor, tensão) → disjuntor geral → DPS e DR geral, se houver.
- Barramento horizontal.
- Um ramo vertical por circuito: disjuntor (corrente e polos), DR se houver, seção do condutor, número e descrição do circuito, potência e fase(s).
- Circuitos agrupados por DR quando o quadro tiver DRs parciais.
- Rodapé: "Diagrama esquemático gerado a partir dos dados do Builder. Não substitui a prancha do projeto."

Texto escuro sobre fundo claro, legível impresso. Com mais de 24 circuitos, quebre em duas linhas de ramos.

Campo que não veio do Builder fica em branco, nunca preenchido por suposição. Liste no fim o que faltou.
