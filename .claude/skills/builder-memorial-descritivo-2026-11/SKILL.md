---
name: "builder-memorial-descritivo-2026-11"
description: Guia a criação de um memorial descritivo de projeto a partir de um projeto AltoQi Builder conectado via MCP. Pergunta ao usuário quais informações o memorial deve conter (por disciplina), consulta os dados reais no projeto via MCP, redige o texto técnico correspondente e entrega um arquivo docx ou pdf formatado. Use esta skill sempre que o usuário pedir para "gerar um memorial descritivo", "escrever o memorial do projeto", "montar o memorial técnico", ou variação equivalente. Não presuma uma estrutura fixa de seções — o roteiro do memorial nasce do que o usuário pedir em cada execução.
---

# Geração de memorial descritivo via MCP Builder

Conduz a criação de um memorial descritivo técnico a partir dos dados reais de um projeto Builder aberto. Cada memorial é montado do zero, a partir do que o usuário pedir na etapa de levantamento. Cada execução é independente.

## Princípios de operação

**Somente leitura.** Esta skill apenas consulta o projeto. Nunca altera, reprocessa nem corrige nada no Builder, e não usa tools de execução, de gravação ou de substituição de peças. Se algo no projeto parecer incorreto, isso aparece no memorial apenas como observação ou sugestão ao projetista, nunca como correção aplicada.

**Nomes das tools.** Os nomes de tools citados nesta skill podem aparecer no ambiente com prefixo de servidor ou sufixo de versão. Trate qualquer variação como equivalente ao nome base.

**Tools utilizadas:** `projects-list_sessions`, `builder-get_project_context`, `builder-get_discipline_properties`, `builder-search_elements`, `builder-search_electric_panels`, `builder-search_electric_circuits`, `builder-get_element_properties`, `builder-get_element_dimensioning`, `builder-get_element_pressure`, `builder-get_panel_properties`, `builder-get_panel_load_schedule`, `builder-get_circuit_properties`, `builder-get_duct_sizing_report`, `builder-search_ducts_problematic` e `mcp-get_command_status`.

**Comandos pendentes.** Se uma tool devolver um comando pendente, acompanhe com `mcp-get_command_status` até concluir. Pendência não é falha.

**Projeto não processado.** Se as buscas voltarem vazias ou sem resultados de cálculo (dimensionamento, quadro de cargas, relatórios), o projeto provavelmente não foi processado. Nesse caso, pare e peça ao usuário que processe o projeto no Builder; retome a coleta só depois da confirmação dele. Nunca processe o projeto por conta própria.

**Regra de ausência.** Só afirme que algo "não existe no projeto" depois de busca vazia em todos os pavimentos. Só afirme "dado não disponível via MCP" depois de abrir o elemento e confirmar que o campo não vem. Nunca conclua por ausência de evidência. O que não puder ser verificado vai para a seção de itens não realizados (Etapa 5).

## Pré-requisito: sessão ativa

1. Chame `projects-list_sessions`. Se vier vazio, peça para reabrir o projeto no Builder.
2. Guarde o `sessionId`.
3. Chame `builder-get_project_context` para obter pavimentos e disciplinas ativas.
4. Verificação inicial, antes de perguntar qualquer coisa ao usuário: com as disciplinas ativas, faça uma consulta leve que dependa de cálculo (por exemplo, `get_discipline_properties` de uma disciplina ativa, ou `search_electric_panels` sem filtro se houver Fiação). Se voltar vazia ou sem resultados de cálculo, aplique a regra "Projeto não processado" já neste ponto.

## Etapa 1 — Levantamento de requisitos com o usuário

Perguntar, nesta ordem, sempre do zero:

1. **Disciplina(s)** que o memorial deve cobrir — oferecer apenas as disciplinas ativas no projeto, obtidas no pré-requisito.
2. **Finalidade/destinatário** do documento (aprovação de prefeitura, cliente final, financiamento, ART/RRT, uso interno) — isso muda o tom e o nível de formalidade do texto.
3. **Nível de detalhe**, com conteúdo definido:
   - **Executivo:** contexto do projeto, premissas e critérios de projeto e quantitativos por pavimento, em texto corrido e tabelas curtas.
   - **Técnico completo:** tudo do executivo, mais tabelas de dimensionamento por elemento, quadro de cargas, situação do dimensionamento (se o usuário quiser) e demais dados do cardápio escolhidos.
