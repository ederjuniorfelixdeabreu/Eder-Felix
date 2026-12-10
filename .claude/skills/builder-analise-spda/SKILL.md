---
name: builder-analise-spda
description: "Analisa o SPDA (Sistema de Proteção contra Descargas Atmosféricas) de um projeto contra a ABNT NBR 5419, partes 1 a 4: nível de proteção e análise de risco, captação, descidas, aterramento, equipotencialização e DPS, combinando os documentos do usuário com os dados do projeto aberto no AltoQi Builder pelo MCP (quadros e DPS, e elementos de SPDA quando modelados). Só leitura. Use quando o usuário pedir \"analisar SPDA\", \"verificar para-raios\", \"NBR 5419\", \"captores\", \"descidas\", \"aterramento do SPDA\", \"DPS nos quadros\", \"nível de proteção\", \"análise de risco de raios\", \"equipotencialização\" ou variações. Para a elétrica de baixa tensão use builder-nbr5410-analise."
---

# Análise de SPDA (NBR 5419)

Boa parte da análise é documental. O Builder complementa com quadros, DPS e, se modelado, o próprio SPDA. Só leitura.

## Como o MCP do Builder se comporta (release 2026-11)

- **Sessão primeiro.** Toda tool exige `sessionId`: chame `projects-list_sessions` antes de tudo. Se houver mais de uma sessão, pergunte qual projeto.
- **`builder-search_elements` exige os três filtros**: `application` (tipo de peça), `discipline` e `floor`. Não existe busca "geral": para cobrir um pavimento, itere pelos tipos de peça relevantes da disciplina. Não filtre peças de utilização por `network`, porque elas vêm com rede nula na busca e o filtro esconde tudo; a rede aparece em `builder-get_element_properties`.
- **A busca retorna só GUID, status e link de localização.** Grupo, classe, peça (diâmetro/bitola) e rede só vêm em `builder-get_element_properties`.
- **Pavimentos-tipo repetidos podem vir vazios.** Em edifícios com tipo replicado, os elementos costumam estar só no pavimento modelado. Se um pavimento vier vazio, diga isso em vez de concluir que não há peças.
- **Projeto sem processamento completo.** Se `builder-get_element_pressure` responder que há tubos não dimensionados, ou se condutos vierem com vazão 0 e 0 pontos de contribuição, o projeto precisa ser processado. Processar altera o projeto: só com confirmação do usuário (`builder-execute_processing`).
- **Sem quadros elétricos**, `builder-search_electric_panels` responde `success:false` com "Não foram encontrados quadros". Trate como "não há elétrica neste projeto", não como falha.


## Etapa 1 — Documentos

Peça o que existir: memorial do SPDA, planta de cobertura com captores, análise de risco (NBR 5419-2), especificação de materiais e de DPS. Diga quais faltam e o que fica sem verificar por isso.

## Etapa 2 — Dados do Builder

1. `builder-get_project_context` → se há disciplina de SPDA modelada.
2. Se houver: `builder-search_elements` com a disciplina de SPDA e os tipos de peça (captores, condutores, descidas, hastes, caixas de inspeção) por pavimento; `builder-get_element_properties` para material e seção.
3. Quadros: `builder-search_electric_panels` → `builder-get_panel_properties` e `builder-get_panel_load_schedule` para localizar DPS (classe, corrente, tensão) em cada quadro.

Se o SPDA não estiver modelado, a verificação de captação, descidas e aterramento fica só documental: diga isso.

## Etapa 3 — Verificar

Use `references/norma-nbr5419.md`:
1. Nível de proteção coerente com o uso e com a análise de risco.
2. Captação: método (esfera rolante, ângulo de proteção, malha), dimensões de malha e alturas conforme o nível.
3. Descidas: quantidade e espaçamento conforme o nível; uso de armaduras como descida natural (interface com o projeto estrutural: registre).
4. Aterramento: arranjo (anel, fundações) e materiais.
5. Equipotencialização: BEP e ligações.
6. DPS: presença no quadro de entrada e nos quadros que a análise de risco exigir, classe e coordenação.

## Etapa 4 — Entregar

Tabela por item: critério, situação (conforme, não conforme, não verificável), evidência (documento ou dado do Builder) e item da norma. Parecer curto no fim. Item sem evidência nunca é marcado como conforme.
