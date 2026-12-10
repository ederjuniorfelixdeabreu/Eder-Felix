---
name: "builder-nbr8160-nbr17076-analise-2026-11"
description: "Audita a disciplina de esgoto sanitário (rede predial, ventilação, caixas, recalque e tratamento local) de um projeto AltoQi Builder aberto via MCP, associando achados à NBR 8160 e à NBR 17076:2024. Entrega relatório em PDF ou HTML."
---

# Análise normativa do Builder (esgoto: NBR 8160 + NBR 17076:2024) via MCP

Esta skill audita a disciplina **Sanitário – esgoto** de um projeto Builder aberto, cruza os achados com as normas (não só com o que o Builder marca como erro) e entrega um relatório no padrão AltoQi (fundo claro, acento laranja), em **PDF ou HTML, conforme a escolha do usuário no final**.

A skill é usada em projetos diferentes. Ela deve **cobrir todos os casos de projeto de esgoto** (rede coletora, ventilação, caixas de gordura/inspeção/passagem, caixa coletora e recalque, tratamento local e disposição final), inclusive os que o Builder não consegue verificar. Para cada caso: se o projeto tem o elemento e a tool expõe o dado, verifique; se o projeto tem o elemento mas as tools não expõem o dado, registre como **"não verificável via MCP"**; se o projeto não tem o elemento, registre como **"não existe no projeto"**. Nunca omita a pendência.

**Escopo de normas (importante):**
- **NBR 8160** (Sistemas prediais de esgoto sanitário — projeto e execução): rede coletora, desconectores, ventilação, caixas, recalque. Os itens citados nas Seções 1 a 4 foram **conferidos um a um no texto da NBR 8160:1999** (válida a partir de 01.11.1999). Se o cliente usa edição mais nova, avise que os valores devem ser reconferidos.
- **NBR 17076:2024** (Projeto de sistema de tratamento de esgoto de menor porte — requisitos; primeira edição de 26.04.2024, com a Errata 1 de 06.05.2025): tanque séptico, filtro anaeróbio, sumidouro, vala de infiltração. Os itens da Seção 5 foram **conferidos com o texto oficial** (edição e errata acima). A norma se aplica a sistemas com vazão diária de esgoto de até 12.000 L/dia e carga orgânica total de até 3,80 kgDBO/dia, **em área não atendida por sistema de esgotamento sanitário** (item 1).
- O Builder grava em `get_discipline_properties("Sanitário")` o campo `projeto_sanitario_esgoto.norma` (ex.: "NBR 17076 / 2024"). Registre-o em "Premissas de cálculo" como configuração do projeto, sem tratá-lo como prova de que a norma foi aplicada.
- Águas pluviais estão fora do escopo (a 8160 só exige, em 4.1.3.1, separador absoluto: nenhuma ligação entre esgoto e pluvial; só reporte se o modelo evidenciar).

**Regra de evidência (não pular):** só afirme "não existe no projeto" quando a busca correspondente (em todos os pavimentos) voltou vazia; só afirme "dado não disponível via MCP" depois de abrir o elemento/relatório e o campo não estar lá. Nunca conclua por ausência de tentativa. Decida sempre pelo que a tool devolveu **neste** projeto: o fato de algo não ser verificável em um projeto não significa que não exista em outros. **Cada relatório é independente**: nunca compare com outro projeto.

## Rótulo de método e política de volume

Todo achado e cada seção declara o método (chip `{{METODO_CHIP}}` no achado, nota "Método" na seção):

- **Completa:** todos os elementos da classe foram avaliados, individualmente ou por status/relatório que cobre todos. **Atenção:** "Completa" vale para o que foi de fato verificado. Ter lido só o status de uma classe (ex.: nenhum aparelho com erro) não torna Completa a verificação de campos que só aparecem abrindo cada elemento (ex.: ventilação do aparelho): diga explicitamente "Completa para o status".
- **Por inferência:** deduzido de outros dados do modelo; diga qual dado sustenta.
- **Por amostragem:** só parte aberta; informe "N de M", pavimentos/GUIDs e critério; não generalize. Todo achado fora do status de erro cai aqui e **deve estar declarado no relatório**.

**Política de volume.**
1. Classes pequenas (caixas de gordura, caixas coletoras, bombas de drenagem, tanque séptico, filtro, valas, sumidouro, caixas de inspeção, até ~30 elementos): abra todas (Completa), em **todos** os pavimentos, inclusive os repetidos (tipo). Acima de ~30 elementos na classe, trate como classe grande.
2. Classes grandes (condutos, aparelhos sanitários, caixas sifonadas, ramais de ventilação): avalie **só os que o Builder marca com erro/aviso** (Completa para o status).
3. Qualquer verificação fora do status de erro (ex.: declividade de condutos com status Ok) é **Por amostragem**: ao menos um elemento por pavimento relevante, e o relatório diz isso.
4. **Unidades equivalentes** (pavimentos-tipo, unidades repetidas): compare as propriedades relevantes entre elas; se idênticas, reporte como configuração repetida (Por inferência, citando o que foi comparado); se divergirem, abra as divergentes.

Nunca chame de "conforme" ou "sem erros" algo verificado por inferência ou por amostragem; use "sem achado nos itens verificados" e diga quais foram.

## Segurança: somente leitura

