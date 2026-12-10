---
name: "builder-nbr5626-analise-2026-11"
description: "Audita a disciplina hidráulica (água fria, água quente, alimentação, reservatórios, recalque) de um projeto AltoQi Builder aberto via MCP, associando cada achado ao item da NBR 5626:2020 (que substitui a NBR 7198) e indicando se a verificação foi completa, por inferência ou por amostragem. Entrega relatório em PDF ou HTML, à escolha do usuário. Use para \"análise/relatório NBR 5626\", \"auditoria hidráulica\", \"conferência hidráulica\", \"checar o projeto contra a norma de água fria/quente\". Não pule etapas, mesmo se o pedido for parcial."
---

# Análise normativa do Builder (NBR 5626:2020) via MCP

Esta skill audita a disciplina hidráulica de um projeto Builder aberto, cruza os achados com a NBR 5626:2020 (não só com o que o Builder marca como "erro") e entrega um relatório no padrão AltoQi (fundo claro, acento laranja), em **PDF ou HTML, conforme a escolha do usuário no final**.

A skill é usada em projetos diferentes. Ela deve **cobrir todos os casos que um projeto hidráulico pode ter** (reservatórios de qualquer tipo, recalque, pressurização, água quente com aquecedor de passagem/acumulação/solar, recirculação, VRP, reúso etc.), mesmo que o Builder não consiga verificar todos. Para cada caso: se o projeto tem o elemento e a tool expõe o dado, verifique; se o projeto tem o elemento mas as tools não expõem o dado, registre como **"não verificável via MCP"**; se o projeto não tem o elemento, registre como **"não existe no projeto"**.

**Regra de evidência (não pular):** só afirme "não existe no projeto" quando a busca correspondente (em todos os pavimentos) voltou vazia, e só afirme "dado não disponível via MCP" quando você abriu o elemento/relatório e o campo não está lá. Nunca conclua por ausência de tentativa, nem porque "não apareceu neste projeto" implicaria que a verificação é inaplicável. Um dado que não veio em um projeto pode vir em outro: decida sempre pelo que a tool devolveu **neste** projeto.

**Atenção — a NBR 7198 não existe mais.** A NBR 5626:2020 cancelou e substituiu a NBR 7198:1993 e cobre água fria e água quente (água quente = seções 6.10 a 6.13). Nunca cite "NBR 7198".

**Cada relatório é independente.** Nunca compare com ou cite outro projeto/relatório.

## Rótulo de método e política de volume

Todo achado e cada seção declara o método (chip `{{METODO_CHIP}}` no achado, nota "Método" na seção):

- **Completa:** todos os elementos da classe foram avaliados, individualmente ou por um status/relatório que cobre todos. "Completa" vale para o que foi de fato verificado: ter lido só o status de uma classe não torna Completa a verificação de campos que só aparecem abrindo cada elemento; nesse caso diga "Completa para o status".
- **Por inferência:** conclusão deduzida de outros dados do modelo, não lida diretamente (ex.: autonomia estimada pela soma dos volumes e pelo consumo diário). Diga qual dado sustenta a dedução.
- **Por amostragem:** só parte dos elementos foi aberta. Informe "N de M", quais pavimentos/GUIDs e o critério. Não generalize a amostra para os demais.

**Política de volume.**

1. Classes pequenas (reservatórios, bombas, pressurizadores, aquecedores, VRP, placas solares, acumuladores, em geral até ~30 elementos): abra todos individualmente (Completa). Em pavimentos repetidos (tipo), passe por **todos** os pavimentos, pois erro humano pode existir em apenas um.
2. Classes grandes (condutos, peças de utilização): avalie **só os que o Builder marca com erro/aviso** (Completa para o status). Não abra relatório de todos os condutos.
3. Qualquer verificação que exija abrir elementos **fora do status de erro** (ex.: ficha de pressão de peças com status Ok, relatório de um conduto "superdimensionado") é **Por amostragem**: escolha ao menos um elemento por pavimento relevante, indique no relatório e não generalize.

Nunca chame de "conforme" ou "sem erros" algo verificado por inferência ou por amostragem; use "sem achado nos itens verificados" e diga quais foram.

