---
name: builder-auditoria-incendio
description: "Audita a prevenção e o combate a incêndio modelados no projeto aberto no AltoQi Builder pelo MCP: tubulações e prumadas, reserva técnica de incêndio, hidrantes e mangotinhos, erros de dimensionamento e itens que dependem de documento (memorial, instruções técnicas do Corpo de Bombeiros do estado, rotas de fuga, iluminação de emergência, alarme). Só leitura. Use quando o usuário pedir \"audita o PCI\", \"confere o projeto de incêndio\", \"hidrantes\", \"reserva técnica de incêndio\", \"RTI\", \"PPCI\", \"o projeto passa no Corpo de Bombeiros?\" ou variações. Para elétrica use builder-nbr5410-analise; para água fria e quente use builder-nbr5626-analise."
---

# Auditoria de incêndio (Builder)

Só leitura.

## Como o MCP do Builder se comporta (release 2026-11)

- **Sessão primeiro.** Toda tool exige `sessionId`: chame `projects-list_sessions` antes de tudo. Se houver mais de uma sessão, pergunte qual projeto.
- **`builder-search_elements` exige os três filtros**: `application` (tipo de peça), `discipline` e `floor`. Não existe busca "geral": para cobrir um pavimento, itere pelos tipos de peça relevantes da disciplina. Não filtre peças de utilização por `network`, porque elas vêm com rede nula na busca e o filtro esconde tudo; a rede aparece em `builder-get_element_properties`.
- **A busca retorna só GUID, status e link de localização.** Grupo, classe, peça (diâmetro/bitola) e rede só vêm em `builder-get_element_properties`.
- **Pavimentos-tipo repetidos podem vir vazios.** Em edifícios com tipo replicado, os elementos costumam estar só no pavimento modelado. Se um pavimento vier vazio, diga isso em vez de concluir que não há peças.
- **Projeto sem processamento completo.** Se `builder-get_element_pressure` responder que há tubos não dimensionados, ou se condutos vierem com vazão 0 e 0 pontos de contribuição, o projeto precisa ser processado. Processar altera o projeto: só com confirmação do usuário (`builder-execute_processing`).
- **Sem quadros elétricos**, `builder-search_electric_panels` responde `success:false` com "Não foram encontrados quadros". Trate como "não há elétrica neste projeto", não como falha.


## Atenção na primeira execução

Confira em `builder-get_project_context` se a disciplina de incêndio está modelada e com que nome ela aparece. Se não estiver, diga que o projeto não tem incêndio no Builder e faça só a parte documental, se o usuário quiser.

## Etapa 1 — Referência

Pergunte o estado da obra (as instruções técnicas do Corpo de Bombeiros variam por estado), o uso e a classificação de risco, se o usuário souber. Normas de base: NBR 13714 (hidrantes e mangotinhos) e as instruções técnicas estaduais.

## Etapa 2 — Coletar

1. `builder-get_discipline_properties` da disciplina de incêndio → premissas (vazões, pressões, tempo de reserva).
2. `builder-search_ducts_problematic` por pavimento → erros de dimensionamento.
3. `builder-search_elements` por pavimento e tipo de peça (hidrantes, mangotinhos, registros, reservatório) → `builder-get_element_properties` para especificação.
4. Ponto mais desfavorável: `builder-get_element_pressure` no hidrante mais distante ou mais alto.

## Etapa 3 — Verificar

| Item | Como verificar | Fonte |
|---|---|---|
| Tubulações e prumadas especificadas | material e diâmetro nas propriedades | Builder |
| Erros de dimensionamento | lista de condutos com erro | Builder |
| Pressão e vazão no ponto mais desfavorável | planilha de pressão contra a premissa | Builder |
| Hidrantes e mangotinhos locados por pavimento | contagem por pavimento | Builder |
| Reserva técnica de incêndio | volume do reservatório contra a premissa | Builder e memorial |
| Alcance das mangueiras | não verificável pelo MCP (sem geometria) | documento |
| Extintores, saídas, rotas de fuga, iluminação de emergência, alarme | documento ou modelo de arquitetura | documento |

## Etapa 4 — Entregar

Tabela por item com situação (conforme, não conforme, não verificável pelo MCP) e evidência. Item sem evidência nunca é marcado como conforme. Lembre que a aprovação final é do Corpo de Bombeiros.