4. **Quais informações específicas entram.** Oferecer como sugestão o cardápio de dados disponíveis por disciplina (Etapa 3) e deixar o usuário escolher itens + acrescentar pedidos livres que não estejam no cardápio. A seção "Premissas e critérios de projeto" é oferecida pré-marcada em toda disciplina; os quantitativos por pavimento também são sugeridos.
5. **Formato de saída** (docx ou pdf) — perguntar sempre, não presumir.
6. **Modelo de memorial de referência.** Perguntar se o usuário tem um memorial modelo (por exemplo, um template do escritório) para usar como referência de estrutura de seções e estilo de redação. Se o usuário anexar um, ler o documento e extrair dele a ordem de seções, títulos e tom de escrita — usar como ponto de partida, não como camisa de força; ajustar conforme o que foi definido nos itens 1 a 4. Se não houver modelo, seguir direto para a estruturação livre.

Não montar a estrutura de seções antes desta etapa terminar. A estrutura do memorial depende exclusivamente do que foi pedido nesta execução.

## Etapa 2 — Confirmar disciplinas ativas no projeto

Comparar a(s) disciplina(s) pedida(s) na Etapa 1 com as disciplinas ativas retornadas por `builder-get_project_context`. Se o usuário pedir uma disciplina não modelada no projeto aberto, avisar antes de prosseguir — não gerar seção com dado inexistente.

## Etapa 3 — Cardápio de dados disponíveis por disciplina (apoio à Etapa 1)

Referência usada para sugerir conteúdo ao usuário. Se algum item do cardápio não retornar dados no projeto, aplicar a regra de ausência.

Itens transversais, disponíveis para toda disciplina ativa:
- **Premissas e critérios de projeto:** parâmetros de cálculo da disciplina (`get_discipline_properties`), incluindo, quando houver, a norma de referência adotada.
- **Quantitativos por pavimento:** contagem dos elementos de cada tipo, a partir das buscas por pavimento.
- **Situação do dimensionamento:** quantidade de elementos por situação (Ok, Avisos, Erro) em cada sistema, a partir do filtro de status. Opcional, e mais indicado quando o destinatário é uso interno.

### Fiação (Elétrico/Telecom)
Geração/fotovoltaico (Gerador de energia, Módulo fotovoltaico, Inversor, Bateria); quadros — `search_electric_panels` sem filtro devolve o panorama dos quadros do projeto numa chamada, com tipo, pavimento e status de cada quadro (incluindo mensagens do próprio Builder, como "disjuntor menor do que o requerido pela concessionária" ou "dispositivo de proteção do gerador incompatível com a corrente de projeto"); circuitos (`get_panel_load_schedule`, `get_circuit_properties` — dimensionamento, DR/IDR, DPS, curto-circuito, FCA, queda de tensão, balanceamento de fases); telecom (utilization PT Telefone/PT Dados, network TV Cabo/Cabeamento/Lógica); iluminação de emergência. `get_discipline_properties(discipline: "Fiação - Elétrica")` traz premissas de cálculo citáveis: nomenclatura de fases, temperatura ambiente/solo, temperatura mín/média/máx para fotovoltaico.

### SPDA
Captor, Haste de aterramento, Captor pontual, Isolador e Barramento de equipotencialização (via `search_elements`). `get_discipline_properties(discipline: "SPDA")` retorna o **nível de proteção** e a **edição da norma de referência** adotada no projeto — citar direto no memorial, sem inferir.

### Hidráulico
Reservatórios (`search_elements` + `get_discipline_properties` — dias de reserva, volumes, consumo AF/AQ, reúso); redes de água fria/quente (Peça de utilização, Pressurizador, Válvula redutora de pressão via `search_elements` + `get_element_dimensioning`/`get_element_pressure`; condutos via `get_duct_sizing_report`; parâmetros de cálculo por rede via `get_discipline_properties` com "Hidráulico - Água fria", "Hidráulico - Água quente" e "Hidráulico - Alimentação"); aquecimento (Aquecedor de acumulação/passagem, Placa solar); alimentação predial e recalque (Alimentador predial, Bomba hidráulica, dados de NPSH).