## Segurança: somente leitura

Use só tools de leitura (`projects-list_sessions`, `builder-get_*`, `builder-search_*`, `builder-list_nodes_files`, `mcp-get_command_status`). **Não chame** `builder-execute_processing`, `builder-execute_replace_part`, `builder-save_nodes_file`, `builder-execute_nodes_file` na auditoria. Correções entram como **sugestão** para o projetista. Se o projeto parecer não processado (buscas vazias ou sem resultados de dimensionamento), avise o usuário; só reprocesse com confirmação explícita dele.

## Identificação do servidor e das tools

O nome da conexão e o prefixo das tools variam, e podem existir servidores Builder distintos. Não presuma nenhum nome. Identifique o servidor pelas tools que ele expõe (`projects-list_sessions`, `builder-get_project_context`, `builder-search_elements` etc.), qualquer que seja o prefixo. Se houver mais de um servidor com sessão ativa, pergunte qual usar e nunca misture `sessionId`/GUIDs. Antes de começar, confira quais tools existem; se alguma faltar, siga sem ela e liste a verificação em "Verificações não realizadas". Se uma tool devolver `commandId` Pending, acompanhe com `mcp-get_command_status` até Completed, Error ou Timeout; pendência não é falha.

**Links de localização (incluir sempre).** As buscas (`builder-search_elements`) e os detalhes devolvem um `location` (ou `link`) por elemento. Guarde-o junto do `guid` e use-o, **exatamente como veio**, no botão "Localizar →" de cada achado. Nunca monte, edite nem reescreva um link manualmente. Achado com vários elementos leva um botão por elemento (o botão sempre traz a palavra "Localizar", nunca o GUID nem parte dele: "Localizar →" quando é um único elemento; com vários, "Localizar 1 →", "Localizar 2 →" etc., na mesma ordem em que o texto do achado cita os elementos por nome e pavimento). Se a tool não devolveu link, use a linha `row nolink` e identifique o elemento por nome, pavimento e tipo.

## Escolha das seções (primeiro passo)

Antes de qualquer consulta ao projeto, pergunte ao usuário quais seções ele quer verificar, usando a ferramenta de perguntas com múltipla escolha, se houver, ou uma pergunta direta. Opções:

- **Seção 1:** reservatórios.
- **Seção 2:** tubulações/condutos.
- **Seção 3:** peças de utilização (pressão).
- **Seção 4:** bombeamento, recalque e pressurização.
- **Seção 5:** água quente.
- **Todas as seções (recomendado).**

Regras:

- Sem acompanhamento do usuário, ou sem resposta, verifique **todas** as seções.
- Os pré-requisitos (sessão, contexto do projeto, premissas de cálculo e levantamentos-base) rodam sempre, porque alimentam o Panorama.
- Execute só as consultas das seções escolhidas. A Seção 5 inclui a verificação de condutos e peças da rede de água quente mesmo que as Seções 2 e 3 não tenham sido escolhidas. Se a Seção 1 não foi escolhida, os cruzamentos que dependem do volume instalado dos reservatórios (por exemplo 6.7.2 na Seção 4) usam só as premissas de cálculo, e o que não puder ser cruzado é declarado.
- No relatório: remova as seções não selecionadas (com suas métricas e sugestões), declare no Panorama o **escopo da análise** (seções verificadas e seções não selecionadas) e liste cada seção não selecionada em "Verificações não realizadas" como "Seção N: não selecionada pelo usuário".
- Análise parcial nunca autoriza concluir que o projeto está conforme: use "sem achado nas seções verificadas" e diga quais foram. As métricas-resumo contam só as seções verificadas.
- Se o usuário pedir depois mais seções, execute só as que faltam, reaproveitando os dados já coletados, e atualize o relatório.

## Pré-requisito

