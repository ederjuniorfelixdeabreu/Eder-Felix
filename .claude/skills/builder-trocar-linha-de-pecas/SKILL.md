---
name: builder-trocar-linha-de-pecas
description: "Troca em lote a linha ou o material das peças de um sistema do projeto aberto no AltoQi Builder pelo MCP (ex.: água quente de PVC para CPVC ou PPR num pavimento; eletroduto rígido para flexível), usando só peças do cadastro, e reprocessa para conferir se o dimensionamento continua atendendo. GRAVA no projeto, com confirmação. Use quando o usuário pedir \"troca o material da água quente\", \"muda a tubulação para PPR\", \"substitui a linha de tubos\", \"troca todos os eletrodutos do pavimento\", \"padroniza o fabricante\", \"usa outra linha de conexões\" ou variações de troca por DECISÃO de projeto. Para trocar peças por causa de erro de dimensionamento use builder-corrigir-dimensionamento."
---

# Trocar linha de peças (Builder)

Troca por decisão de projeto (material, linha, fabricante), não por erro. Grava.

## Como o MCP do Builder se comporta (release 2026-11)

- **Sessão primeiro.** Toda tool exige `sessionId`: chame `projects-list_sessions` antes de tudo. Se houver mais de uma sessão, pergunte qual projeto.
- **`builder-search_elements` exige os três filtros**: `application` (tipo de peça), `discipline` e `floor`. Não existe busca "geral": para cobrir um pavimento, itere pelos tipos de peça relevantes da disciplina. Não filtre peças de utilização por `network`, porque elas vêm com rede nula na busca e o filtro esconde tudo; a rede aparece em `builder-get_element_properties`.
- **A busca retorna só GUID, status e link de localização.** Grupo, classe, peça (diâmetro/bitola) e rede só vêm em `builder-get_element_properties`.
- **Pavimentos-tipo repetidos podem vir vazios.** Em edifícios com tipo replicado, os elementos costumam estar só no pavimento modelado. Se um pavimento vier vazio, diga isso em vez de concluir que não há peças.
- **Projeto sem processamento completo.** Se `builder-get_element_pressure` responder que há tubos não dimensionados, ou se condutos vierem com vazão 0 e 0 pontos de contribuição, o projeto precisa ser processado. Processar altera o projeto: só com confirmação do usuário (`builder-execute_processing`).
- **Sem quadros elétricos**, `builder-search_electric_panels` responde `success:false` com "Não foram encontrados quadros". Trate como "não há elétrica neste projeto", não como falha.


## Regras que valem sempre

1. **Só peças do cadastro.** A peça nova sempre vem de `builder-get_available_part` para o grupo e a classe do elemento.
2. **Confirmação antes de alterar.** Mostre a tabela de trocas e peça um "sim" explícito. Recomende salvar uma cópia do projeto antes.
3. **Um lote por vez:** uma disciplina, um sistema e um pavimento por ciclo.

## Etapa 1 — Escopo

`builder-get_project_context` → disciplinas e pavimentos. Confirme: disciplina, sistema ou rede (ex.: água quente), pavimento(s), linha atual e linha desejada.

## Etapa 2 — Levantar as peças atuais

1. `builder-search_elements` com a disciplina, o pavimento e cada tipo de peça do sistema (tubos, conexões, registros).
2. `builder-get_element_properties` em cada GUID → grupo, classe, peça e rede. Fique só com as da rede e da linha atual. Avise o volume de chamadas antes de começar.

## Etapa 3 — Montar a correspondência

1. `builder-get_available_part` para um elemento de cada grupo e classe → peças disponíveis na linha nova.
2. Faça a correspondência por bitola equivalente. Diâmetros nominais de materiais diferentes não são iguais: compare o diâmetro interno com `builder-get_part_calculation_data` e escolha a menor peça da linha nova com diâmetro interno igual ou maior que o da atual.
3. Se uma peça não tiver equivalente no cadastro (comum em conexões e registros), liste e não troque.

Tabela antes de alterar: tipo de peça, quantidade, peça atual, peça nova, diâmetro interno atual e novo, observação.

## Etapa 4 — Aplicar e conferir (após "sim")

1. `builder-execute_replace_part` por grupo de peças.
2. `builder-execute_processing` da disciplina.
3. `builder-search_ducts_problematic` no pavimento: compare com antes. Se surgirem erros novos, liste e sugira builder-corrigir-dimensionamento.

Feche com o que foi trocado, o que ficou sem equivalente e o resultado do reprocessamento.