Use só tools de leitura (`projects-list_sessions`, `builder-get_*`, `builder-search_*`, `builder-list_nodes_files`, `mcp-get_command_status`). **Não chame** `builder-execute_processing`, `builder-execute_replace_part`, `builder-save_nodes_file`, `builder-execute_nodes_file` na auditoria. Correções entram como **sugestão** para o projetista. Se o projeto parecer não processado (buscas vazias ou sem resultados de dimensionamento), avise o usuário; só reprocesse com confirmação explícita dele.

## Identificação do servidor e das tools

O nome da conexão MCP e o prefixo das tools variam de uma instalação para outra, e podem existir servidores Builder distintos (por exemplo de ambientes diferentes). Não presuma nenhum nome. Identifique o servidor pelas tools que ele expõe (`projects-list_sessions`, `builder-get_project_context`, `builder-search_*`), qualquer que seja o prefixo. Chame `projects-list_sessions` em cada servidor Builder; use o que tiver sessão ativa; se mais de um tiver, pergunte ao usuário e nunca misture `sessionId`/GUIDs entre servidores. Confira as tools disponíveis; se faltar alguma, siga sem ela e liste em "Verificações não realizadas". Se uma tool devolver `commandId` Pending, acompanhe com `mcp-get_command_status` até Completed, Error ou Timeout; pendência não é falha.

**Links de localização (incluir sempre).** Guarde o `location` (ou `link`) devolvido por `search_elements` e pelos detalhes junto do `guid` e use-o **exatamente como veio** no botão "Localizar →" de cada achado. Nunca monte, edite nem reescreva um link manualmente. Achado com vários elementos leva um botão por elemento (o botão sempre traz a palavra "Localizar", nunca o GUID nem parte dele: "Localizar →" quando é um único elemento; com vários, "Localizar 1 →", "Localizar 2 →" etc., na mesma ordem em que o texto do achado cita os elementos por nome e pavimento). Sem link devolvido: use `row nolink` e identifique por nome, pavimento e tipo.

## Escolha das seções (primeiro passo)

Antes de qualquer consulta ao projeto, pergunte ao usuário quais seções ele quer verificar, usando a ferramenta de perguntas com múltipla escolha, se houver, ou uma pergunta direta. Opções:

- **Seção 1:** rede coletora (condutos).
- **Seção 2:** aparelhos, desconectores e ventilação.
- **Seção 3:** dispositivos complementares (caixas de gordura, inspeção e passagem).
- **Seção 4:** instalação de recalque (caixa coletora e bombas de drenagem).
- **Seção 5:** tratamento local e disposição final (NBR 17076:2024).
- **Todas as seções (recomendado).**

Regras:

- Sem acompanhamento do usuário, ou sem resposta, verifique **todas** as seções.
- Os pré-requisitos (sessão, contexto do projeto, premissas de cálculo e levantamentos-base) rodam sempre, porque alimentam o Panorama.
- Execute só as consultas das seções escolhidas. As seções são independentes entre si. Se a Seção 5 não foi escolhida, o campo de tratamento do Panorama traz só a norma configurada no projeto, sem verificar as unidades.
- No relatório: remova as seções não selecionadas (com suas métricas e sugestões), declare no Panorama o **escopo da análise** (seções verificadas e seções não selecionadas) e liste cada seção não selecionada em "Verificações não realizadas" como "Seção N: não selecionada pelo usuário".
- Análise parcial nunca autoriza concluir que o projeto está conforme: use "sem achado nas seções verificadas" e diga quais foram. As métricas-resumo contam só as seções verificadas.
- Se o usuário pedir depois mais seções, execute só as que faltam, reaproveitando os dados já coletados, e atualize o relatório.

## Pré-requisito

1. `projects-list_sessions`; guarde o `sessionId`. Se "Session not found or expired", liste de novo e confirme o projeto.
2. `builder-get_project_context`: pavimentos (nomes **exatos**, com acentos e "°"; um nome aproximado devolve busca vazia), disciplinas (precisa haver "Sanitário").
3. `builder-get_discipline_properties(discipline: "Sanitário")` e, se vierem dados úteis, "Sanitário - Esgoto", "Sanitário - Ventilação", "Sanitário - Recalque": norma configurada, tipo de edificação, temperatura do mês mais frio, sub-redes (ex.: Gordura, Espuma, Extravasão e Limpeza), NPSH. Vão para "Premissas de cálculo". Use o nome da disciplina com acentuação correta (UTF-8); um nome com codificação errada devolve "There is no discipline".

**Padrão de busca:** `builder-search_elements` (exige sessionId, application, floor, discipline="Sanitário"; status opcional) devolve `guid`, `status`, `location`. Busca vazia = "No elements found matching the specified criteria". O campo `network` pode voltar `null`: confirme a rede em `get_element_properties` (`geral.rede`, ex.: "Esgoto", "Esgoto (Gordura)"). Itere pavimento a pavimento (um por chamada em condutos/aparelhos). Os filtros "Erro" e "Avisos" podem devolver listas idênticas para condutos: conte cada GUID uma vez. Se `builder-search_ducts_problematic` existir, pode ser usada como atalho para condutos com erro (`discipline` no formato que a tool aceitar, ex.: "Sanitário - Esgoto"); se não existir ou vier vazia sem explicação, use `search_elements` com `application: "Conduto"` e `status: "Erro"`. Para volume grande, se o ambiente permitir, delegue varreduras a subagentes que devolvam tabelas compactas **com GUID completo e `location`**. Aplicações úteis (nomes exatos do enum): `Conduto`, `Aparelho sanitário`, `Caixa sifonada`, `Caixa de gordura`, `Caixa de inspeção`, `Caixa de passagem`, `Caixa coletora`, `Bomba para drenagem`, `Ramal de ventilação`, `Tanque séptico`, `Filtro anaeróbio`, `Vala de filtração`, `Vala de infiltração`, `Sumidouro`.