1. `projects-list_sessions`; se vazio, peça para reabrir o projeto. Guarde o `sessionId` (todas as chamadas precisam dele). Se aparecer "Session not found or expired", liste as sessões de novo (o projeto pode ter sido trocado) e confirme com o usuário qual é o projeto.
2. `builder-get_project_context`: identificação, pavimentos (nomes **exatos**, com acentos e "°"; um nome aproximado devolve busca vazia), disciplinas.
3. `builder-get_discipline_properties(discipline: "Hidráulico")` e também das redes de água fria/quente quando disponíveis: consumo diário AF/AQ, número de dias de reserva, % do volume no reservatório inferior/superior/reúso, tempo de reposição, NPSH (altitude, temperatura), sub-redes, parâmetros de água quente (temperatura, tempo de recuperação, radiação). Vão para o bloco "Premissas de cálculo". Use o nome da disciplina com acentuação correta (UTF-8); um nome com codificação errada devolve "There is no discipline".

**Padrão de identificador:** busca leve com `builder-search_elements` (exige sessionId, application, floor, discipline; status opcional), que devolve `guid`, `status` e `location` de cada elemento, e detalhe com o `guid`. A busca vazia devolve "No elements found matching the specified criteria". O campo `network` pode voltar `null` e o filtro não é confiável: confirme a rede em `get_element_properties`. Itere pavimento a pavimento (um pavimento por chamada em condutos/peças, por causa do tamanho da resposta). Para volume grande, se o ambiente permitir, delegue varreduras a subagentes que devolvam tabelas compactas, **incluindo o `guid` completo e o `location` de cada achado**, para o relatório poder linkar.

**Condutos com erro:** use `builder-search_ducts_problematic` quando existir e retornar dados; se vier vazio/inconsistente, use `builder-search_elements(application: "Conduto", status: "Erro")` por pavimento. Detalhe com `builder-get_duct_sizing_report` (sessionId + guid).

## Linguagem do relatório (cliente)

O relatório é lido pelo cliente, não por quem opera a skill. Nunca cite nele nomes de tools, de servidores, "sessão", parâmetros ou mensagens técnicas das ferramentas (por exemplo "No sizing report found"). A sigla "MCP" só pode aparecer para indicar a origem de uma limitação, sempre na forma "dado não disponível via MCP" ou "não verificável via MCP". Descreva o fato no vocabulário do projeto: "dado não disponível via MCP para este elemento", "o projeto não parece ter sido processado", "verificação não realizada por indisponibilidade de recurso no ambiente de análise". Mensagens de status e códigos de erro do próprio Builder (por exemplo "Erro P02") podem ser citados como vieram. GUIDs não aparecem no texto do relatório: os elementos são identificados por nome, pavimento e tipo, e a navegação é feita pelo botão "Localizar".

## Panorama do projeto (obrigatório, no início do relatório)

Tipo de edificação, nº de pavimentos, disciplinas, reservatórios (inferior/superior/reúso, nº de células), recalque/pressurização, água quente (tipo de geração, recirculação), premissas de cálculo. Só com dados das tools. Inclua o escopo da análise (seções verificadas e não selecionadas).

## Seção 1 — Reservatórios

Varra todos os tipos de reservatório em **todos** os pavimentos: `Reservatório de concreto`, `Reservatório cilíndrico`, `Reservatório retangular` (sem filtro de status, pois são poucos). Para cada `guid`: `builder-get_element_properties` e `builder-get_element_dimensioning` (relatório de dimensionamento, mais rico que as propriedades).

**Como ler o relatório do reservatório:** consumo diário, dias de reserva, % do volume da edificação alocado ao reservatório (por localização: inferior/superior/reúso) e % que cabe a cada célula, volume da reserva técnica de incêndio (RTI) e o volume estimado, em que `volume estimado = RTI + consumo × dias × %edificação/100 × %localização/100`. Atenção: em `get_element_properties` o volume pode vir com o rótulo `volume_da_edificacao_m_dia`, que não é o consumo diário; confirme pelo dimensionamento. Compare volume efetivo instalado x volume estimado, e verifique o status de cada célula, inclusive "Não existe tubo ligado a esta conexão" (célula sem tubulação não garante autonomia) e "Peça superdimensionada/subdimensionada".

