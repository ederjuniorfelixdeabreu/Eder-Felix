---
name: builder-quantitativo-pecas
description: Levanta o quantitativo de peças e componentes modelados no AltoQi Builder pelo MCP — tubos, conexões, registros, peças de utilização, eletrodutos, quadros, disjuntores, reservatórios — agrupado por disciplina, pavimento e tipo de peça, com comprimentos quando o elemento informar. Use quando o usuário pedir "lista de materiais do Builder", "quantitativo de peças", "quantas conexões de 25 mm", "quantos pontos de utilização", "levantamento de material elétrico/hidráulico", "quantos quadros e disjuntores" ou variações de contar o que está modelado. Para quantitativos e orçamento no Visus use as skills visus-custos; esta skill fica só no Builder.
---

# Quantitativo de peças (Builder)

Contagem do que está modelado, direto do Builder. Só leitura.


## Como o MCP do Builder se comporta (release 2026-11)

- **Sessão primeiro.** Toda tool exige `sessionId`: chame `projects-list_sessions` antes de tudo. Se houver mais de uma sessão, pergunte qual projeto.
- **`builder-search_elements` exige os três filtros**: `application` (tipo de peça), `discipline` e `floor`. Não existe busca "geral": para cobrir um pavimento, itere pelos tipos de peça relevantes da disciplina. Não filtre peças de utilização por `network`, porque elas vêm com rede nula na busca e o filtro esconde tudo; a rede aparece em `builder-get_element_properties`.
- **A busca retorna só GUID, status e link de localização.** Grupo, classe, peça (diâmetro/bitola) e rede só vêm em `builder-get_element_properties`.
- **Pavimentos-tipo repetidos podem vir vazios.** Em edifícios com tipo replicado, os elementos costumam estar só no pavimento modelado. Se um pavimento vier vazio, diga isso em vez de concluir que não há peças.
- **Projeto sem processamento completo.** Se `builder-get_element_pressure` responder que há tubos não dimensionados, ou se condutos vierem com vazão 0 e 0 pontos de contribuição, o projeto precisa ser processado. Processar altera o projeto: só com confirmação do usuário (`builder-execute_processing`).
- **Sem quadros elétricos**, `builder-search_electric_panels` responde `success:false` com "Não foram encontrados quadros". Trate como "não há elétrica neste projeto", não como falha.

## Etapa 1 — Escopo

`builder-get_project_context` → disciplinas e pavimentos. Pergunte o recorte: disciplina(s), pavimento(s), tipos de peça, e se é para compra (precisa de comprimento e diâmetro) ou para conferência (basta contagem).

## Etapa 2 — Coletar

- `builder-search_elements` por disciplina e pavimento, filtrando por tipo de peça quando o usuário especificar.
- A busca devolve só GUIDs. Especificação (grupo, classe e peça) vem de `builder-get_element_properties`, uma chamada por elemento. Em pavimentos com dezenas de peças, avise o volume de chamadas antes de começar.
- Quando precisar de diâmetro, material, potência ou comprimento, `builder-get_element_properties` no elemento. Em listas grandes, agrupe primeiro por tipo de peça e abra as propriedades por amostragem só se o tipo não trouxer o dado; diga quando um total for estimado por amostragem.
- Elétrica: quadros via `builder-search_electric_panels`; disjuntores e cabos por circuito via `builder-search_electric_circuits` + `builder-get_circuit_properties`.

## Etapa 3 — Consolidar

Tabela: disciplina | pavimento | tipo de peça | especificação (diâmetro/bitola/material) | unidade | quantidade.

- Tubos e eletrodutos: soma de comprimento em metros, quando disponível.
- Peças e conexões: unidades.
- Totais por disciplina e geral.
- Não aplique perdas nem margens, a menos que o usuário peça e informe o percentual.

## Etapa 4 — Entregar

Lista curta → tabela no chat. Lista longa ou para compra → planilha (.xlsx) com uma aba por disciplina e uma de resumo.

Avise que o quantitativo reflete o modelo: o que não foi lançado no Builder não aparece.