### Sanitário
Esgoto (Aparelho sanitário, Ramal de ventilação); tratamento de esgoto (Caixa de gordura, Tanque séptico, Filtro anaeróbio, Sumidouro, Valas de filtração/infiltração); pluvial (Coletor pluvial, Filtro de água da chuva); recalque (Bomba para drenagem, Bomba jockey).

### Incêndio
Hidrante, Sprinkler, Extintor, Sinalização, Detecção e alarme, Bomba jockey e Bocal (via `search_elements`). Uma única chamada `get_discipline_properties(discipline: "Incêndio")` retorna hidrantes (critério, hidrantes simultâneos, pressão mínima), sprinklers (área de aplicação, densidade de projeto, nº de sprinklers, vazão estimada, risco da edificação), preventivo, NPSH, **e o reservatório técnico de incêndio com cálculo próprio** (volume inferior/superior, consumo diário, dias de reserva — separado do reservatório de consumo do Hidráulico).

### Gás
Peça de gás, Regulador primário/secundário, Alimentador de gás. `get_discipline_properties(discipline: "Gás")` traz o parâmetro de dimensionamento (ex.: GLP) e, quando aplicável, o bloco da central de GLP com número de recipientes e tabela de capacidade por tipo — esse dado vem do cálculo do projeto, não exige elemento físico de central modelado. Reguladores secundários podem ter mensagem do Builder do tipo "pressão disponível inferior à necessária", com os dois valores numéricos — bom insumo para comparação objetiva no memorial.

### Climatização
Evaporadora, Condensadora, Exaustor, Ventilador + `get_discipline_properties`, quando existir. Se a disciplina não retornar dados, tratar conforme a regra de ausência e informar o usuário.

## Etapa 4 — Coleta de dados via MCP

Para cada informação escolhida na Etapa 1, mapear para a tool correspondente e extrair o valor real:
- GUID sempre em duas etapas — `search_elements`/`search_electric_*` (busca leve) → tool de detalhe. GUIDs são usados apenas para encadear as consultas e nunca entram no documento.
- Mapeamento de tools de detalhe:
  - Elementos em geral (`search_elements`): `get_element_properties` (propriedades) e `get_element_dimensioning` (relatório de dimensionamento).
  - Conexões, quando houver dado de pressão: `get_element_pressure`.
  - Condutos (`application: Conduto`): `get_duct_sizing_report`.
  - Quadros (`search_electric_panels`): `get_panel_properties` e `get_panel_load_schedule`.
  - Circuitos: `search_electric_circuits` exige o quadro (GUID obtido em `search_electric_panels`); varrer quadro a quadro e depois usar `get_circuit_properties`.
  - Parâmetros de cálculo da disciplina: `get_discipline_properties`, usando os nomes de disciplina ou subdisciplina que a tool aceita (por exemplo "Hidráulico - Água fria").
- Consultas independentes (pavimentos ou tipos de elemento diferentes) podem ser feitas em paralelo. Buscar detalhe apenas dos itens que o usuário escolheu na Etapa 1.
- Quantitativos: contar os resultados das buscas por tipo e por pavimento, conferindo todos os pavimentos antes de fechar a contagem. Situação do dimensionamento: repetir a busca com o filtro `status` (Ok, Avisos, Erro) e contar.
- `search_elements` exige sempre `application`, `floor` e `discipline`: para cobrir o projeto, repetir a busca por tipo de elemento e por pavimento. `search_electric_panels` aceita busca sem filtro.
- Não usar `search_ducts_problematic` como fonte primária — usar `search_elements` com `status`.
- Nunca buscar `application: Conduto` sem `floor` específico; para cobrir o projeto todo, repetir a busca pavimento a pavimento.
- Filtro `network` não é confiável — confirmar via `get_element_properties` → `geral.rede`.
- Se o usuário pedir uma informação sem correspondência nas tools disponíveis, declarar isso explicitamente nesta etapa (não na redação final) e perguntar se o usuário quer fornecer o dado manualmente ou remover a seção. Se o dado não for fornecido, ele é registrado na seção de itens não realizados.
- Se uma tool devolver mensagem técnica (por exemplo, ausência de relatório), não a repassar ao documento: interpretar conforme "Projeto não processado" e "Regra de ausência".

