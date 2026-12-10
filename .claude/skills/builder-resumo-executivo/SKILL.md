---
name: builder-resumo-executivo
description: "Resumo executivo de uma página do projeto de instalações aberto no AltoQi Builder pelo MCP, por disciplina: o que está modelado, quantidade de erros de dimensionamento, quadros e circuitos, premissas principais e um semáforo de situação, para apresentar ao cliente ou à coordenação. Só leitura. Use quando o usuário pedir \"resumo do projeto de instalações\", \"visão geral do Builder\", \"status do projeto elétrico e hidráulico\", \"one-pager das instalações\", \"como está o projeto para mostrar ao cliente?\" ou variações. Para a lista detalhada de erros use builder-mapa-de-erros; para auditoria normativa use as skills builder-nbr."
---

# Resumo executivo das instalações (Builder)

Uma página. Só leitura.

## Como o MCP do Builder se comporta (release 2026-11)

- **Sessão primeiro.** Toda tool exige `sessionId`: chame `projects-list_sessions` antes de tudo. Se houver mais de uma sessão, pergunte qual projeto.
- **`builder-search_elements` exige os três filtros**: `application` (tipo de peça), `discipline` e `floor`. Não existe busca "geral": para cobrir um pavimento, itere pelos tipos de peça relevantes da disciplina. Não filtre peças de utilização por `network`, porque elas vêm com rede nula na busca e o filtro esconde tudo; a rede aparece em `builder-get_element_properties`.
- **A busca retorna só GUID, status e link de localização.** Grupo, classe, peça (diâmetro/bitola) e rede só vêm em `builder-get_element_properties`.
- **Pavimentos-tipo repetidos podem vir vazios.** Em edifícios com tipo replicado, os elementos costumam estar só no pavimento modelado. Se um pavimento vier vazio, diga isso em vez de concluir que não há peças.
- **Projeto sem processamento completo.** Se `builder-get_element_pressure` responder que há tubos não dimensionados, ou se condutos vierem com vazão 0 e 0 pontos de contribuição, o projeto precisa ser processado. Processar altera o projeto: só com confirmação do usuário (`builder-execute_processing`).
- **Sem quadros elétricos**, `builder-search_electric_panels` responde `success:false` com "Não foram encontrados quadros". Trate como "não há elétrica neste projeto", não como falha.


## Etapa 1 — Contexto

`project-get_data` se disponível, e `builder-get_project_context` → disciplinas modeladas e pavimentos.

## Etapa 2 — Coletar por disciplina

- **Hidráulica, sanitário, pluvial, incêndio, gás:** `builder-search_ducts_problematic` por pavimento → contagem de erros por tipo (subdimensionado, superdimensionado, outros). `builder-get_discipline_properties` → duas ou três premissas principais.
- **Elétrica:** `builder-search_electric_panels` → número de quadros; `builder-search_electric_circuits` por quadro → número de circuitos; `builder-get_panel_properties` → demanda de cada quadro; `builder-search_ducts_problematic` → eletrodutos com erro.

Em projetos grandes, avise o volume de chamadas. Pavimento-tipo vazio não é erro (ver acima).

## Etapa 3 — Montar

Uma página (HTML ou documento, conforme o usuário):
1. Identificação e disciplinas modeladas.
2. Tabela por disciplina: elementos com erro, quadros e circuitos (elétrica), premissa-chave, semáforo.
3. Semáforo: verde sem erros; amarelo só superdimensionamento ou poucos erros localizados; vermelho com subdimensionamento ou projeto não processado.
4. Três pontos de atenção e o próximo passo sugerido (ex.: builder-corrigir-dimensionamento).

Indique claramente o que não pôde ser lido.