**Base normativa (confirmada):**
- 6.5.6.2: volume reservado ≥ 24 h de consumo normal. Compare (soma dos volumes úteis instalados − RTI) com o consumo diário. Método: Por inferência (soma de volumes + parâmetros), ou Completa se todas as células foram lidas.
- 6.5.6.3 (nota): na falta de outro critério, limitar o total a ~3 dias de consumo (teto recomendado, não mínimo).
- 6.5.6.5: reservatório elevado (superior) em dois ou mais compartimentos autônomos, exceto residência unifamiliar isolada. Conte as células e verifique se cada uma tem tubulação ligada (autonomia real). Uma única célula em edificação que não seja unifamiliar isolada é não conformidade confirmada.
- 6.5.6.7: reservatório inferior pode ser célula única se o superior cobrir a demanda durante a limpeza do inferior; avalie antes de apontar erro.
- 6.7.2: o reservatório deve ser reabastecido (volume diário) em prazo compatível com o tempo de reposição do projeto (≤ 6 h; ≤ 3 h em unifamiliar). Compare o tempo de reposição do projeto e a vazão do relatório do conduto de alimentação (consumo ÷ tempo = vazão necessária) com o diâmetro instalado. Se a vazão da bomba estiver disponível (Seção 4), compare também consumo ÷ vazão da bomba com o tempo de reposição.

**Boas práticas (declarar como tal):** proporção usual 60% inferior / 40% superior; extravasor e alarme de nível; registro individual por célula; reservatório de reúso sem participação (0%) é pendência de modelagem a mencionar.

## Seção 2 — Tubulações / condutos

Avalie condutos **com erro** em todos os pavimentos (política de volume nº 2). Para cada erro, `builder-get_duct_sizing_report`: diâmetro calculado, mínimo, peça sugerida e peça instalada. Separe por tipo de status:
- **Diâmetro inferior ao calculado** (subdimensionado) e **sem adaptador**: não conformidades de projeto a corrigir.
- **Diâmetro superior ao calculado:** é otimização/economia, **não violação normativa**. Reporte em bloco separado, só em contagem por pavimento, e abra o relatório de uma amostra (Por amostragem), indicando que o status cobre todos.

Em condutos de alimentação de reservatório, relacione com 6.7.2 (vazão = volume ÷ tempo de reposição) e em recalque com as horas de funcionamento do relatório. Onde houver "mínimo vs sugerido vs instalado", cite os três números.

**Base normativa (confirmada):** 6.7.1 (vazão por ponto explicitada em projeto); 6.9.2 (Q = K√P, K do fabricante); 6.8 e nota de 6.8.3 (limitar ruído e golpe de aríete; 3 m/s como referência de pico: reporte velocidades acima disso como atenção, não como erro absoluto). A edição 2020 não tem tabela de diâmetro mínimo nem método dos pesos; se o relatório do conduto expuser campos de "pesos", trate como parâmetro de cálculo do Builder, não como exigência do texto, e não recalcule pelo método antigo.

**Boas práticas:** não reduzir diâmetro no meio de trecho contínuo de prumada; evitar prumada abaixo de 3/4".

## Seção 3 — Peças de utilização (pressão)

1. Varra `Peça de utilização` por pavimento com `status: "Erro"` (todos os pavimentos). Para cada peça com erro: `builder-get_element_pressure` (tabela por trecho + resumo: pressão estática, dinâmica disponível, mínima necessária, perda total) e anote o motivo (ex.: "Pressão disponível (0,10) inferior à necessária (1,00)"). Completa para o status.
2. **Divergência status × ficha:** o status da busca pode estar desatualizado em relação à ficha de pressão, que pode ser calculada sob demanda; peças com status Ok podem apresentar pressão dinâmica negativa ou insuficiente na ficha (por exemplo em pavimentos baixos, garagens ou pontos mais distantes). Portanto, abra `get_element_pressure` também em uma amostra de peças com status Ok (ao menos uma por pavimento, priorizando pavimentos baixos e os de nível mais alto/mais distantes), rótulo **Por amostragem**, e se encontrar divergência reporte-a claramente, sugerindo que o projetista confira/reprocesse no Builder (a skill não reprocessa). Não generalize para as demais peças do pavimento.