**O que as tools costumam expor (reconfirme em cada projeto):**
- `Conduto` (esgoto): status em **texto descritivo** (ex.: "Conduto direcionado para a angulação incorreta"), e `get_element_properties` traz comprimento, **inclinação (%)**, peça/DN e rede. A disciplina "Sanitário" mistura redes (esgoto, ventilação, pluvial, recalque): separe pela `geral.rede`. O `get_element_dimensioning` do conduto de esgoto pode devolver só a identificação do tubo (sem UHC, vazão ou capacidade): a conferência DN × UHC (tabelas 5 a 7 da 8160) **não é verificável via MCP** a menos que o campo apareça.
- `Aparelho sanitário`: as propriedades trazem peça e `ventilacao` (ex.: "Não dimensionada"); `get_element_dimensioning` pode responder "No sizing report found for this element type", e o UHC por aparelho pode não vir.
- `Caixa de gordura`: propriedades e relatório de dimensionamento costumam vir completos (tipo CGP/CGS/CGD/CGE, nº de cozinhas, nº de pessoas, dimensões, volume de retenção instalado e estimado, fórmula).
- `Caixa coletora`: o relatório pode vir completo porém zerado (vazões e volumes úteis 0) e com campos de geometria herdados de conexão (ângulo sem sentido físico); reporte literalmente.
- Tipos de tratamento (tanque séptico, filtro, valas, sumidouro), `Caixa coletora`, `Bomba para drenagem`, `Caixa de inspeção`, `Caixa de passagem`: **devem ser buscados em todos os pavimentos**; o que vier vazio em todos é "não existe no projeto"; o que existir tem seus campos lidos e reportados conforme a tool devolver.

## Pendências de modelagem

Separe, em bloco próprio do relatório, o que é **pendência de modelagem** (ex.: ventilação "Não dimensionada", elemento sem tubulação ligada, unidade de tratamento sem etapa de disposição final, bomba sem curva) do que é **não conformidade normativa**. A pendência não é violação de norma; é dado que falta no modelo para concluir.

## Linguagem do relatório (cliente)

O relatório é lido pelo cliente, não por quem opera a skill. Nunca cite nele nomes de tools, de servidores, "sessão", parâmetros ou mensagens técnicas das ferramentas (por exemplo "No sizing report found"). A sigla "MCP" só pode aparecer para indicar a origem de uma limitação, sempre na forma "dado não disponível via MCP" ou "não verificável via MCP". Descreva o fato no vocabulário do projeto: "dado não disponível via MCP para este elemento", "o projeto não parece ter sido processado", "verificação não realizada por indisponibilidade de recurso no ambiente de análise". Mensagens de status e códigos de erro do próprio Builder (por exemplo "Erro P02") podem ser citados como vieram. GUIDs não aparecem no texto do relatório: os elementos são identificados por nome, pavimento e tipo, e a navegação é feita pelo botão "Localizar".

## Panorama do projeto (obrigatório, no início do relatório)

Tipo de edificação, nº de pavimentos, disciplinas, norma configurada no Builder, existência de caixa coletora/recalque, caixas de gordura, ventilação, unidade de tratamento local. Só com dados das tools. Inclua o escopo da análise (seções verificadas e não selecionadas). No template, preencha `{{RECALQUE_CAIXA_COLETORA}}` e `{{TRATAMENTO_DISPOSICAO}}`.

## Seção 1 — Rede coletora (condutos)

Avalie condutos **com erro** em todos os pavimentos (Completa para o status). Para cada status distinto, abra um exemplo (`get_element_properties`) e tabule por pavimento: contagem, DN, inclinação, comprimento. **Não assuma o significado de um status do Builder**: descreva-o literalmente e relacione à norma apenas como hipótese rotulada (ex.: "angulação incorreta" pode se relacionar a 4.2.3.3 e 4.2.5.1; confirme no Builder).

