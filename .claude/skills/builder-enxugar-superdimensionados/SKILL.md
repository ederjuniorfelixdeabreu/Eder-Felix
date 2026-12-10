---
name: builder-enxugar-superdimensionados
description: "Encontra condutos maiores que o necessário no projeto aberto no AltoQi Builder pelo MCP (tubulações e eletrodutos superdimensionados) e propõe reduzir cada um para a menor peça do cadastro que atende, para economizar material; aplica com confirmação e reprocessa para conferir. GRAVA no projeto. Use quando o usuário pedir \"tubos superdimensionados\", \"reduz os diâmetros que sobram\", \"otimiza a tubulação\", \"economia de material na hidráulica\", \"o que está maior que o necessário\", \"enxuga o projeto\" ou variações. Para elementos que FALHAM no dimensionamento (subdimensionados) use builder-corrigir-dimensionamento."
---

# Enxugar superdimensionados (Builder)

Corrige o excesso, não a falta. Grava.

## Como o MCP do Builder se comporta (release 2026-11)

- **Sessão primeiro.** Toda tool exige `sessionId`: chame `projects-list_sessions` antes de tudo. Se houver mais de uma sessão, pergunte qual projeto.
- **`builder-search_elements` exige os três filtros**: `application` (tipo de peça), `discipline` e `floor`. Não existe busca "geral": para cobrir um pavimento, itere pelos tipos de peça relevantes da disciplina. Não filtre peças de utilização por `network`, porque elas vêm com rede nula na busca e o filtro esconde tudo; a rede aparece em `builder-get_element_properties`.
- **A busca retorna só GUID, status e link de localização.** Grupo, classe, peça (diâmetro/bitola) e rede só vêm em `builder-get_element_properties`.
- **Pavimentos-tipo repetidos podem vir vazios.** Em edifícios com tipo replicado, os elementos costumam estar só no pavimento modelado. Se um pavimento vier vazio, diga isso em vez de concluir que não há peças.
- **Projeto sem processamento completo.** Se `builder-get_element_pressure` responder que há tubos não dimensionados, ou se condutos vierem com vazão 0 e 0 pontos de contribuição, o projeto precisa ser processado. Processar altera o projeto: só com confirmação do usuário (`builder-execute_processing`).
- **Sem quadros elétricos**, `builder-search_electric_panels` responde `success:false` com "Não foram encontrados quadros". Trate como "não há elétrica neste projeto", não como falha.


## Regras que valem sempre

1. **Só peças do cadastro** (`builder-get_available_part`).
2. **Confirmação antes de alterar** e cópia do projeto recomendada.
3. **Não reduza abaixo do mínimo de projeto.** Diâmetros mínimos por norma ou por critério do escritório (ex.: ramal de vaso sanitário DN 100, sub-ramal mínimo) prevalecem sobre o calculado. Pergunte ao usuário se há mínimos próprios.

## Etapa 1 — Escopo

`builder-get_project_context`. Disciplina e pavimento(s); se o usuário não disser, comece pelo pavimento com mais condutos.

## Etapa 2 — Achar

`builder-search_ducts_problematic(pavimento, disciplina)` → fique só com os marcados como superdimensionados. Para cada um, `builder-get_duct_sizing_report` → diâmetro calculado, mínimo, peça adotada e peça sugerida.

## Etapa 3 — Propor

A proposta é a peça sugerida pelo Builder, desde que esteja em `builder-get_available_part` e respeite os mínimos. Não reduza trechos isolados no meio de uma prumada ou rede se isso criar redução e ampliação seguidas: agrupe por trecho contínuo e proponha uma bitola única por trecho quando fizer sentido.

Tabela: elemento, pavimento, peça atual, diâmetro calculado, peça proposta, motivo. Total de trechos por bitola antes e depois.

## Etapa 4 — Aplicar e conferir (após "sim")

`builder-execute_replace_part` → `builder-execute_processing` → nova varredura do pavimento. Se algum trecho reduzido passar a falhar, volte à peça anterior na mesma sessão (com confirmação) e informe.
