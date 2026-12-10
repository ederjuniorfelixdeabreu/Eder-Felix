---
name: builder-conferir-premissas
description: "Confere as premissas de cálculo de cada disciplina do projeto aberto no AltoQi Builder pelo MCP (consumo per capita, população, temperaturas, pressões mínimas, fatores de demanda, quedas de tensão admissíveis, coeficientes) contra um padrão informado pelo usuário, como o padrão do escritório ou o caderno do cliente, e aponta o que diverge. Só leitura. Use quando o usuário pedir \"confere as premissas do projeto\", \"os parâmetros de cálculo estão no nosso padrão?\", \"qual consumo per capita foi usado?\", \"revisa as configurações de cálculo\", \"as premissas batem com o caderno do cliente?\" ou variações. Para auditar os RESULTADOS contra a norma use builder-nbr5410-analise, builder-nbr5626-analise ou builder-nbr8160-nbr17076-analise."
---

# Conferir premissas de cálculo (Builder)

As auditorias normativas olham o resultado. Esta olha a entrada. Só leitura.

## Como o MCP do Builder se comporta (release 2026-11)

- **Sessão primeiro.** Toda tool exige `sessionId`: chame `projects-list_sessions` antes de tudo. Se houver mais de uma sessão, pergunte qual projeto.
- **`builder-search_elements` exige os três filtros**: `application` (tipo de peça), `discipline` e `floor`. Não existe busca "geral": para cobrir um pavimento, itere pelos tipos de peça relevantes da disciplina. Não filtre peças de utilização por `network`, porque elas vêm com rede nula na busca e o filtro esconde tudo; a rede aparece em `builder-get_element_properties`.
- **A busca retorna só GUID, status e link de localização.** Grupo, classe, peça (diâmetro/bitola) e rede só vêm em `builder-get_element_properties`.
- **Pavimentos-tipo repetidos podem vir vazios.** Em edifícios com tipo replicado, os elementos costumam estar só no pavimento modelado. Se um pavimento vier vazio, diga isso em vez de concluir que não há peças.
- **Projeto sem processamento completo.** Se `builder-get_element_pressure` responder que há tubos não dimensionados, ou se condutos vierem com vazão 0 e 0 pontos de contribuição, o projeto precisa ser processado. Processar altera o projeto: só com confirmação do usuário (`builder-execute_processing`).
- **Sem quadros elétricos**, `builder-search_electric_panels` responde `success:false` com "Não foram encontrados quadros". Trate como "não há elétrica neste projeto", não como falha.


## Etapa 1 — Padrão de referência

Peça o padrão: arquivo anexado (caderno do cliente, padrão do escritório), texto colado ou valores ditos. Se não houver padrão, a skill entrega só a ficha de premissas para revisão humana, sem julgar.

## Etapa 2 — Coletar

`builder-get_project_context` → disciplinas modeladas. `builder-get_discipline_properties` para cada disciplina.

## Etapa 3 — Comparar

Tabela por disciplina: premissa, valor no projeto, valor do padrão, situação (igual, diverge, ausente no padrão, ausente no projeto). Para divergências, diga o efeito provável em uma frase (ex.: per capita maior aumenta reservatório e barrilete), sem afirmar que está errado: o padrão pode admitir exceção.

## Etapa 4 — Entregar

Resumo no chat com as divergências primeiro. Se o usuário quiser, a tabela completa em planilha. Não altere premissas: o MCP não grava premissas, e a decisão é do projetista.