Checagens de declividade e DN **Por amostragem** em condutos com status Ok (ao menos um por pavimento e por DN), usando `inclinacao` e a peça (DN):
- 4.2.3.2: declividade mínima recomendada 2% para DN ≤ 75 e 1% para DN ≥ 100.
- 4.2.5.2: declividade máxima de 5% nos trechos horizontais.
- 5.1.4.1: coletor predial com DN mínimo 100.
- 4.2.3.3 / 4.2.5.1: mudanças de direção em horizontal com peças de ângulo central ≤ 45° (coletor e subcoletores de preferência retilíneos, desvios com inspeção).
- 4.2.4.1 e 4.2.4.3: tubos de queda em um único alinhamento, desvios ≤ 90° (de preferência curva de raio longo ou duas de 45°); zonas de sobrepressão (40 DN a montante do desvio, 10 DN a jusante, 40 DN do trecho horizontal seguinte): sem ligações de esgoto ou ventilação nelas quando houver pias/tanques/máquinas.
- 5.1.3 e 5.1.4 (tabelas 5 a 7: UHC máximo por DN): **só verifique se o relatório expuser UHC**; caso contrário registre "não verificável via MCP" e, quando houver dados no modelo para deduzir, rótulo Por inferência com as hipóteses. Para referência (8160:1999). Tabela 5 (ramal de esgoto, UHC máximo): DN 40/50/75/100 = 3/6/20/160. Tabela 6 (tubo de queda, UHC máximo em prédio até 3 pavimentos / com mais de 3): DN 40 = 4/8; DN 50 = 10/24; DN 75 = 30/70; DN 100 = 240/500; DN 150 = 960/1.900; DN 200 = 2.200/3.600; DN 250 = 3.800/5.600; DN 300 = 6.000/8.400. Tabela 7 (subcoletor e coletor, UHC máximo por declividade mínima 0,5/1/2/4%): DN 100 = –/180/216/250; DN 150 = –/700/840/1.000; DN 200 = 1.400/1.600/1.920/2.300; DN 250 = 2.500/2.900/3.500/4.200; DN 300 = 3.900/4.600/5.600/6.700; DN 400 = 7.000/8.300/10.000/12.000. 5.1.4.2: em prédio residencial, para coletor e subcoletores conta-se apenas o aparelho de maior descarga de cada banheiro; nos demais casos, todos os aparelhos. 5.1.3.2: tubo de queda com desvio maior que 45° com a vertical é dimensionado em três partes (acima do desvio, trecho horizontal pela tabela 7, abaixo do desvio sem DN menor que o da horizontal). UHC por aparelho (tabela 3, DN mínimo do ramal de descarga): bacia 6 (DN 100); banheira residencial 2 (40); bebedouro 0,5 (40); bidê 1 (40); chuveiro residencial 2 (40) e coletivo 4 (40); lavatório residencial 1 e de uso geral 2 (40); mictório com válvula 6 (75), com caixa 5 (50), descarga automática 2 (40); pia de cozinha residencial 3 (50); tanque 3 (40); máquina de lavar louças 2 e de lavar roupas 3 (50, conforme fabricante). Aparelhos fora da tabela 3: tabela 4 (DN 40/50/75/100 = 2/3/5/6 UHC).

**Boa prática:** declividade de 2% em ramais de DN ≤ 75 sempre que possível.

## Seção 2 — Aparelhos, desconectores e ventilação

Varra `Aparelho sanitário` e `Caixa sifonada` **com erro/aviso** e, em todos os pavimentos, `Ramal de ventilação`. Abra os elementos com problema; no aparelho observe `ventilacao`. Se muitos aparelhos vierem com "Não dimensionada" e status Ok, trate como **Por amostragem** (N de M), reporte a contagem por pavimento e classifique como pendência de modelagem, não como não conformidade. Para afirmar a situação da ventilação dos aparelhos do projeto inteiro é preciso abrir todos (a busca por status não a revela); se não abriu, diga "amostra de N de M". Pavimentos-tipo com aparelhos e **nenhum** `Ramal de ventilação` na busca: reporte como indício (Por inferência) de ventilação não modelada, citando que os condutos de rede "Ventilação" com status Ok não foram checados, se for o caso.

**Base (8160:1999):** 4.2.2.1 todos os aparelhos protegidos por desconector; 5.1.1.1 fecho hídrico ≥ 0,05 m e saída ≥ DN do ramal de descarga; 5.1.1.2 caixa sifonada DN 100 (até 6 UHC), DN 125 (até 10) e DN 150 (até 15); 4.2.2.4 caixa sifonada de mictório com tampa cega e sem outras contribuições; 4.3.1 a 4.3.3 ventilação primária e secundária ou só primária, com verificação de suficiência (anexo C); 4.3.5 e 4.3.6 extremidade do ventilador acima da cobertura (≥ 0,30 m, ou ≥ 2,00 m em laje de uso), a mais de 4,00 m de janelas/portas (ou 1,00 m acima das vergas); 4.3.9 e 4.3.13 ventilação vertical e aclive mínimo de 1%; 4.3.11 e tabela 1 distância máxima do desconector ao ventilador (DN 40 = 1,00 m; DN 50 = 1,20 m; DN 75 = 1,80 m; DN 100 = 2,40 m); 4.3.19 a 4.3.21 bacias em bateria (tubo ventilador de circuito, suplementar a cada grupo de no máximo oito); 5.2.2 e tabela 8 (ramal de ventilação: grupo sem bacias até 12 UHC = DN 40, 13 a 18 = DN 50, 19 a 36 = DN 75; grupo com bacias até 17 UHC = DN 50, 18 a 60 = DN 75); a tabela 2 (colunas e barriletes de ventilação, por DN do tubo de queda, UHC e comprimento permitido) deve ser consultada no texto da norma antes de citar valores; 4.3.12 (prolongamento dos demais tubos de queda dispensado se já houver um ventilador primário DN 100, nas condições da norma); 4.3.14 (coluna de ventilação de diâmetro uniforme, com a extremidade superior acima da cobertura ou ligada a ventilador primário a 0,15 m ou mais acima do transbordamento do aparelho mais alto); 5.1.1.3 (caixa sifonada especial: fecho hídrico de 0,20 m, Ø interno 0,30 m, saída DN 75). Distâncias, terminais e alturas costumam não ser expostos: registre "não verificável via MCP" e leve para planta/campo após abrir o elemento.

**Boa prática:** não fixar aparelhos sem ventilação definida; conferir ventilação nas colunas de pias/tanques (espuma).

## Seção 3 — Dispositivos complementares (caixas de gordura, inspeção e passagem)

Varra `Caixa de gordura`, `Caixa de inspeção`, `Caixa de passagem` e `Caixa` em **todos** os pavimentos; abra todas com `get_element_properties` e `get_element_dimensioning` (Completa; se a classe passar de ~30 elementos, só as com erro/aviso e o restante Por amostragem).