**Base normativa (confirmada):** 6.9.3/6.9.4: pressão dinâmica ≥ 5 kPa (0,5 m.c.a.) em qualquer ponto da rede (exceto trechos verticais entre reservatório elevado e barrilete em sistema indireto); 6.9.2: ≥ 10 kPa (1,0 m.c.a.) no ponto de utilização; 6.9.5: pressão estática ≤ 400 kPa (40 m.c.a.); 6.9.7: sobrepressão por transiente até 200 kPa acima da pressão dinâmica de projeto. Para 6.9.5, só conclua se a ficha mostrar a pressão estática real do ponto; se a "tomada d'água" da ficha estiver poucos metros acima da peça, a ficha não permite concluir sobre o andar mais baixo: declare isso. Válvula de descarga: pressão mínima é a do fabricante (K), sem valor normativo genérico.

**Boas práticas:** VRP nos pavimentos baixos de prédios altos (verifique se `Válvula redutora de pressão` existe no projeto; busca vazia = não existe no projeto); curva de pressão do fabricante do metal.

## Seção 4 — Bombeamento, recalque e pressurização

Cubra **qualquer cenário de bombeamento** que o projeto tenha: recalque do reservatório inferior ao superior, pressurização (booster), bomba de reúso, bombas em paralelo ou em série. Varra `Bomba hidráulica` e `Pressurizador` em **todos** os pavimentos (Completa; busca vazia em todos = "não existe no projeto"). Para cada `guid` abra **sempre** `builder-get_element_properties` e `builder-get_element_dimensioning`, e deixe o que a tool devolver decidir o que verificar. Não presuma que os campos virão preenchidos nem que virão com erro: em um projeto podem vir completos, em outro parciais ou com código de erro (ex.: "Erro P02"), e o relatório de dimensionamento pode responder "No sizing report found for this element type".

**Cenário A — dados disponíveis (total ou parcialmente).** Para cada campo que vier preenchido, verifique:
- **Altura manométrica da bomba x altura mínima da rede** (ou ponto de funcionamento x curva): a bomba deve atender a altura mínima exigida pela rede. Informe os dois números e a folga.
- **Vazão de funcionamento x vazão mínima da rede:** a bomba deve entregar a vazão mínima. Cruze com 6.7.2: consumo diário ÷ vazão da bomba deve caber no tempo de reposição do projeto (≤ 6 h; ≤ 3 h em unifamiliar).
- **NPSH disponível x NPSH requerido** (6.5.11.6/6.5.11.7): se ambos vierem, exija disponível > requerido e informe a margem numérica (a margem de 0,5–1,0 m é boa prática de fabricante, não norma). Se vier só o requerido, ou só os parâmetros da disciplina (altitude, temperatura da água), não calcule o disponível sem cota de sucção e perda na sucção: registre o que falta. Se o disponível puder ser deduzido de dados do modelo, rótulo **Por inferência** e liste as hipóteses.
- **Potência, rendimento, modelo e status** (sub/superdimensionada, sem tubo ligado, conexão inválida): informativos ou pendências de modelagem, conforme o status que vier.

**Cenário B — campos com código de erro.** Registre o código (ex.: P02) e quais campos foram afetados, verifique os campos que vieram válidos e trate os demais como **"não verificável nesta ocorrência (erro Pxx)"**. Sugira que o projetista corrija a causa no Builder (ex.: modelo/curva da bomba não definido) e reexecute a análise.

**Cenário C — nenhum dado ou relatório.** Registre "dado não disponível via MCP para este tipo de elemento" com a evidência (resposta da tool) e liste em "Verificações não realizadas".

Também confira, independente do cenário: número de bombas por sistema, rede/uso de cada uma (Alimentação, recalque, pressurização, reúso), e se algum equipamento está sem tubo ligado (pendência de modelagem que invalida a conclusão sobre o sistema).

