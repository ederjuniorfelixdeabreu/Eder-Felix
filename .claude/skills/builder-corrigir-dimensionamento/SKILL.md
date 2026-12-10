---
name: builder-corrigir-dimensionamento
description: Corrige erros de dimensionamento do projeto aberto no AltoQi Builder pela conversa, usando as tools do release 2026-11 — localiza os elementos com erro, lê o relatório de dimensionamento, consulta as peças válidas do cadastro, compara os dados de cálculo, propõe a troca, aplica com confirmação (builder-execute_replace_part) e reprocessa a disciplina (builder-execute_processing) para conferir se o erro sumiu. Use quando o usuário pedir "corrige os condutos subdimensionados", "troca os eletrodutos com erro", "resolve os erros da hidráulica", "qual diâmetro resolve e já aplica", "troca a peça e reprocessa", "zera os erros do térreo", "reprocessa e vê se resolveu" ou variações que peçam CORRIGIR, e não só analisar. Para auditoria normativa sem alterar o projeto, use as skills oficiais builder-nbr5410-analise, builder-nbr5626-analise e builder-nbr8160-nbr17076-analise.
---

# Corrigir dimensionamento no Builder (troca de peça + reprocessamento)

Fecha o ciclo **achar → entender → propor → aplicar → reprocessar → conferir**. É a única skill que altera o projeto do Builder; as de análise só leem.


## Como o MCP do Builder se comporta (release 2026-11)

- **Sessão primeiro.** Toda tool exige `sessionId`: chame `projects-list_sessions` antes de tudo. Se houver mais de uma sessão, pergunte qual projeto.
- **`builder-search_elements` exige os três filtros**: `application` (tipo de peça), `discipline` e `floor`. Não existe busca "geral": para cobrir um pavimento, itere pelos tipos de peça relevantes da disciplina. Não filtre peças de utilização por `network`, porque elas vêm com rede nula na busca e o filtro esconde tudo; a rede aparece em `builder-get_element_properties`.
- **A busca retorna só GUID, status e link de localização.** Grupo, classe, peça (diâmetro/bitola) e rede só vêm em `builder-get_element_properties`.
- **Pavimentos-tipo repetidos podem vir vazios.** Em edifícios com tipo replicado, os elementos costumam estar só no pavimento modelado. Se um pavimento vier vazio, diga isso em vez de concluir que não há peças.
- **Projeto sem processamento completo.** Se `builder-get_element_pressure` responder que há tubos não dimensionados, ou se condutos vierem com vazão 0 e 0 pontos de contribuição, o projeto precisa ser processado. Processar altera o projeto: só com confirmação do usuário (`builder-execute_processing`).
- **Sem quadros elétricos**, `builder-search_electric_panels` responde `success:false` com "Não foram encontrados quadros". Trate como "não há elétrica neste projeto", não como falha.

## Regras que valem sempre

1. **Só peças do cadastro.** A alternativa sempre vem de `builder-get_available_part` para o grupo e a classe do elemento. Nunca proponha peça que não esteja nessa lista.
2. **Confirmação antes de alterar.** `builder-execute_replace_part` e `builder-execute_processing` mudam o projeto. Mostre a tabela de trocas e peça um "sim" explícito; o próprio MCP também pede confirmação.
3. **Recomende salvar uma cópia** do projeto antes da primeira troca da sessão.
4. **Um lote por vez**: uma disciplina e um pavimento por ciclo, para que o reprocessamento mostre com clareza o efeito.

## Etapa 1 — Contexto

`builder-get_project_context` → pavimentos e disciplinas modeladas. Pergunte (se não veio no pedido) a disciplina e o pavimento. `builder-get_discipline_properties` para conhecer as premissas de cálculo daquela disciplina — elas explicam muitos erros e às vezes a correção certa é a premissa, não a peça (nesse caso, diga isso e não troque peça).

## Etapa 2 — Achar os elementos com erro

- Condutos (tubulação, eletroduto): `builder-search_ducts_problematic(pavimento, disciplina)`.
- Quadros: `builder-search_electric_panels` com status de erro; depois `builder-search_electric_circuits` dentro de cada quadro.
- Outros componentes (reservatórios, registros, peças de utilização, conexões): `builder-search_elements` filtrando por situação de dimensionamento.

Se não houver erro, diga e pare.

## Etapa 3 — Entender cada erro

A lista de `builder-search_ducts_problematic` traz os GUIDs e os textos de erro em blocos separados, e **a ordem dos dois não é confiável para parear**. Classifique cada conduto abrindo o relatório dele, nunca pela posição na lista.

Tipos de erro observados e como tratar:
- **Diâmetro inferior ao calculado**: subdimensionado. É o que precisa ser corrigido.
- **Diâmetro superior ao calculado**: superdimensionado. Não é falha de atendimento; reduzir é otimização de custo. Trate num segundo lote e só se o usuário quiser.
- **Vazão 0 e 0 pontos de contribuição**: o tubo não recebe contribuição (projeto não processado, trecho desconectado, extravasor ou limpeza). **Não troque**: aponte o caso para o projetista conferir a ligação ou processar o projeto.
- **Conduto direcionado para a angulação incorreta** (sanitário): problema de traçado ou declividade. Troca de peça não resolve: indique para corrigir no desenho.

Para cada elemento:
- `builder-get_duct_sizing_report` (condutos), `builder-get_circuit_properties` (circuitos), `builder-get_panel_properties` (quadros) ou `builder-get_element_dimensioning` (qualquer elemento).
- Em hidráulica, se o problema for pressão em um ponto: `builder-get_element_pressure` na conexão e identifique o trecho de maior perda de carga — muitas vezes trocar esse trecho resolve vários pontos de uma vez.

Classifique a causa em uma frase: subdimensionado, taxa de ocupação, queda de tensão, pressão insuficiente, velocidade excessiva, etc.

## Etapa 4 — Propor a troca

1. O relatório do conduto já traz `peca_sugerida` (com diâmetro interno). Use-a como candidata principal.
2. `builder-get_available_part(guid)` → lista válida do mesmo grupo e classe (vem fora de ordem; ordene pelo diâmetro).
3. `builder-get_part_calculation_data(partId)` nas candidatas e compare o **diâmetro interno** com o `diametro_calculado`. O nome comercial engana: em vários materiais, a bitola nominal logo acima da atual tem diâmetro interno menor que o calculado e não resolve o erro.
4. Escolha a **menor peça cujo diâmetro interno atende**. Se ela coincidir com `peca_sugerida`, diga isso; se divergir, explique.

Mostre a tabela antes de qualquer alteração:

| Elemento | Pavimento | Erro | Peça atual | Peça proposta | Por que atende |
|---|---|---|---|---|---|

Se para algum elemento nenhuma peça do cadastro resolver, diga isso e sugira a mudança de traçado ou de premissa — não force troca.

## Etapa 5 — Aplicar e reprocessar (após "sim")

1. `builder-execute_replace_part` com todos os elementos aprovados no mesmo lote (cada um pode receber peça diferente).
2. `builder-execute_processing` na disciplina afetada. Para elétrica, pergunte se quer lançar fiação, dimensionar circuitos e balancear fases; pergunte se deve salvar ao final.
3. A ferramenta de processamento só confirma que terminou. Para conferir o resultado, rode de novo a busca da Etapa 2.

## Etapa 6 — Relatório do ciclo

Antes × depois: erros por tipo no início, trocas aplicadas, erros restantes e o motivo de cada um que sobrou. Se sobrar erro, ofereça um novo ciclo apenas para eles.