**Caixa de gordura:** compare `volume_de_retencao` instalado com o estimado e verifique o tipo adequado ao nº de cozinhas. Base (8160:1999): 5.1.5.1.1 (1 cozinha: CGP ou CGS; 2: CGS ou CGD; 3 a 12: CGD; mais de 12 cozinhas ou cozinhas de restaurantes/escolas/hospitais/quartéis: especial CGE); 5.1.5.1.3 (CGP: Ø 0,30 m, retenção 18 L, saída DN 75; CGS: Ø 0,40 m, 31 L, DN 75; CGD: Ø 0,60 m, 120 L, DN 100; CGE: V = 2N + 20 em litros, septo submerso 0,40 m, distância septo–saída ≥ 0,20 m, saída ≥ DN 100); 5.1.5.1.2 duas câmaras separadas por septo não removível; 4.2.6.1 pias/máquinas de louça em pavimentos sobrepostos descarregam em tubos de queda exclusivos para caixa de gordura coletiva, sendo vedada caixa individual nos andares. Em 8160, N é o número de pessoas servidas pelas cozinhas que contribuem para a caixa de gordura no turno de maior afluxo (o Builder expõe `numero_de_pessoas`); confirme o significado antes de concluir. CGP/CGS têm septo com parte submersa de 0,20 m; CGD, 0,35 m; CGE tem altura molhada de 0,60 m.

**Caixa de inspeção/passagem:** 4.2.6.2: distância entre dois dispositivos de inspeção ≤ 25,00 m, entre a ligação do coletor predial com o público e o dispositivo mais próximo ≤ 15,00 m, e trechos de ramal de descarga/esgoto de bacia, caixa de gordura e caixa sifonada até o dispositivo de inspeção ≤ 10,00 m (em prédio com mais de dois pavimentos, caixa de inspeção a pelo menos 2,00 m dos tubos de queda que contribuem para ela); 5.1.5.3: caixa de inspeção com profundidade ≤ 1,00 m, lado/Ø mínimo 0,60 m; poço de visita com profundidade acima de 1,00 m e dimensão/Ø interno mínimo de 1,10 m; 5.1.5.2: caixa de passagem com saída ≥ DN 50. Distâncias só se calculáveis pelas coordenadas (rótulo Por inferência e diga a hipótese).

## Seção 4 — Instalação de recalque (caixa coletora e bombas de drenagem)

Varra `Caixa coletora` e `Bomba para drenagem` em **todos** os pavimentos (Completa; vazio em todos = "não existe no projeto"). Para cada GUID abra `get_element_properties` e `get_element_dimensioning` e deixe a tool decidir o que verificar. **Qualquer cenário é possível**, e o relatório deve tratá-lo conforme o que a tool devolveu: **A** (dados completos ou parciais: verifique tudo que veio), **B** (código de erro no relatório: registre o código e trate os campos afetados como não verificáveis; o status de erro do elemento não impede que outros campos tenham vindo corretos, leia-os), **C** (nenhum dado, ex.: "No sizing report found": "dado não disponível via MCP", com confirmação em planta/campo). Confirme a finalidade da caixa pela rede (`geral.rede`): uma caixa na rede "Recalque (Extravasão e Limpeza)" pode não receber bacias, e isso muda quais itens se aplicam (ex.: dois grupos motobomba só com bacias).

**Base (8160:1999):** 4.2.7.3 caixa coletora impermeabilizada, com inspeção, ventilação e tampa hermética; 5.1.6.3 (com bacias: profundidade ≥ 0,90 m, ventilada, **pelo menos dois grupos motobomba alternados**, esferas de 0,06 m, recalque ≥ DN 75); 5.1.6.4 (sem bacias: profundidade ≥ 0,60 m, esferas de 0,018 m, recalque ≥ DN 40); 4.2.7.6 funcionamento automático e alternado com alarme de falha; 5.1.6.5 uma sucção por bomba, com DN ≥ recalque; 5.1.6.6 e 4.2.7.7 recalque acima do logradouro/sem refluxo; 5.1.6.7 Vu = Q × t / 4; 5.1.6.8 intervalo mínimo de 10 min entre partidas; 5.1.6.9 capacidade da bomba ≥ 2 × vazão afluente (recomendação); 5.1.6.11 e 5.1.6.12 tempo de detenção d = Vt / q (min) ≤ 30 min; 5.1.6.3 b) caixa coletora com bacias ventilada por tubo ventilador, de preferência independente. NPSH disponível/requerido: só se a tool expuser ambos, informe a margem; a norma 8160 não fixa margem.

Conte bombas **por caixa coletora** (uma só = não conformidade quando a caixa recebe bacias). Alternância, alarme e níveis só são verificáveis se expostos; senão "dado não disponível via MCP" e confirmação em campo.

## Seção 5 — Tratamento local e disposição final (NBR 17076:2024)

Busque, em **todos** os pavimentos, `Tanque séptico`, `Filtro anaeróbio`, `Vala de filtração`, `Vala de infiltração` e `Sumidouro`. Vazio em todos = "não existe no projeto". Para cada elemento: `get_element_properties` e `get_element_dimensioning` (Completa) e registre todos os campos expostos (contribuição/nº de pessoas, volume, dimensões, tempo de detenção, taxa de infiltração etc.). Aponte o que está ausente/inconsistente: unidade sem tubulação ligada, status de erro, ausência da etapa de disposição final em projeto com unidade de tratamento.