**Base normativa (confirmada):** 6.5.11.2: mínimo de duas bombas independentes em todo recalque/pressurização (uma só por sistema = não conformidade; conte por sistema, não só o total do projeto); 6.5.11.6 e 6.5.11.7: selecionar a bomba sem cavitação e considerar a perda na sucção para o NPSH disponível; 6.5.11.9: alternância de partida; 6.5.11.17: bloqueio por nível mínimo na sucção. Alternância e bloqueio por nível só são verificáveis se o Builder expuser o dado; senão, registre "dado não disponível via MCP" (após abrir o elemento) e trate como confirmação em campo.

**Boas práticas:** retenção e registro em ambos os lados da bomba; margem de NPSH conforme fabricante.

## Seção 5 — Água quente (6.10 a 6.13 da NBR 5626:2020)

Identifique o sistema de geração por busca em **todos** os pavimentos: `Aquecedor de passagem` (a gás, elétrico etc., inclusive os nomes de aplicação que o Builder usar), `Aquecedor de acumulação` (horizontal/vertical), `Placa solar`, e a existência de sub-rede de recirculação (`sub_redes` da disciplina de água quente). Busca vazia = "não existe no projeto".

- **Aquecedores:** abra **todos** individualmente (`get_element_properties`) mesmo em pavimentos-tipo (poucos dados por elemento): compare pontos simultâneos, potência efetiva e vazão entre unidades equivalentes e destaque qualquer unidade divergente (provável erro humano). Verifique status (sem tubo ligado, sub/superdimensionado). Se forem muitos (dezenas), e se o ambiente permitir, use subagentes para abrir todos e devolver tabela compacta.
- **Conduto e peça de água quente:** reaplique as Seções 2 e 3 (só erros), confirmando a rede em `geral.rede`.
- **Campos expostos:** as propriedades do aquecedor e as da disciplina de água quente podem não trazer isolamento térmico nem dispositivo contra escaldamento. Registre "dado não disponível via MCP" **somente após abrir esses elementos neste projeto**; se algum campo de isolamento, temperatura ou dispositivo de segurança vier preenchido, verifique-o contra os itens abaixo. A ausência do campo não prova que o projeto não tenha o item, e a conferência vai para planta/detalhamento.

**Base normativa (confirmada):** 6.10.4.3 (recurso de segurança intrínseca onde a água quente puder passar de 45 °C em uso corporal); 6.11.1 (dilatação térmica conforme norma de produto); 6.12.1 a 6.12.3 (isolamento térmico em toda a extensão do sistema de água quente); 6.6.5 (balanceamento do retorno quando coleta dois ou mais ramais; se `sub_redes` não define recirculação, registre que não há sub-rede de recirculação configurada); 6.13.1.5 (trecho horizontal de alimentação de água fria ao reservatório de água quente: sem isolamento e em material resistente à água quente a montante). Só reporte "não conformidade" de isolamento/escaldamento quando o modelo evidenciar a ausência; se o dado não é exposto, é "não verificável via MCP".

**Boas práticas:** evitar AF e AQ encostadas no mesmo shaft; espessura do isolante conforme fabricante (a norma exige isolamento, não fixa espessura).

## Honestidade normativa

Para cada seção declare a confiança da citação: **Confirmada** (itens acima, verificados no texto da NBR 5626:2020), **Boa prática, não normativa**, ou **Não verificada** (item citado de memória, sem confirmação; nesse caso diga isso e não invente número). Não cite item da norma que não esteja nesta skill sem verificar o texto.

## Lista de "Verificações não realizadas"

Ao final do relatório inclua um bloco com: (a) verificações que não puderam ser realizadas por indisponibilidade de recurso ou de dado no ambiente de análise (descreva a verificação omitida, sem citar nomes de ferramentas); (b) elementos que o projeto tem mas cujos dados não estão disponíveis via MCP (com a evidência: "campo X não disponível via MCP / Erro Pxx"); (c) verificações feitas **Por inferência** ou **Por amostragem**, com N de M e critério; (d) o que depende de confirmação em planta/campo.

## Geração do relatório (PDF ou HTML, escolha do usuário)

