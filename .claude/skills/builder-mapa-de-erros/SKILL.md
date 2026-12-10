---
name: builder-mapa-de-erros
description: Faz a varredura completa de erros e avisos de dimensionamento do projeto aberto no AltoQi Builder pelo MCP, em TODAS as disciplinas e pavimentos de uma vez — condutos, quadros, circuitos, reservatórios, registros, peças de utilização e conexões — e entrega um mapa disciplina × pavimento com contagem, tipos de erro e prioridade de correção. Use quando o usuário pedir "quantos erros tem o projeto", "mapa de erros do Builder", "onde estão os problemas do projeto", "triagem de erros antes de entregar", "o projeto está limpo?", "checklist de erros por disciplina" ou variações de levantamento geral. Para corrigir os erros encontrados use builder-corrigir-dimensionamento.
---

# Mapa de erros (Builder)

Triagem geral, só leitura. Responde "o projeto está pronto para entregar?" e diz por onde começar a corrigir.


## Como o MCP do Builder se comporta (release 2026-11)

- **Sessão primeiro.** Toda tool exige `sessionId`: chame `projects-list_sessions` antes de tudo. Se houver mais de uma sessão, pergunte qual projeto.
- **`builder-search_elements` exige os três filtros**: `application` (tipo de peça), `discipline` e `floor`. Não existe busca "geral": para cobrir um pavimento, itere pelos tipos de peça relevantes da disciplina. Não filtre peças de utilização por `network`, porque elas vêm com rede nula na busca e o filtro esconde tudo; a rede aparece em `builder-get_element_properties`.
- **A busca retorna só GUID, status e link de localização.** Grupo, classe, peça (diâmetro/bitola) e rede só vêm em `builder-get_element_properties`.
- **Pavimentos-tipo repetidos podem vir vazios.** Em edifícios com tipo replicado, os elementos costumam estar só no pavimento modelado. Se um pavimento vier vazio, diga isso em vez de concluir que não há peças.
- **Projeto sem processamento completo.** Se `builder-get_element_pressure` responder que há tubos não dimensionados, ou se condutos vierem com vazão 0 e 0 pontos de contribuição, o projeto precisa ser processado. Processar altera o projeto: só com confirmação do usuário (`builder-execute_processing`).
- **Sem quadros elétricos**, `builder-search_electric_panels` responde `success:false` com "Não foram encontrados quadros". Trate como "não há elétrica neste projeto", não como falha.

## Etapa 1 — Contexto

`builder-get_project_context` → disciplinas modeladas e pavimentos. Se o projeto não estiver processado, avise que os status podem estar desatualizados e sugira processar (não processe por conta própria).

## Etapa 2 — Varredura

Para cada disciplina × pavimento:
- `builder-search_ducts_problematic` → condutos com erro.
- `builder-search_elements` filtrando por situação de dimensionamento com erro/aviso → demais componentes (reservatórios, registros, peças, conexões, unidades de tratamento).
- Elétrica: `builder-search_electric_panels` com erro; para cada quadro com erro, `builder-search_electric_circuits` com erro.

As respostas de `builder-search_ducts_problematic` são longas (dezenas de condutos por pavimento, cada um com link). Guarde só a contagem por tipo de texto de erro e os GUIDs, sem repetir os links na resposta. Comece pelos pavimentos que concentram a distribuição (reservatório, barrilete, térreo, subsolos) e depois os demais. Em projetos grandes, informe o progresso a cada disciplina.

A contagem por tipo pode ser feita pelos textos de erro da resposta (eles vêm em bloco separado dos GUIDs). Para saber **qual** conduto tem qual erro, é preciso abrir o relatório dele: faça isso só na amostragem da Etapa 3.

## Etapa 3 — Classificar

Para dar o tipo de erro, abra no máximo 3 exemplos por grupo (`builder-get_duct_sizing_report`, `builder-get_element_properties`, `builder-get_circuit_properties`) e generalize para o grupo, dizendo que foi por amostragem.

Prioridade:
- **Alta**: diâmetro **inferior** ao calculado em quadro, alimentador, reservatório, barrilete ou coluna (afeta muitos pontos a jusante); qualquer subdimensionamento com muitos pontos de contribuição.
- **Média**: diâmetro inferior em ramal ou circuito terminal; angulação incorreta no sanitário.
- **Baixa**: diâmetro **superior** ao calculado (não falha, é oportunidade de economia); avisos sem erro.

Sinal de projeto não processado: condutos com vazão 0 e 0 pontos de contribuição em trechos principais. Se aparecerem na amostra, abra o relatório dizendo que o mapa pode estar distorcido até o projeto ser processado.

## Etapa 4 — Entregar

1. Frase de conclusão ("87 erros em 3 disciplinas; 60% concentrados no barrilete e nas colunas de água fria").
2. Matriz disciplina × pavimento com a contagem (destaque as células mais carregadas).
3. Lista dos grupos de alta prioridade com tipo de erro e exemplo.
4. Ordem sugerida de correção (de montante para jusante).

Visual → aplique boas práticas de visualização — título que já diz a conclusão, um destaque por gráfico, sem elementos decorativos — e use a identidade visual do escritório do usuário, se ele tiver uma. Termine oferecendo em uma linha corrigir com builder-corrigir-dimensionamento.