**Confiança desta seção: Confirmada, NBR 17076:2024 com a Errata 1/2025 (conferida com o texto oficial).** Os valores abaixo são parâmetros da norma; compare-os com o que o Builder expuser e, se o campo não vier, registre "não verificável via MCP". Escreva o resultado com as suas palavras e cite apenas o número do item e o valor, sem reproduzir o texto da norma.

**Aplicabilidade e disposição geral.**
- Item 1 (escopo): vazão diária até 12.000 L/dia e carga orgânica até 3,80 kgDBO/dia, em área sem sistema de esgotamento sanitário. Se a contribuição estimada do projeto ultrapassa esses limites, ou se há rede pública, a 17076 não se aplica: registre "fora do escopo da norma; depende de confirmação com o projetista". Quando houver número de pessoas (ex.: na caixa de gordura), estime a contribuição com q da Tabela 1 e diga que é estimativa (Por inferência).
- 4.7.2: é vedado enviar ao sistema de tratamento águas pluviais e efluentes de piscina ou de lavagem de reservatórios; confira ligações de redes pluviais, se o modelo evidenciar.
- 5.1.2 (distâncias horizontais mínimas do sistema de tratamento, contadas da face externa mais próxima): 1,5 m dos limites do terreno, de construções e do ramal predial de água; 3,0 m das tubulações da rede pública de abastecimento de água; 15,0 m de poços freáticos e de corpos de água de qualquer natureza; 3,0 m de árvores com raízes que interfiram; 3,0 m de sumidouros e valas de infiltração. Distâncias só se calculáveis pelas coordenadas do modelo (Por inferência); limites do terreno e poços normalmente não estão no modelo: leve para planta.
- 5.10: o sistema deve ter dispositivo para dispersar os gases (pode usar a ventilação predial, respeitando a NBR 8160).
- 5.11 (vazão): contribuição unitária obtida da prestadora/contratante, ou em campo (80% do consumo médio histórico, mínimo 1 ano), ou, sem esses dados, a Tabela 1 (q em L/unidade/dia e Lf, lodo fresco, em L/unidade/dia). Principais linhas: residência padrão alto 160 e Lf 1; médio 130 e Lf 1; baixo 100 e Lf 1; hotel sem cozinha e lavanderia 100 e Lf 1; escritório e edifício público ou comercial 50 e Lf 0,20; escola de período integral 100 e Lf 0,30; fábrica 70 e Lf 0,30; bar 6 e Lf 0,10; restaurante 25 por refeição e Lf 0,10; sanitário público 480 por bacia e Lf 4. Usos mistos: soma das vazões.

**Tanque séptico (Anexo A).**
- Volume útil V = 1.000 + N × (q × T + K × Lf), em litros (N em unidades de contribuição, q em L/ud/dia, T em dias, K em dias, Lf em L/ud/dia). Em tanques em paralelo, dividir a contribuição e aplicar a equação em cada um (o termo 1.000 L se repete por tanque).
- Tabela A.1 (T mínimo, em dias, por contribuição diária em L): até 1.500 = 1,00; até 3.000 = 0,92; até 4.500 = 0,83; até 6.000 = 0,75; até 7.500 = 0,67; até 9.000 = 0,58; até 12.000 = 0,50.
- Tabela A.2 (K, em dias, por intervalo entre limpezas e temperatura do mês mais frio; colunas t ≤ 10 °C, 10 a 20 °C, t > 20 °C): 1 ano = 94, 65, 57; 2 anos = 134, 105, 97; 3 anos = 174, 145, 137; 4 anos = 214, 185, 177; 5 anos = 254, 225, 217. A temperatura vem das premissas do projeto (campo "temperatura do mês mais frio").
- A.3 geometria: profundidade útil pela Tabela A.3 (volume até 6,00 m³: 1,20 a 2,20 m; acima de 6,00 até 10,00 m³: 1,50 a 2,50 m; acima de 10,00 m³: 1,80 a 2,80 m); diâmetro interno mínimo 1,10 m; largura interna mínima 0,80 m; relação comprimento/largura entre 2:1 e 4:1 (prismático).
- A.4 entrada e saída: tês sanitários ou septos; geratrizes inferiores dos tubos de entrada e saída desniveladas em 0,10 m; distância mínima de 0,30 m entre o nível d'água e a laje de cobertura.
- A.5 acesso: tubo-guia de Ø mínimo 0,15 m até 2/3 da altura útil; tampa de inspeção sobre o dispositivo de entrada com Ø mínimo 0,60 m; chaminé de inspeção de no máximo 0,50 m (convém). A.6: o intervalo de limpeza deve ser indicado no projeto.

**Filtro anaeróbio (Anexo D).**
- Vu = Iv × N × q × T, com Iv = 1,6 quando não houver taxa definida para o material do meio suporte; volume útil mínimo de 1.000 L.
- Tabela D.1 (T em dias, por vazão diária e temperatura média do mês mais frio; colunas abaixo de 15 °C, 15 a 25 °C, acima de 25 °C): até 1.500 L/dia = 1,17; 1,00; 0,92; até 3.000 = 1,08; 0,92; 0,83; até 4.500 = 1,00; 0,83; 0,75; até 6.000 = 0,92; 0,75; 0,67; até 7.500 = 0,83; 0,67; 0,58; até 9.000 = 0,75; 0,58; 0,50; até 12.000 = 0,75; 0,50; 0,50. **Conferência pendente:** esta tabela foi incorporada por extração de texto; confira visualmente na Tabela D.1 da norma antes de apontar divergência.
- D.2.3: altura útil (fundo falso mais meio suporte) ≥ 1,20 m; altura do fundo falso ≤ 0,60 m, já incluída a laje.
- D.3 e D.6: com fundo falso, descidas de distribuição a 0,30 m do fundo e área de fundo por descida inferior a 3,0 m²; tubo-guia Ø 200 mm para cada 3 m² de fundo; meio suporte tipo brita com granulometria de 5 a 7,5 cm.