## Etapa 5 — Estruturação do texto

Memorial descritivo é texto técnico corrido, não checklist:
- Terceira pessoa, tempo presente/futuro do projeto ("o sistema é composto por...", "o reservatório superior possui capacidade de...").
- Cada dado coletado entra como fato no texto, com o valor real — nunca aproximar ou inventar número.
- A ordem e o número de seções vêm do que foi definido na Etapa 1 (e, se houver, do modelo de referência) — não aplicar um sumário padrão de memorial se o usuário não pediu aquelas seções.

**Linguagem do documento.** O documento é lido pelo cliente. Ele nunca cita nomes de tools, servidores, "sessão", parâmetros nem mensagens técnicas das ferramentas. GUIDs não aparecem: elementos são identificados por nome, pavimento e tipo. A sigla "MCP" só pode aparecer para indicar origem de uma limitação, e sempre nas formas "dado não disponível via MCP" ou "não verificável via MCP". Mensagens e códigos do próprio Builder (por exemplo, "Erro P02") podem ser citados.

**Exceção fixa — contexto do projeto sempre abre o memorial.** Independente do que foi pedido na Etapa 1, a primeira seção do documento é sempre um bloco de contexto do projeto, montado a partir de `builder-get_project_context`: identificação do empreendimento, endereço/localização quando disponível, número de pavimentos e disciplinas modeladas. Isso não é opcional nem depende de o usuário ter pedido — é a âncora que situa o restante do texto.

**Quando usar tabela em vez de texto corrido.** Propriedades de dimensionamento de um elemento ou quadro (ex.: corrente de projeto, seção do cabo, disjuntor, DPS, DR por circuito) e quadro de cargas (`get_panel_load_schedule` — lista de circuitos com FCA, dV, potência) devem entrar como **tabela**, não descritos em prosa — são dados tabulares por natureza, com várias propriedades por elemento, e viram texto ilegível se narrados um a um. Usar prosa para descrever o sistema como um todo (o que ele é, como funciona, do que é composto) e tabela para o detalhamento técnico de cada componente. Reservatórios, redes e equipamentos únicos (ex.: um gerador, uma central de GLP) podem ficar em texto corrido; listas de múltiplos elementos do mesmo tipo (circuitos de um quadro, peças de utilização de um pavimento) vão para tabela.

**Itens não realizados.** Quando houver algo que não pôde ser verificado ou informado, o memorial termina com uma seção "Itens não realizados", em linguagem de cliente, sem mencionar tools. Cada item diz o que não foi verificado e por quê (por exemplo, "dado não disponível via MCP" ou "não verificável via MCP"). Se tudo foi verificado, a seção é omitida.

**Sugestões ao projetista.** Inconsistências observadas no projeto (por exemplo, mensagens de erro do Builder em quadros ou reguladores) podem ser registradas como observação, com a sugestão de correção dirigida ao projetista. O memorial nunca afirma que algo foi corrigido.

## Etapa 6 — Geração do arquivo

Antes de gerar, apresentar ao usuário o esboço do memorial: lista das seções na ordem em que entrarão, os dados que cada uma traz e as lacunas (itens que irão para "Itens não realizados"). Gerar o arquivo somente após a aprovação ou os ajustes do usuário.

Usar os recursos de geração de documentos docx ou pdf disponíveis no ambiente, conforme escolhido na Etapa 1, respeitando títulos, tabelas e numeração de seção do texto estruturado na Etapa 5.

## Etapa 7 — Entrega

Entregar o arquivo final ao usuário pelo mecanismo de entrega disponível no ambiente.

## Regras gerais

- Se a sessão cair (`SessionNotFound`/`Connection closed`), chamar `projects-list_sessions` de novo — GUIDs já capturados continuam válidos.
- O memorial fala só do projeto: sem comentário sobre a ferramenta, o método de construção ou versões.