1. **Template.** Use `assets/template.html` como base (tema claro, acento laranja; não recrie o CSS; sem JavaScript nem recursos externos). Marcadores `{{...}}`: cabeçalho (`NOME_DO_PROJETO`, `DATA_DA_ANALISE`, `DISCIPLINAS`, `PAVIMENTOS`), `PANORAMA_TEXTO`, métricas `METRICA_n_*` (cor: `good`, `warning`, `danger` ou vazio), `RESERVATORIOS` e `RESERVA_TECNICA`, 5 seções (`Sn_TITULO`, `Sn_METODO`, `Sn_CONFIANCA`, `Sn_TEXTO`, `Sn_BASE_NORMATIVA`, `Sn_BOA_PRATICA`), linhas de achado (`ID`, `LOCAL`, `METODO_CHIP`, `ACHADO`, `LINK_LOCALIZACAO`), `SUGESTAO_1..3`, `PREMISSAS_DE_CALCULO` e `VERIFICACOES_NAO_REALIZADAS`. `METODO_CHIP` é `<span class="m c">Completa</span>`, `<span class="m i">Por inferência</span>` ou `<span class="m a">Por amostragem</span>`. Substitua todos; não deixe dado de exemplo nem referência a outro projeto. Os comentários `BLOCO` do template explicam o que duplicar ou remover; a nota de Método não pode ser removida. Se o template não estiver disponível, monte o HTML no mesmo padrão e avise o usuário.
2. **Textos do cliente:** impessoais, sem primeira pessoa e sem comentários de bastidor; hipóteses rotuladas como "hipótese a confirmar"; escape `&`, `<`, `>` do texto vindo das tools (por exemplo com `html.escape`).
3. **Links por padrão:** cada linha de achado leva um botão `Localizar →` com o `location` devolvido pela tool para aquele elemento, exatamente como veio (ver "Links de localização"). Linhas agregadas (contagens por pavimento, conclusões por inferência) não têm link.
4. **Checagem de marcadores:** depois de preencher, confirme que não sobrou nenhum:

```python
import re
sobras = sorted(set(re.findall(r"\{\{[A-Z0-9_]+\}\}", html)))
assert not sobras, f"Marcadores não preenchidos: {sobras}"
```

5. **Escolha do formato:** com o HTML preenchido e conferido, apresente um resumo curto dos principais achados (com o método de cada seção) e pergunte o formato: **PDF**, **HTML** ou **os dois**, usando a ferramenta de perguntas com opções, se houver, ou uma pergunta direta. Sem acompanhamento do usuário, gere o PDF por padrão e informe que o HTML está disponível. Se pedirem o outro formato depois, reutilize o HTML já preenchido.
6. **HTML:** entregue o arquivo preenchido, sem marcadores, com nome que identifique o projeto e a data (`relatorio-nbr5626-<projeto>-<AAAA-MM-DD>.html`).
7. **PDF:** renderize o HTML com Chromium headless (Playwright com `python -I`, ou `chromium --headless --print-to-pdf=<saida.pdf> --no-pdf-header-footer file://<entrada.html>`), A4 com cores de fundo. Antes de entregar, converta as páginas em imagem e olhe cada uma (nenhum bloco cortado, cores presentes), extraia o texto (`pdftotext`) e confirme que não há `{{`/`}}` e que os links de localização estão presentes. Se não houver como gerar PDF, entregue o HTML e diga claramente que o PDF não pôde ser gerado e por quê.
8. **Entrega:** use o mecanismo de entrega disponível no ambiente do usuário (a pasta de saída do ambiente, quando houver, ou a ferramenta de envio de arquivos). Entregue apenas o(s) formato(s) escolhido(s), diga o nome e o local de cada arquivo e dê um resumo curto dos principais achados; não cole o relatório inteiro no chat.

## Erros de sessão

Se uma chamada retornar `SessionNotFound`, "Session not found or expired" ou `Connection closed`, chame `projects-list_sessions` de novo. Se o projeto aberto mudou, confirme com o usuário e **refaça** as buscas (GUIDs de outro projeto não valem); se foi só expiração da mesma sessão, os GUIDs continuam válidos. Se o servidor devolver erro de permissão ou de acesso, não tente contornar: informe qual verificação não pôde ser feita e registre a limitação no relatório.