**Sumidouro (Anexo K).**
- Área de infiltração A = Q / taxa de infiltração (m³/m²·dia), com a taxa obtida do ensaio de percolação (Anexo N, Tabela N.1 abaixo); considerar a superfície lateral abaixo da geratriz inferior da tubulação de entrada mais a área do fundo (K.3.1.1). Profundidade máxima de 3,5 m.
- Distância vertical mínima de 1,50 m entre o fundo e o nível máximo do aquífero (menor só com avaliação técnica justificada). Em região arenosa (K menor que 500 min/m): camada filtrante envolvente de solo com espessura mínima de 0,50 m e K maior que 500 min/m, e distância ao aquífero superior a 1,50 m (K.3.2).
- K.3.1.5 distâncias: afastamento de 3 vezes o diâmetro ou no mínimo 3,00 m do sistema de tratamento; 3,00 m entre as paredes de poços múltiplos; 1,50 m de outros obstáculos (muros etc.); 5 m de taludes ou áreas com inclinação acima de 20°; 3,0 m de edificações ou fora da fundação (menor exige justificativa).
- K.3.1.6: diâmetro interno mínimo de 1,00 m. K.3.1.7: distribuição a múltiplos sumidouros por caixa distribuidora de vazão. K.3.1.8: uso alternado; mínimo de dois sumidouros, cada um com 100% da capacidade, ou três com 50% cada (não poder adotar mais de um exige justificativa); alternância convinda em até seis meses.

**Vala de infiltração (Anexo L).**
- Dimensionar para a vazão de 5.11 com as taxas da Tabela N.1; área de infiltração considera laterais e fundo abaixo do tubo de distribuição.
- Tubos de distribuição com orifícios laterais de 10 mm uniformemente espaçados; Ø recomendado mínimo de 100 mm (50 mm para sistema unifamiliar com até 5 habitantes); declividade entre 1:300 e 1:500 por gravidade e fluxo contínuo; enchimento com brita número 3 ou pedras equivalentes.
- Distância entre eixos de valas paralelas de no mínimo 2 m; comprimento máximo de cada vala de 30 m.
- Distância vertical mínima de 1,50 m do fundo ao nível máximo do aquífero (menor só com avaliação técnica sob responsabilidade do projetista); não usar onde o lençol freático é raso. Distância horizontal conforme 5.1.2.
- L.3.3 e L.3.5: tubos de exaustão para manter a condição aeróbia; uso alternado, mínimo de duas valas com 100% cada ou três com 50% cada, cada uma em operação contínua por no máximo seis meses. L.3.6: sobrelevar o solo sobre a vala para evitar entrada de águas pluviais.

**Taxa de infiltração (Anexo N, Tabela N.1 conforme a Errata 1/2025).** Taxa de percolação em min/m e taxa máxima de aplicação diária em m³/m²·dia: 40 ou menos = 0,20; 80 = 0,14; 120 = 0,12; 160 = 0,10; 200 = 0,09; 400 = 0,065; 600 = 0,053; 1.200 = 0,037; 1.400 = 0,032; 2.400 = 0,024. A edição original traz um valor tipográfico incorreto na linha de 120 min/m; vale o da errata. O ensaio de percolação deve ser feito no local; sem ele ou sem a taxa informada, registre pendência.

**Vala de filtração:** o texto da NBR 17076:2024 não traz anexo nem menção a essa unidade. Se o projeto tiver elemento `Vala de filtração`, reporte os campos expostos e registre "sem anexo correspondente na NBR 17076:2024; conferir norma ou critério aplicável com o projetista". Os demais anexos da norma (compacto, RAC, filtro aeróbio, lodo ativado, wetlands, desinfecção, evapotranspiração) não têm classe de busca no Builder e não foram incorporados aqui.

Se os campos expostos pelo Builder permitirem comparar com algum ponto acima (ex.: volume instalado vs. fórmula do tanque séptico, altura do filtro, nº de unidades de vala/sumidouro), faça a comparação e rótulo o método. Se faltar qualquer dado de entrada (N, q, T, K, taxa), declare "não verificável sem o dado X".

Não presuma que o projeto precise de tratamento local: se há rede pública no projeto/empreendimento (informação que as tools podem não ter), registre "depende de confirmação com o projetista".

## Honestidade normativa

Para cada seção declare a confiança da citação:

- **Confirmada:** item verificado no texto da norma. Nas Seções 1 a 4, os itens da NBR 8160:1999 listados nesta skill (conferidos no texto da norma); se a edição usada pelo cliente for outra, diga que a reconferência é necessária. Na Seção 5, os itens da NBR 17076:2024 com a Errata 1/2025 (a Tabela D.1 pede conferência visual).
- **Boa prática, não normativa.**
- **Não verificada:** qualquer item não presente nesta skill, ou citado de memória.

Não invente número nem cite item sem verificar o texto. Se o usuário fornecer o texto de edição mais nova da 8160 ou da 17076, use-o para reconferir.

## Lista de "Verificações não realizadas"

Bloco final com: (a) verificações que não puderam ser realizadas por indisponibilidade de recurso ou de dado no ambiente de análise (descreva a verificação omitida, sem citar nomes de ferramentas); (b) elementos que o projeto tem mas cujos campos não estão disponíveis via MCP (evidência: "campo X não disponível via MCP / Erro Pxx"), incluindo UHC e ventilação dimensionada; (c) verificações **Por inferência** ou **Por amostragem**, com critério e N de M; (d) o que depende de planta/campo (distâncias de 5.1.2 a poços e limites do terreno, inspeção, terminais de ventilação, destino final do esgoto); (e) da NBR 17076:2024: verificações não possíveis por falta de dado de entrada (contribuição, intervalo de limpeza, taxa de infiltração, nível do aquífero), unidade sem anexo correspondente e itens da Tabela D.1 a conferir visualmente.

## Geração do relatório (PDF ou HTML, escolha do usuário)

1. **Template.** Use o `assets/template.html` **desta própria skill** (tema claro, acento laranja; não recrie o CSS; sem JavaScript nem recursos externos). Substitua todos os marcadores `{{...}}`: cabeçalho (`NOME_DO_PROJETO`, `DATA_DA_ANALISE`, `DISCIPLINAS`, `PAVIMENTOS`), `PANORAMA_TEXTO` (incl. `{{RECALQUE_CAIXA_COLETORA}}` e `{{TRATAMENTO_DISPOSICAO}}`), métricas `METRICA_n_*` (cor: `good`, `warning`, `danger` ou vazio), 5 seções (`Sn_TITULO`, `Sn_METODO`, `Sn_CONFIANCA`, `Sn_TEXTO`, `Sn_BASE_NORMATIVA`, `Sn_BOA_PRATICA`), achados (`ID`, `LOCAL`, `METODO_CHIP`, `ACHADO`, `LINK_LOCALIZACAO`), sugestões de correção (`SUGESTAO_1` a `SUGESTAO_5`, uma por seção), `PREMISSAS_DE_CALCULO` e `VERIFICACOES_NAO_REALIZADAS`. `METODO_CHIP` é `<span class="m c">Completa</span>`, `<span class="m i">Por inferência</span>` ou `<span class="m a">Por amostragem</span>`. Não deixe dado de exemplo nem referência a outro projeto. Os comentários `BLOCO` explicam o que duplicar ou remover; a nota de Método não pode ser removida. Se o template não estiver disponível, monte o HTML no mesmo padrão e avise o usuário.
2. **Textos do cliente:** impessoais, sem primeira pessoa e sem comentários de bastidor; hipóteses rotuladas como "hipótese a confirmar"; escape `&`, `<`, `>` do texto vindo das tools (por exemplo com `html.escape`).
3. **Links por padrão:** cada linha de achado leva `Localizar →` com o `location` devolvido pela tool, exatamente como veio (ver "Links de localização"); achado agrupado leva um botão por elemento; `row nolink` só quando a tool não devolveu link. Linhas agregadas (contagens por pavimento, inferências) não têm link.
4. **Checagem de marcadores:** depois de preencher, confirme que não sobrou nenhum:

```python
import re
sobras = sorted(set(re.findall(r"\{\{[A-Z0-9_]+\}\}", html)))
assert not sobras, f"Marcadores não preenchidos: {sobras}"
```

5. **Escolha do formato:** com o HTML preenchido e conferido, apresente um resumo curto dos principais achados (com o método de cada seção) e pergunte o formato: **PDF**, **HTML** ou **os dois**, usando a ferramenta de perguntas com opções, se houver, ou uma pergunta direta. Sem acompanhamento do usuário, gere o PDF por padrão e informe que o HTML está disponível. Se pedirem o outro formato depois, reutilize o HTML já preenchido.
6. **HTML:** entregue o arquivo preenchido, sem marcadores, com nome que identifique o projeto e a data (`relatorio-nbr8160-nbr17076-<projeto>-<AAAA-MM-DD>.html`).
7. **PDF:** renderize o HTML com Chromium headless (Playwright com `python -I`, ou `chromium --headless --print-to-pdf=<saida.pdf> --no-pdf-header-footer file://<entrada.html>`), A4 com cores de fundo. Antes de entregar, converta as páginas em imagem e olhe cada uma (nenhum bloco cortado, cores presentes), extraia o texto (`pdftotext`) e confirme que não há `{{`/`}}` e que os links de localização estão presentes. Se não houver como gerar PDF, entregue o HTML e diga claramente que o PDF não pôde ser gerado e por quê.
8. **Entrega:** use o mecanismo de entrega disponível no ambiente do usuário (a pasta de saída do ambiente, quando houver, ou a ferramenta de envio de arquivos). Entregue apenas o(s) formato(s) escolhido(s), diga o nome e o local de cada arquivo e dê um resumo curto dos principais achados; não cole o relatório inteiro no chat.

## Erros de sessão

Se `SessionNotFound`, "Session not found or expired" ou `Connection closed`, chame `projects-list_sessions` de novo. Se o projeto mudou, confirme com o usuário e **refaça** as buscas (GUIDs de outro projeto não valem); se foi só expiração, os GUIDs continuam válidos. Se o servidor devolver erro de permissão ou de acesso, não tente contornar: informe qual verificação não pôde ser feita e registre a limitação no relatório.
