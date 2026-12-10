---
name: "builder-nbr5410-analise-2026-11"
description: "Roda uma auditoria completa da disciplina elétrica de um projeto AltoQi Builder conectado via MCP (residencial, comercial e áreas comuns), verificando condutos e conexões de teto, quadros e centro de carga, divisão de circuitos e distribuição de pontos, IDR/DR, DPS, curto-circuito, FCA, queda de tensão, seções mínimas, coordenação, previsão de cargas, áreas comuns e balanceamento de fases, associando cada achado ao item da NBR 5410 (ou NBR 16690) ou marcando-o como boa prática, e gera um relatório HTML no padrão AltoQi. Use sempre que o usuário pedir \"análise normativa do Builder\", \"relatório NBR 5410\", \"auditoria elétrica do projeto\", \"verificação do projeto elétrico\", \"dashboard de conformidade\", \"boas práticas do projeto elétrico\" ou qualquer variação que cruze dados do MCP Builder com a NBR 5410. Não pule etapas mesmo que o usuário peça só uma parte."
---

# Verificação de projeto elétrico predial (NBR 5410 + boas práticas) via MCP Builder

Esta skill audita a disciplina elétrica de um projeto Builder aberto, cruza os achados com o texto da NBR 5410 (não apenas com o que o Builder classifica como "erro"), separa claramente **exigência normativa** de **boa prática de engenharia**, e entrega um relatório HTML no padrão AltoQi a partir do template embutido no fim deste arquivo.

**Escopo de edificação:** residencial (unifamiliar e multifamiliar), comercial (salas, lojas, escritórios) e áreas comuns/condomínio (iluminação, bombas, elevadores, garagem, entrada de energia). Industrial e média tensão estão fora do escopo — se aparecerem, registre como "fora do escopo desta verificação".

**Regra de evidência (não pular):** só afirme "não existe no projeto" quando a busca correspondente (em todos os pavimentos) voltou vazia, e só afirme "dado não disponível via MCP" depois de abrir o elemento/relatório e o campo não estar lá. Nunca conclua por ausência de tentativa. Decida sempre pelo que a tool devolveu **neste** projeto: um dado que não veio em um projeto pode vir em outro.

**Princípio central: o `Status: Ok` do Builder cobre só dimensionamento (seção, corrente, queda de tensão). Ele não cobre divisão normativa de circuitos, distribuição de pontos, posição do quadro, congestionamento de conexões no teto, proteção IDR/DR, previsão mínima de cargas, reserva de quadro nem balanceamento de fases. Rodar só os checks de "erro" do Builder e parar ali é uma análise incompleta — sempre complete as 7 seções abaixo.**

**Cada relatório é independente.** Nunca referencie, compare com, ou cite achados de uma análise anterior de outro projeto — mesmo que você tenha rodado a skill antes na mesma conversa. Sem "diferente do projeto anterior" ou qualquer linguagem comparativa.

**Se o projeto tiver geração fotovoltaica (inversor, string box, arranjo FV):** a NBR 5410 cobre só o lado CA (depois do inversor). O lado CC (módulos, strings, string box/caixa de junção) é regido pela **NBR 16690**. Não cite item de 5410 pra achado em circuito CC.

**Outras normas que podem aparecer:** iluminação de emergência (NBR 10898 e instrução técnica do Corpo de Bombeiros local), SPDA (NBR 5419), padrão de entrada (norma da concessionária). Quando um achado cair nelas, cite a norma correta ou marque como "fora da NBR 5410" — nunca force um item da 5410.

## Segurança: somente leitura

O projeto analisado é, em geral, um projeto real do usuário. A auditoria **só usa tools de leitura** (`projects-list_sessions`, `builder-get_*`, `builder-search_*`, `builder-list_nodes_files` e `mcp-get_command_status`).

As tools abaixo **alteram o projeto** e não devem ser chamadas durante a auditoria, a menos que o usuário peça explicitamente depois de ver o relatório:

- `builder-execute_processing` (reprocessa o projeto)
- `builder-execute_replace_part` (troca peças)
- `builder-save_nodes_file` e `builder-execute_nodes_file` (rotinas Nodes que podem alterar o desenho)

Correções entram no relatório como **sugestão** para o projetista aplicar ou autorizar, nunca como ação automática.

**Projeto não processado:** se as buscas voltarem vazias, sem resultados de dimensionamento ou claramente desatualizadas, avise o usuário que o projeto pode não ter sido processado. Não reprocesse por conta própria: `builder-execute_processing` altera o projeto. Só a chame com confirmação explícita do usuário, restrita à disciplina `Fiação`, e sem ligar `sizingCircuits`, `layWiring` ou `balancePhases`, a menos que ele peça cada uma.

## Linguagem do relatório (cliente)

O relatório é lido pelo cliente, não por quem opera a skill. Nunca cite nele nomes de tools, de servidores, "sessão", parâmetros ou mensagens técnicas das ferramentas (por exemplo "No sizing report found"). A sigla "MCP" só pode aparecer para indicar a origem de uma limitação, sempre na forma "dado não disponível via MCP" ou "não verificável via MCP". Descreva o fato no vocabulário do projeto: "dado não disponível via MCP para este elemento", "o projeto não parece ter sido processado", "verificação não realizada por indisponibilidade de recurso no ambiente de análise". Mensagens de status e códigos de erro do próprio Builder (por exemplo "Erro P02") podem ser citados como vieram. GUIDs não aparecem no texto do relatório: os elementos são identificados por nome, pavimento e tipo, e a navegação é feita pelo botão "Localizar". Isso vale também para o campo `{{PANORAMA_TEXTO}}`, para as notas de método e para as sugestões de correção.

## Etapa 0 — Premissas que só o usuário sabe (perguntar uma vez, no início)

Algumas verificações dependem de condições ou critérios que o modelo do Builder não informa. Pergunte de uma vez (AskUserQuestion, se disponível), e se o usuário não souber, siga com o valor padrão indicado e registre isso nas premissas do relatório (para as perguntas 1–4 sem padrão, marque os itens dependentes como **Dado incompleto**):

1. **Tipo de edificação/uso** de cada pavimento (habitação, comercial, área comum) — define se valem as regras do capítulo 9.5 (locais de habitação) e a alínea (d) ou (e) do IDR.
2. **Origem da alimentação:** rede pública de BT (limite de queda 5%) ou transformador próprio/gerador (7%).
3. **Exposição a surtos:** alimentação por linha aérea? Região com mais de 25 dias de trovoada/ano (AQ2)? — define obrigatoriedade de DPS.
4. **Esquema de aterramento** adotado (TN-S, TN-C-S, TT), se não estiver modelado.
5. **Critérios de projeto do escritório** (boas práticas, não normativos). Padrões se o usuário não informar:
   - máximo de **eletrodutos chegando numa mesma caixa/conexão de teto**: **4**;
   - máximo de **pontos por circuito de TUG**: **10**; de **iluminação**: **15**;
   - potência máxima por circuito: **TUG 1.500 VA em 127 V / 2.500 VA em 220 V**; **iluminação 1.200 VA em 127 V / 2.000 VA em 220 V**;
   - tolerância de **afastamento do quadro em relação ao centro de carga**: **30%** da dimensão da área atendida.

As respostas vão para o bloco "Premissas da verificação" do relatório. Premissa não informada aparece lá como "Não informado" ou "Padrão da skill".

## Panorama do projeto (obrigatório, no início do relatório)

Antes das seções de achado, escreva um bloco de contextualização: tipo de edificação, presença de geração fotovoltaica, número de pavimentos, disciplinas modeladas, quantidade de quadros elétricos e hierarquia geral de alimentação (quem alimenta quem). Isso vem de `builder-get_project_context`, de `builder-search_electric_panels` sem filtro (cada quadro com `application` e `floor`), das respostas da Etapa 0 e da árvore de quadros que o usuário fornecer — não invente dado que não veio de uma dessas fontes.

## Pré-requisito: sessão ativa

1. Chame `projects-list_sessions`. Se vier vazio, peça ao usuário para reabrir o projeto no Builder e tente de novo — sessão pode cair no meio de uma análise longa, isso é normal.
2. Guarde o `sessionId` — ele nunca é injetado automaticamente, todas as chamadas abaixo precisam dele.
3. Chame `builder-get_project_context` para saber identificação do prédio, pavimentos e disciplinas ativas numa única chamada.

**Atenção:** as tools `builder-get_project_disciplines` e `builder-get_project_floors` existem, mas suas descrições estão trocadas entre si — não confie em nenhuma das duas. Use sempre `builder-get_project_context`.

**Padrão de identificador:** todo conduto, quadro, circuito e elemento é identificado por **GUID**, sempre em duas etapas — primeiro uma tool de busca (`builder-search_*`), depois a tool de detalhe (`builder-get_*_properties` / `builder-get_*_report`) com esse `guid`. Nunca invente ou reaproveite um `guid` de outro projeto.

**Links de localização (incluir sempre).** As tools devolvem um link por item (`link`, `location`, `link_localizacao_elemento` ou o link embutido na coluna "Circuito" do quadro de cargas). Guarde-o junto do `guid` e use-o, **exatamente como veio**, no botão "Localizar →" de cada achado. Nunca monte, edite nem reescreva um link manualmente. Achado que agrupa vários elementos leva um botão por elemento: o botão sempre traz a palavra "Localizar", nunca o GUID nem parte dele; "Localizar →" quando é um único elemento e, com vários, "Localizar 1 →", "Localizar 2 →" etc., na mesma ordem em que o texto do achado cita os elementos por nome e pavimento. Se a tool não devolveu link para o item, use a linha sem link da biblioteca de blocos e identifique o item por nome, pavimento e tipo.

**Coordenadas:** `builder-get_element_properties` devolve as coordenadas X, Y, Z do elemento. As verificações geométricas desta skill (conexões no teto, centro de carga, dispersão de pontos) dependem disso. Na primeira chamada, confira em que unidade as coordenadas vêm (m, cm) e de onde vem a cota Z (absoluta ou relativa ao piso do pavimento) antes de calcular qualquer distância.

**Volume de chamadas:** as verificações geométricas exigem abrir muitos elementos. Em projetos com pavimentos-tipo, analise um pavimento-tipo completo e declare no relatório que os demais foram considerados equivalentes (confirmando pelo load schedule que os quadros são idênticos). Em pavimentos únicos (térreo, cobertura, subsolo), analise todos.

## Seção 1 — Condutos e conexões

### 1.1 Condutos com erro de dimensionamento

Para cada pavimento, chame `builder-search_ducts_problematic` com `floor` e `discipline: "Fiação - Elétrica"` (ambos obrigatórios). Para cada `guid` retornado, chame `builder-get_duct_sizing_report` para obter taxa de ocupação real vs. limite e a peça sugerida.

**Base normativa:** NBR 5410, item 6.2.11.1.6-a — taxa de ocupação máxima da área útil do eletroduto: 53% para 1 condutor, 31% para 2, 40% para 3 ou mais. Confirme qual se aplica ao caso antes de citar.

### 1.2 Limite de condutos por conexão no teto

Caixa de teto com muitos eletrodutos chegando é difícil de executar (a laje fica enfraquecida no ponto, a caixa não comporta as entradas e as emendas ficam congestionadas). O Builder não acusa isso como erro.

1. Para cada pavimento, chame `builder-search_elements` com `discipline: "Fiação"` e `application: "Caixa de passagem de fiação"`; repita com `application: "Conexão"` (nós de conduto) e com `"Caixa"`. Use o que o projeto realmente modelou — na primeira resposta, veja em qual dessas categorias aparecem as caixas de teto (octogonais, de luz).
2. Para cada caixa/conexão, chame `builder-get_element_properties` e identifique as de **teto** pela cota Z (no nível do forro/laje do pavimento) ou pelo nome da peça ("octogonal", "teto", "laje").
3. Conte quantos eletrodutos chegam em cada caixa de teto. Se as propriedades da caixa listarem os condutos conectados, use essa lista. Se não listarem, busque os condutos do pavimento (`builder-search_elements` com `application: "Conduto"`) e conte os que têm uma extremidade na coordenada da caixa (tolerância de 5 cm).
4. Compare com o limite da Etapa 0 (padrão: 4). Caixa acima do limite = **Atenção**; exatamente no limite em várias caixas seguidas de um mesmo trecho = registre como **Boa prática** (rever traçado).
5. Ao sugerir correção, indique as alternativas usuais: redistribuir o traçado criando caixas de passagem intermediárias, descer parte dos condutos pela parede/piso, ou reagrupar pontos de forma que menos circuitos passem pela mesma caixa.

Se nem a lista de condutos conectados nem as coordenadas estiverem disponíveis, registre como **Dado incompleto** — não estime pela planta.

**Base normativa:** a NBR 5410 não fixa número máximo de eletrodutos por caixa — é **Boa prática**/critério construtivo. Relacionados (citar só se confirmados na sessão): o item 6.2.11.1.6 limita trechos contínuos sem caixa e o número de curvas entre caixas; o item 6.2.11.1.5 trata da ocupação de condutores. Se aparecerem trechos longos sem caixa ou excesso de curvas, reporte como achado separado com essas referências marcadas como "Não verificada" até confirmar.

## Seção 2 — Quadros (dimensionamento, centro de carga, DPS, curto-circuito, reserva, aterramento)

Chame `builder-search_electric_panels` — sem filtro pra montar o panorama completo, ou com `status: "Erro"` pra ir direto aos que têm erro próprio. Filtros úteis: `application` (`Entrada de serviço`, `Quadro de distribuição`, `Transformador`, `Gerador de energia`, `Quadro de medição`, `Quadro transformador`, `Quadro de transferência`, `Inversor`, `Caixa de junção`, `Controlador de carga`, `Rack`, `Ponto de consolidação`, `Entrada telefônica`, `Quadro telefônico`), `floor`, `network`, `scheme`. **Use `application: "Inversor"` ou `"Caixa de junção"` pra isolar os quadros do lado CC fotovoltaico (NBR 16690).** Para cada `guid`, chame `builder-get_panel_properties` pra pegar o `Status` real e, quando houver erro, corrente de projeto vs. corrente do cabo e se o disjuntor foi calculado.

**Base normativa (dimensionamento do alimentador):** NBR 5410, item 6.2.5 (capacidade de condução de corrente), um dos critérios obrigatórios de 6.2.6.1.2.

**Integridade do modelo:** quadro com `Alimentador: <Nenhum>` ou potência zerada não é erro normativo, é gap de modelagem — o "Ok" do Builder ali é um Ok vazio. Reporte como "Integridade de modelo".

### 2.1 Centro de carga do quadro de distribuição

Quadro longe do centro de carga alonga os circuitos, aumenta a queda de tensão e o consumo de cabo e eletroduto. Faça para cada quadro de distribuição terminal (o que alimenta pontos de utilização; não para quadros gerais/de medição):

1. **Posição do quadro:** coordenadas X, Y do quadro (por `builder-get_panel_properties`, ou `builder-search_elements` com `application: "Quadro de distribuição"` + `builder-get_element_properties`).
2. **Pontos atendidos:** pontos de utilização (tomadas, luminárias, equipamentos) dos circuitos desse quadro, com coordenadas e potência. Se as propriedades do elemento informarem o circuito/quadro a que o ponto pertence, use isso. Se não, e houver um único quadro terminal no pavimento/unidade, use todos os pontos elétricos daquele pavimento/unidade. Se houver vários quadros no mesmo pavimento e não for possível associar ponto a quadro, registre **Dado incompleto**.
3. **Centro de carga** = média ponderada pela potência: `Xc = Σ(Pᵢ·Xᵢ)/ΣPᵢ`, `Yc = Σ(Pᵢ·Yᵢ)/ΣPᵢ`. Calcule com um script, não de cabeça.
4. **Afastamento relativo** = distância(quadro, centro de carga) ÷ maior dimensão do retângulo que envolve os pontos atendidos. Acima da tolerância da Etapa 0 (padrão 30%) → **Boa prática** (considerar reposicionar). Se, além do afastamento, os circuitos desse quadro tiverem dV terminal acima de ~3% (item 3.7), suba para **Atenção** e cite os circuitos.
5. **Pondere o contexto antes de recomendar mudança:** o quadro também precisa ficar em local acessível, fora de banheiros e áreas molhadas, e perto da prumada/entrada do alimentador. Mencione esses fatores na recomendação; nunca sugira mover o quadro para dentro de banheiro, box ou local de difícil acesso.
6. Cargas grandes e isoladas (chuveiro, ar-condicionado) puxam o centro de carga — diga isso quando for o caso, porque mover o quadro na direção delas raramente compensa.

**Base normativa:** a NBR 5410 não fixa a posição do quadro em relação ao centro de carga — é **Boa prática**. A localização em local acessível e as restrições de instalação em locais com banheira/chuveiro (seção 9.1) são normativas; cite só se confirmadas na sessão.

Inclua no relatório, por quadro: posição do quadro, centro de carga calculado, distância e afastamento relativo.

### 2.2 DPS

Procure **Proteção → DPS → Classe/Grupo/Peça**. Se vier `Nenhuma`/`Nenhum`, não assuma erro automaticamente.

**Base normativa (DPS):** NBR 5410, item 5.4.2.1 — DPS obrigatório quando a edificação é alimentada total ou parcialmente por linha aérea E está em região AQ2 (mais de 25 dias de trovoada/ano), ou quando há parte exposta a descarga direta (AQ3). Sem essas condições confirmadas na Etapa 0, declare como **Dado incompleto**. Ausência de DPS com condição não confirmada vira **Boa prática** (recomendar DPS no quadro de entrada mesmo assim é prática corrente). Dimensionamento técnico (classe, In, Iimp, conexão) está em 6.3.5 — não avalie In/Iimp sem esse detalhamento.

### 2.3 Curto-circuito

Compare a corrente de curto-circuito presumida (`Corrente de curto-circuito individual/total`, geralmente na Entrada de Serviço) com a capacidade de interrupção (kA) do disjuntor instalado em cada quadro.

**Base normativa (curto-circuito):** NBR 5410, item 5.3.5.1 — determinar a corrente de curto presumida nos pontos necessários; item 5.3.5.5 — capacidade de interrupção ≥ corrente de curto presumida no ponto, e I²t deixado passar ≤ K²S² do cabo. Só compare quando tiver os dois números.

### 2.4 Espaço de reserva no quadro

A partir do `builder-get_panel_load_schedule`, conte os circuitos de cada quadro de distribuição e os circuitos/espaços marcados como `Reserva`.

**Base normativa (reserva):** NBR 5410, item 6.5.4.7 (Tabela 59) — espaço de reserva para ampliação conforme o número de circuitos efetivamente disponível: até 6 circuitos → 2 espaços; 7 a 12 → 3; 13 a 30 → 4; acima de 30 → 15%. Confirme o item/tabela na sessão antes de marcar como "Confirmada"; caso contrário use o nível "Não verificada".

### 2.5 Aterramento e equipotencialização

Use `builder-search_elements` com `discipline: "Fiação"` ou `"SPDA"` e `application: "Barramento de equipotencialização"` e `"Haste de aterramento"` em cada pavimento relevante (normalmente o térreo/entrada). Verifique se existe BEP/BEL modelado e se o quadro de entrada tem condutor de proteção (PE) definido.

**Base normativa (aterramento):** NBR 5410, item 6.4.2.1 (equipotencialização principal) e 6.4.3 (condutores de proteção). Ausência no modelo pode ser apenas omissão de modelagem — reporte como **Dado incompleto** se não houver como confirmar no projeto.

## Seção 3 — Circuitos (divisão, distribuição de pontos, IDR, seções, coordenação, FCA, queda de tensão)

Chame `builder-get_panel_load_schedule` com o `guid` de cada quadro — lista todos os circuitos com status individual, FCA, dV e potência, e é a fonte única pra esta seção e para a Seção 7. **O status do quadro nunca propaga o erro de um circuito específico** — é um fato estrutural da ferramenta. Chame de "circuito com erro", não "circuito escondido". Se a tabela trouxer identificador utilizável, reaproveite; só recorra a `builder-search_electric_circuits` (filtro `panelGuid` obrigatório) quando (a) precisar do `guid` para `get_circuit_properties` e ele não vier no load schedule, ou (b) quiser isolar circuitos CC com `scheme: "CC"`.

### 3.1 Divisão dos circuitos

Verifique, quadro a quadro, se a instalação está dividida em circuitos suficientes e separados por função:

- **Iluminação separada de tomadas** — NBR 5410, item 4.2.5.5: circuitos terminais individualizados por função; iluminação e tomadas em circuitos distintos.
- **Exceção de habitação** — item 9.5.3: admite iluminação e tomadas no mesmo circuito sob condições de corrente (≤16 A), só em locais de habitação; não vale para áreas comuns/de serviço (zeladoria, portaria, garagem).
- **Equipamentos de corrente nominal acima de 10 A em circuito independente** (chuveiro, torneira elétrica, ar-condicionado, forno, aquecedor) — item 9.5.3. Circuito de TUE com mais de um equipamento desse porte = **Não conformidade**.
- **Tomadas de cozinha, copa, área de serviço e lavanderia em circuitos exclusivos**, sem atender outros cômodos — item 9.5.3. Detecte pelo nome do circuito e, quando possível, pela localização dos pontos (3.2).
- **Cada unidade autônoma atendida só pelo seu próprio quadro**: circuito de um apartamento/sala que alimenta ponto em outra unidade ou na área comum = **Não conformidade** de projeto (medição e seccionamento incorretos); confirme pela localização dos pontos antes de reportar.
- **Boa prática:** unidades com área maior devem ter mais de um circuito de iluminação, para que um defeito não deixe toda a unidade no escuro; em áreas comuns, iluminação de escadas/circulação em circuito próprio, separado de garagem e de áreas externas.
- **Boa prática:** quantidade de circuitos coerente com o porte da unidade — unidade residencial com um único circuito de TUG para todos os cômodos secos, ou quadro com circuitos muito desiguais em carga, merece revisão.
- Erros de "esquema incompatível com o circuito" são de configuração de modelagem — reporte como **Integridade de modelo**, sem forçar base normativa.

Os itens 9.5.3 e o desdobramento em alíneas devem ser confirmados na sessão antes de sair como "Confirmada".

### 3.2 Distribuição dos pontos por circuito

Verifique se os pontos estão bem distribuídos entre os circuitos, não apenas se o circuito passa no dimensionamento:

1. **Quantidade e potência por circuito:** do load schedule, pegue a potência total e, se houver, a quantidade de pontos por circuito (muitas vezes o quadro de cargas traz colunas de quantidade por potência unitária — ex.: 6×100 VA + 3×600 VA). Se a quantidade não vier, conte pelos elementos do pavimento cujas propriedades indiquem o circuito.
2. **Compare com os limites da Etapa 0** (padrão: TUG até 10 pontos e 1.500 VA em 127 V / 2.500 VA em 220 V; iluminação até 15 pontos e 1.200 VA em 127 V / 2.000 VA em 220 V). Acima do limite = **Boa prática** (redividir), ou **Atenção** se o circuito também estiver com corrente de projeto acima de ~80% da corrente nominal do disjuntor ou com dV terminal acima de ~3%.
3. **Desequilíbrio entre circuitos do mesmo tipo no mesmo quadro:** se um circuito de TUG tem mais que o dobro da potência de outro do mesmo quadro, sugira rebalancear.
4. **Dispersão geográfica:** com as coordenadas dos pontos de cada circuito, verifique se o circuito atende uma região contígua. Sinais de má distribuição: circuito que atende cômodos em lados opostos da unidade pulando cômodos atendidos por outro circuito; circuito com pontos em pavimentos diferentes (fora de escadas/prumadas); circuitos que se cruzam repetidamente. Reporte como **Boa prática** (aumenta comprimento de cabo, queda de tensão e congestiona eletrodutos — cruza com 1.2).
5. **Circuitos subutilizados:** circuito de TUG/iluminação com 1 ou 2 pontos de baixa potência, quando poderia ser agrupado com vizinho do mesmo tipo e cômodo, vira **Boa prática** (economia de disjuntor e espaço no quadro) — exceto quando a separação é exigida por 3.1.

**Base normativa:** a NBR 5410 não fixa número máximo de pontos nem potência máxima por circuito além do que decorre do dimensionamento (6.2.5, 5.3.4) e da divisão por função (4.2.5.5, 9.5.3) — os limites desta subseção são **Boa prática**/critério do escritório e devem aparecer assim no relatório, com o valor adotado.

### 3.3 Proteção IDR (DR)

O achado mais fácil de pular e o mais grave. **Não aparece em nenhum status agregado.**
1. Para cada circuito de uso específico (chuveiro, ar-condicionado, aquecedor) e cada circuito de tomada em cozinha, copa, área de serviço, lavanderia, banheiro, garagem ou área externa — identificados pelo nome/uso no load schedule — chame `builder-get_circuit_properties`. **Não existe filtro por "área molhada"**; é sempre inferido pelo nome/uso.
2. Procure **Proteção → Proteção IDR → Esquema**. `Dispensar` ou `Nenhum` = ausência de DR no circuito.
3. Confira também `builder-get_panel_properties` do quadro — o IDR existe nos dois níveis (geral no quadro vs. por circuito). Reporte os dois.
4. Mesmo padrão em vários quadros idênticos (pavimento-tipo) = configuração padrão do projeto, não falha isolada.
5. TUG de escritório comum fora das categorias acima sem IDR é informação neutra.

**Base normativa (IDR):** NBR 5410, item 5.1.3.2.2 — DR ≤30 mA obrigatório em: (a) circuitos que sirvam locais com banheira ou chuveiro; (b) tomadas em áreas externas; (c) tomadas internas que possam alimentar equipamento externo; (d) em locais de habitação, circuitos de cozinha, copa-cozinha, lavanderia, área de serviço, garagem e demais dependências internas molhadas; (e) em edificações não residenciais, tomadas nesses mesmos locais. Reporte ausência nesses casos como **Não conformidade**. Exceção: pontos de iluminação a 2,50 m ou mais de altura ficam fora da alínea (d).

**Boa prática (IDR):** evitar muitos circuitos sob um único DR geral (disparos indesejados por correntes de fuga somadas); preferir DR por grupo de circuitos.

### 3.4 Seção mínima dos condutores

Para cada circuito, compare a seção da fase com o mínimo para cobre.

**Base normativa:** NBR 5410, item 6.2.6.1.1 (Tabela 47) — 1,5 mm² para circuitos de iluminação; 2,5 mm² para circuitos de força (tomadas); 0,5 mm² para sinalização/controle. Seção abaixo disso é **Não conformidade**, mesmo que o Builder dê Ok.

### 3.5 Neutro e condutor de proteção

Em `builder-get_circuit_properties`, confira seção do neutro e do PE frente à fase, e se todo circuito tem PE.

**Base normativa:** neutro — NBR 5410, item 6.2.6.2 (em circuitos monofásicos o neutro tem a mesma seção da fase; redução só admitida em circuitos trifásicos sob as condições do item). PE — item 6.4.3.1 (Tabela 58): até 16 mm² igual à fase; de 16 a 35 mm² → 16 mm²; acima de 35 mm² → metade da fase. Circuito sem PE é **Não conformidade** (todo circuito deve dispor de condutor de proteção). Confirme os números na sessão; senão marque "Não verificada".

### 3.6 Coordenação condutor × proteção (sobrecarga)

Com os dados do circuito (corrente de projeto Ib, corrente nominal do disjuntor In, capacidade do cabo já corrigida Iz), verifique Ib ≤ In ≤ Iz e I2 ≤ 1,45·Iz (para disjuntores conforme NBR NM 60898/IEC 60947-2 a segunda condição costuma ser atendida automaticamente quando In ≤ Iz).

**Base normativa:** NBR 5410, item 5.3.4.1. Só avalie com os três valores em mãos.

### 3.7 FCA (agrupamento)

Compare o FCA aplicado com o esperado pela Tabela 42 conforme número de circuitos agrupados. Antes de marcar erro, aplique o item 6.2.5.5.2: circuitos com corrente de projeto ≤30% da capacidade (já com agrupamento) podem ser desconsiderados no cálculo do grupo — um FCA "alto demais" pode estar correto.

**Base normativa (FCA):** NBR 5410, Tabela 42 e item 6.2.5.5.2. Se precisar justificar premissas, use `builder-get_discipline_properties` (ver abaixo).

### 3.8 Queda de tensão

Compare `dV parcial` e `dV total` com o limite conforme a origem informada na Etapa 0.

**Base normativa:** NBR 5410, item 6.2.7.1 — 7% a partir do secundário do transformador próprio/da distribuidora quando o ponto de entrega está lá; 5% a partir do ponto de entrega em fornecimento em BT (rede pública, caso típico); 7% a partir dos terminais do gerador próprio. Item 6.2.7.2 — em nenhum caso a queda no circuito terminal pode superar 4%. Não cite "Tabela 46" aqui (trata de condutores carregados). Item 6.5.1.3.3 trata de partida de motores (10% nos terminais do dispositivo de partida) — não confunda.

**Boa prática (dV):** projetos bem resolvidos costumam deixar dV de circuitos terminais em torno de 2% e o total abaixo do limite com folga; circuitos acima de ~3% em terminais são candidatos a revisão de seção, de traçado ou da posição do quadro (cruza com 2.1).

### 3.9 Potência por circuito — plausibilidade, não item normativo

Compare `Pot. total` com o plausível para o uso (ex.: iluminação residencial com potência de circuito de força não faz sentido; chuveiro com potência abaixo do usual). Declare explicitamente que é checagem de plausibilidade do modelo.

## Seção 4 — Previsão de cargas e pontos (locais de habitação)

Só se aplica a pavimentos/unidades de habitação (Etapa 0). Para cômodos de uso comercial, registre como "não aplicável — 9.5 é exclusivo para habitação" e avalie apenas plausibilidade.

Use `builder-search_elements` (`discipline: "Fiação"`, `floor`, e `application` como `"Componente"` ou `"Equipamento"` — tomadas e luminárias costumam estar nessas categorias; confirme no primeiro retorno com `builder-get_element_properties`) para contar pontos de tomada e iluminação por cômodo. Reaproveite os elementos já abertos em 2.1 e 3.2. Se o Builder não expuser área/perímetro do cômodo nem o cômodo de cada ponto, compare apenas o que for possível pelos nomes dos circuitos e marque o resto como **Dado incompleto** — não estime área.

**Base normativa (não verificada até confirmar na sessão):** NBR 5410, item 9.5.2.1 — iluminação: ao menos um ponto de luz no teto por cômodo; carga mínima de 100 VA para os primeiros 6 m² + 60 VA a cada 4 m² inteiros adicionais. Item 9.5.2.2 — tomadas: banheiro ≥1 ponto junto ao lavatório; cozinha, copa, área de serviço e lavanderia ≥1 ponto a cada 3,5 m de perímetro (com tomadas acima da bancada da pia); varanda ≥1; salas e dormitórios ≥1 a cada 5 m de perímetro; potência mínima de 600 VA por ponto até três pontos (100 VA os excedentes) em banheiros, cozinhas, copas, áreas de serviço e lavanderias, e 100 VA nos demais cômodos.

## Seção 5 — Áreas comuns e condomínio

Identifique quadros e circuitos de áreas comuns pelo nome (QSC, QCOND, serviço, bombas, elevador, garagem, portaria, escadaria, iluminação externa). Verifique:

- **Quadro de serviço separado** das unidades — **Boa prática** (e exigência comum de concessionária para medição do condomínio).
- **Motores (bombas de recalque, drenagem, pressurização, portões, elevadores):** circuito exclusivo por motor e proteção contra sobrecarga — NBR 5410, item 6.5.1 (motores); queda na partida conforme 6.5.1.3.3. Use `builder-search_elements` com `application: "Bomba hidráulica"`, `"Bomba para drenagem"`, `"Pressurizador"` para cruzar com os circuitos que os alimentam.
- **Garagem e áreas externas:** tomadas com IDR (5.1.3.2.2, alíneas b/d/e).
- **Iluminação de emergência:** `builder-search_elements` com `application: "Iluminação de emergência"`. Ausência ou circuito compartilhado é achado de **outra norma** (NBR 10898 / IT do Corpo de Bombeiros) — reporte, mas sem citar a 5410.
- **Iluminação de escadas/corredores com comando temporizado ou sensor:** **Boa prática** (eficiência).
- **Recarga de veículo elétrico** na garagem, se houver: circuito dedicado e IDR — trate como boa prática, sem citar item específico a menos que confirmado na sessão.
- Aplique também 2.1 (centro de carga) ao quadro de serviço e 3.2 (distribuição de pontos) aos circuitos de iluminação de área comum — garagens e halls costumam ter circuitos longos e dispersos.

## Seção 6 — Boas práticas de projeto (não normativas)

Seção sempre presente, explicitamente rotulada como recomendação técnica. Consolide aqui os achados de boa prática que não couberam nas seções anteriores, com os dados já coletados, sem novas chamadas desnecessárias:

- Folga do alimentador e dos quadros (corrente de projeto muito próxima da capacidade do cabo/disjuntor deixa o projeto sem margem para ampliação).
- Nomenclatura clara e padronizada de quadros e circuitos (o nome deve dizer o uso e o local).
- Distribuição de chuveiros/ar-condicionado entre fases (cruza com a Seção 7).
- Coerência entre pavimentos-tipo (quadros idênticos devem ter configuração idêntica — divergência pode ser erro de modelagem).
- dV terminal confortavelmente abaixo do limite (ver 3.8).

## Seção 7 — Balanceamento de fases

Identifique o quadro geral com `builder-search_electric_panels` (`application: "Entrada de serviço"`, ou `"Quadro de distribuição"` se não houver), e pelo `builder-get_panel_load_schedule` some a corrente de projeto por fase (A/B/C ou R/S/T). Calcule o desvio da fase mais carregada em relação à média: `(I_max − I_média) / I_média × 100`. Investigue a causa estrutural: quais tipos de circuito (ex.: chuveiros com fator de demanda 1,00) estão concentrados em quais fases nos quadros repetidos. Padrão repetido em quadros idênticos = causa sistemática; diga isso explicitamente.

**Base normativa:** a NBR 5410 não fixa percentual máximo de desbalanceamento — é **Boa prática** (referência usual: manter abaixo de ~10% entre fases). Não cite item.

## Tool opcional: parâmetros base de cálculo

`builder-get_discipline_properties` (`discipline: "Fiação - Elétrica"`) retorna temperaturas de referência, valores de consumo e taxas usados pelo Builder. Chame quando precisar justificar por que um FCA, queda de tensão ou curto-circuito deu diferente do que a norma sugeriria — geralmente a resposta está numa premissa de cálculo.

## Classificação de cada achado (obrigatório)

Todo achado recebe **uma** severidade, que no relatório vira um selo com a classe CSS indicada:

| Severidade | Quando usar | Classe do selo |
|---|---|---|
| Não conformidade | Viola item da NBR 5410 (ou 16690) com condição confirmada | `sev sev-nc` |
| Atenção | Dentro da norma mas no limite, ou erro de dimensionamento do Builder a corrigir, ou boa prática violada que já causa efeito mensurável (ex.: quadro afastado + dV alto) | `sev sev-at` |
| Dado incompleto | A verificação depende de informação que o modelo/usuário não forneceu | `sev sev-di` |
| Integridade de modelo | Problema de modelagem (quadro sem alimentador, esquema incompatível, pavimentos-tipo divergentes) | `sev sev-im` |
| Boa prática | Recomendação técnica sem exigência normativa | `sev sev-bp` |
| Conforme | Verificação relevante que passou (use com moderação, só quando agrega rastreabilidade, ex.: IDR presente no quadro do banheiro) | `sev sev-ok` |

## Regra de honestidade normativa (não pular)

Para cada citação, declare o nível de confiança, que no relatório vira um selo ao lado da base normativa:
- **Confirmada** (`conf conf-ok`): item verificado via busca/consulta nesta sessão, com número exato.
- **Boa prática** (`conf conf-bp`): a norma não fixa limite formal.
- **Não verificada** (`conf conf-nv`): citada de memória sem confirmação nesta sessão. Nunca invente número de item. Os itens marcados nesta skill como "confirme na sessão" (reserva de quadro, 9.5.2, 9.5.3, Tabela 58, neutro, 6.2.11.1.6 sobre trechos/curvas) saem como "Não verificada" se não forem confirmados.

## Geração do relatório HTML

**Fonte única do layout: o template embutido na seção "Template do relatório" no fim deste arquivo.** Esta skill não traz arquivo de template separado: se aparecer um `assets/template.html` na pasta (resquício de versão antiga, com 4 seções e dados de exemplo de outro projeto), ignore-o.

### Passo a passo

1. **Crie o arquivo** copiando o template exatamente como está (sem reescrever o CSS) para `/mnt/user-data/outputs/relatorio-nbr5410-<nome-do-projeto-em-minusculas-com-hifens>.html`.
2. **Substitua todos os campos `{{...}}`** conforme a tabela de campos abaixo.
3. **Preencha cada marcador `<!-- ACHADOS_S1 -->` … `<!-- ACHADOS_S7 -->`** com os blocos HTML da biblioteca de blocos, apagando o comentário. Ordem dentro de cada seção:
   1. callout de destaque (se houver achado crítico ou resultado positivo a destacar);
   2. um `<h3>` por subitem, na ordem desta skill: Seção 1 → 1.1 Dimensionamento de condutos, 1.2 Conexões no teto; Seção 2 → 2.1 Centro de carga, 2.2 DPS, 2.3 Curto-circuito, 2.4 Reserva, 2.5 Aterramento; Seção 3 → 3.1 Divisão dos circuitos, 3.2 Distribuição dos pontos, 3.3 IDR, 3.4 Seção mínima, 3.5 Neutro e PE, 3.6 Coordenação, 3.7 FCA, 3.8 Queda de tensão, 3.9 Potência. Subitem sem achado pode ser agrupado num único callout `good` no fim da seção ("Sem achados em: 2.2, 2.3, 2.5");
   3. linhas de achado ordenadas por severidade: Não conformidade → Atenção → Dado incompleto → Integridade de modelo → Boa prática → Conforme;
   4. tabelas de apoio quando a subseção pedir (centro de carga em 2.1, pontos/potência por circuito em 3.2, caixas acima do limite em 1.2), usando o bloco `table.data`;
   5. nota de base normativa com selo de confiança;
   6. caixa de sugestão de correção, quando houver ação clara.
4. **Nenhuma seção fica vazia.** Seção verificada sem achados → callout `good` dizendo *o que* foi varrido (ex.: "Varredura nos 12 pavimentos, disciplina Fiação"). Seção que não se aplica (ex.: Seção 4 em projeto só comercial) → `<p class="na">Não aplicável — motivo.</p>`.
5. **Preencha `<!-- RESUMO -->`** com uma lista `ol.prio`: primeiro Não conformidades, depois Atenções, depois Dados incompletos (cada um com a pergunta exata que o projetista precisa responder), depois Boas práticas. Um item por achado (ou por grupo de achados repetidos).
6. **Valide antes de entregar** (via shell):
   - `grep -c '{{' arquivo.html` e `grep -c '<!-- ACHADOS\|<!-- RESUMO' arquivo.html` devem dar `0`;
   - os números dos cards (`{{N_NC}}`, `{{N_AT}}`, `{{N_DI}}`, `{{N_BP}}`) devem bater com a contagem de selos nas linhas de achado (`.row`), sem contar os selos repetidos no resumo — ex.: `grep '<div class="row">' arquivo.html | grep -c 'sev-nc'`;
   - `{{CHART_LABELS}}` e `{{CHART_DATA}}` com o mesmo número de itens;
   - nenhum nome de quadro, GUID ou link que não tenha vindo do projeto atual;
   - todo `href` de botão "Localizar" é idêntico a um link devolvido pelas tools nesta análise (nenhum montado ou editado à mão);
   - o texto do relatório não contém nome de tool (`builder-`, `projects-`, `mcp-`), "sessão" nem GUID (`grep -ci 'builder-\|sessionId\|guid' arquivo.html` deve dar `0`, exceto dentro de `href`).
7. **Entregue** o arquivo ao usuário pela ferramenta de envio de arquivos disponível na sessão, com uma frase de resumo (ex.: "3 não conformidades, 2 atenções, 4 dados incompletos").

### Campos do template

| Campo | Conteúdo |
|---|---|
| `{{PROJETO}}` | Nome do projeto/edificação vindo de `builder-get_project_context` |
| `{{DATA}}` | Data da verificação (dd/mm/aaaa) |
| `{{PANORAMA_TEXTO}}` | 2–4 frases: uso da edificação, hierarquia de alimentação (quem alimenta quem), destaques; diga se pavimentos-tipo foram analisados por amostragem |
| `{{TIPO_EDIFICACAO}}` | Residencial / Comercial / Misto (+ áreas comuns) |
| `{{PAVIMENTOS}}` | Quantidade e nomes resumidos |
| `{{QUADROS}}` | Quantidade e nomes (agrupe pavimentos-tipo: "QD101–QD110") |
| `{{FV}}` | "Não" ou potência/arranjo do sistema FV |
| `{{ORIGEM_ALIMENTACAO}}` | Da Etapa 0, ou "Não informado" |
| `{{LIMITE_DV}}` | "5% (BT da concessionária) · 4% terminal" ou "7% (transformador próprio) · 4% terminal"; se origem não informada, "5% adotado (conservador)" |
| `{{EXPOSICAO_SURTOS}}` | Da Etapa 0, ou "Não informado" |
| `{{ESQUEMA_ATERRAMENTO}}` | Do modelo ou da Etapa 0, ou "Não informado" |
| `{{LIMITE_CAIXA_TETO}}` | Ex.: "4 eletrodutos (padrão da skill)" ou o valor informado |
| `{{LIMITES_CIRCUITO}}` | Ex.: "TUG 10 pts / 1.500 VA · Ilum. 15 pts / 1.200 VA (127 V)" |
| `{{TOLERANCIA_CENTRO_CARGA}}` | Ex.: "30% (padrão da skill)" |
| `{{N_NC}}`, `{{N_AT}}`, `{{N_DI}}`, `{{N_BP}}` | Contagem de linhas de achado de cada severidade |
| `{{DESBALANCEAMENTO}}` | Ex.: "10,1%"; "N/A" se monofásico |
| `{{CHART_LABELS}}` | Array JS, ex.: `['Fase R','Fase S','Fase T']` |
| `{{CHART_DATA}}` | Array JS de correntes em A, ex.: `[56.6, 77.4, 76.9]` |
| `{{CHART_ARIA}}` | Frase descrevendo o gráfico com os valores, para leitores de tela |

Se a instalação for monofásica (sem balanceamento a avaliar), apague o bloco `.legend` e o `.chart-box` da Seção 7, coloque `<p class="na">Não aplicável — instalação monofásica.</p>`, use `[]` nos dois arrays do gráfico e remova o `<script>` do Chart.

### Biblioteca de blocos

Todo texto vindo das tools deve ter `<`, `>` e `&` escapados (`<Nenhum>` vira `&lt;Nenhum&gt;`).

**Linha de achado com link de localização** (o `href` é o link devolvido pela tool — `link`, `location` ou `link_localizacao_elemento` —, usado exatamente como veio):
```html
<div class="row"><span class="sev sev-nc">Não conformidade</span><span class="id">QD1 · circuito 5</span><span class="loc">Apto 101 — Cozinha</span><span class="finding">Tomadas de cozinha sem IDR (Esquema: Dispensar)</span><a href="LINK" target="_blank">Localizar →</a></div>
```

**Linha com vários elementos** (um botão por elemento, dentro de `<span class="links">`, na ordem em que o texto cita os elementos; cada `href` é o link devolvido pela tool para aquele elemento):
```html
<div class="row"><span class="sev sev-at">Atenção</span><span class="id">QD101 · QD102</span><span class="loc">Pavimentos 1 e 2</span><span class="finding">Circuito de chuveiro sem IDR nos dois quadros</span><span class="links"><a href="LINK1" target="_blank">Localizar 1 →</a><a href="LINK2" target="_blank">Localizar 2 →</a></span></div>
```

**Linha sem link** (use só quando a tool não devolveu link; mantenha o `<span></span>` final para não quebrar o alinhamento):
```html
<div class="row"><span class="sev sev-di">Dado incompleto</span><span class="id">QGBT</span><span class="loc">Térreo</span><span class="finding">DPS: Nenhum — exposição AQ2 não informada</span><span></span></div>
```

**Padrão repetido em pavimento-tipo:** uma única linha agregada, ex.: `<span class="id">QD101–QD110 (10 quadros)</span>`, com o link do primeiro quadro.

**Exemplos de linha para as verificações geométricas:**
```html
<div class="row"><span class="sev sev-at">Atenção</span><span class="id">Caixa de teto (X 12,40 · Y 8,15)</span><span class="loc">Tipo — Sala</span><span class="finding">6 eletrodutos chegando na mesma caixa (limite adotado: 4)</span><a href="LINK" target="_blank">Localizar →</a></div>
<div class="row"><span class="sev sev-bp">Boa prática</span><span class="id">QD1</span><span class="loc">Apto 101</span><span class="finding">Quadro a 6,8 m do centro de carga (42% da área atendida; tolerância 30%)</span><a href="LINK" target="_blank">Localizar →</a></div>
<div class="row"><span class="sev sev-bp">Boa prática</span><span class="id">QD1 · circuito 3</span><span class="loc">Apto 101 — Sala/Dorm. 2</span><span class="finding">TUG com 14 pontos e 1.800 VA; pontos em lados opostos da unidade</span><span></span></div>
```

**Tabela de apoio** (centro de carga, pontos por circuito, caixas acima do limite):
```html
<div class="table-wrap"><table class="data">
  <thead><tr><th>Quadro</th><th>Posição (X, Y)</th><th>Centro de carga (X, Y)</th><th class="num">Distância (m)</th><th class="num">Afastamento</th></tr></thead>
  <tbody><tr><td>QD1</td><td>2,10 · 1,05</td><td>7,95 · 4,40</td><td class="num">6,8</td><td class="num">42%</td></tr></tbody>
</table></div>
```
(Para 3.2 use colunas Circuito · Tipo · Pontos · Potência (VA) · Ib/In · dV; para 1.2 use Caixa · Pavimento · Eletrodutos · Limite.)

**Callouts:**
```html
<div class="callout"><p class="title">Título do achado crítico</p><p>Explicação curta.</p></div>
<div class="callout warn"><p class="title">Título de alerta</p><p>Explicação curta.</p></div>
<div class="callout good"><p class="title">Nenhum achado</p><p>O que foi verificado e em qual escopo.</p></div>
```

**Base normativa com selo de confiança:**
```html
<div class="note"><strong>Base normativa:</strong> NBR 5410, item 5.1.3.2.2, alínea (d) — resumo do que o item exige.<span class="conf conf-ok">Confirmada</span></div>
```
(trocar por `conf conf-nv` "Não verificada" ou `conf conf-bp` "Boa prática")

**Sugestão de correção:**
```html
<div class="fix"><p class="title">Sugestão de correção</p><ul><li>Ação concreta no Builder.</li></ul></div>
```

**Subitem:** `<h3>3.2 Distribuição dos pontos por circuito</h3>`

**Não aplicável:** `<p class="na">Não aplicável — projeto sem unidades de habitação.</p>`

**Resumo:**
```html
<ol class="prio"><li><span class="sev sev-nc">Não conformidade</span> Texto curto do achado e onde está.</li></ol>
```

## Erros de sessão

Se qualquer chamada retornar `SessionNotFound` ou `Connection closed`, chame `projects-list_sessions` de novo para pegar um `sessionId` novo — a sessão só expirou. Um `guid` capturado antes continua válido (identifica o elemento no projeto, não a sessão): não refaça as buscas `builder-search_*`, só repita a chamada de detalhe com o `sessionId` novo.

## Template do relatório

Copie exatamente. Paleta: tema claro com acento laranja AltoQi (`--accent: #d9762b`). O layout empilha as colunas em telas abaixo de 720 px, rola tabelas largas dentro do próprio bloco e esconde os botões "Localizar" na impressão.

```html
<!DOCTYPE html>
<html lang="pt-BR">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Relatório NBR 5410 — {{PROJETO}}</title>
<script src="https://cdnjs.cloudflare.com/ajax/libs/Chart.js/4.4.1/chart.umd.js"></script>
<style>
  :root {
    --bg:#ffffff; --surface:#f6f7f9; --surface-2:#eef0f3; --border:#dfe2e7;
    --text:#24282e; --text-2:#5f6672; --muted:#8b93a0;
    --accent:#d9762b; --accent-bg:#fdf0e4;
    --danger:#c8412f; --danger-bg:#fbebe8;
    --warning:#a8620f; --warning-bg:#fbf1e1;
    --info:#3d5a80; --info-bg:#e8eef6;
    --neutral:#5f6672; --neutral-bg:#eef0f3;
    --good:#2e7d5b; --good-bg:#e9f5ef;
  }
  * { box-sizing:border-box; }
  body { margin:0; background:var(--bg); color:var(--text); font-family:"Segoe UI",-apple-system,Roboto,sans-serif; line-height:1.6; padding:40px 16px 80px; font-size:14px; }
  .wrap { max-width:960px; margin:0 auto; }
  header { display:flex; justify-content:space-between; align-items:flex-end; flex-wrap:wrap; gap:12px; border-bottom:2px solid var(--accent); padding-bottom:18px; margin-bottom:28px; }
  .eyebrow { font-size:12.5px; color:var(--muted); text-transform:uppercase; letter-spacing:.04em; margin:0 0 6px; }
  h1 { font-size:21px; font-weight:600; margin:0; }
  .meta { text-align:right; font-size:12.5px; color:var(--muted); }
  .meta p { margin:0; }
  .box { background:var(--surface); border:1px solid var(--border); border-radius:10px; padding:18px 20px; margin-bottom:24px; }
  .box h2 { font-size:14px; font-weight:600; color:var(--accent); margin:0 0 10px; }
  .box p { margin:0 0 8px; font-size:13.5px; color:var(--text-2); }
  .grid { display:grid; grid-template-columns:repeat(auto-fit,minmax(160px,1fr)); gap:10px; margin-top:12px; }
  .item { background:var(--bg); border:1px solid var(--border); border-radius:6px; padding:8px 12px; }
  .item .k { font-size:11.5px; color:var(--muted); margin:0; }
  .item .v { font-size:13px; font-weight:600; margin:2px 0 0; }
  .metrics { display:grid; grid-template-columns:repeat(auto-fit,minmax(150px,1fr)); gap:12px; margin:8px 0 40px; }
  .metric { background:var(--surface); border:1px solid var(--border); border-radius:6px; padding:14px 16px; }
  .metric .label { font-size:12.5px; color:var(--text-2); margin:0 0 6px; }
  .metric .value { font-size:24px; font-weight:600; margin:0; font-variant-numeric:tabular-nums; }
  .v-nc { color:var(--danger); } .v-at { color:var(--warning); } .v-di { color:var(--info); } .v-bp { color:var(--neutral); } .v-ok { color:var(--good); }
  section { margin-bottom:44px; }
  section > h2 { font-size:15px; font-weight:600; color:var(--accent); border-bottom:1px solid var(--border); padding-bottom:10px; margin:0 0 14px; }
  h3 { font-size:13.5px; font-weight:600; margin:22px 0 8px; color:var(--text); }
  .row { display:grid; grid-template-columns:132px 1fr 0.9fr 2fr minmax(96px,auto); gap:12px; align-items:center; background:var(--surface); border:1px solid var(--border); border-radius:8px; padding:12px 16px; margin-bottom:8px; font-size:13.5px; }
  .row .id { font-weight:500; }
  .row .loc { color:var(--text-2); }
  .row a { color:var(--accent); text-decoration:none; font-size:13px; white-space:nowrap; border:1px solid var(--border); padding:5px 10px; border-radius:6px; }
  .row a:hover { background:var(--accent-bg); }
  .row .links { display:flex; gap:6px; flex-wrap:wrap; justify-content:flex-end; }
  .sev { font-size:11.5px; font-weight:600; padding:3px 8px; border-radius:999px; white-space:nowrap; justify-self:start; }
  .sev-nc { color:var(--danger); background:var(--danger-bg); }
  .sev-at { color:var(--warning); background:var(--warning-bg); }
  .sev-di { color:var(--info); background:var(--info-bg); }
  .sev-bp { color:var(--neutral); background:var(--neutral-bg); }
  .sev-im { color:var(--neutral); background:var(--bg); border:1px dashed var(--muted); }
  .sev-ok { color:var(--good); background:var(--good-bg); }
  .callout { border-left:3px solid var(--danger); background:var(--danger-bg); border-radius:0 8px 8px 0; padding:14px 18px; margin-bottom:16px; }
  .callout p { margin:0; font-size:13.5px; }
  .callout .title { font-weight:600; margin-bottom:4px; color:var(--danger); }
  .callout.good { background:var(--good-bg); border-left-color:var(--good); } .callout.good .title { color:var(--good); }
  .callout.warn { background:var(--warning-bg); border-left-color:var(--warning); } .callout.warn .title { color:var(--warning); }
  .fix { background:var(--accent-bg); border-left:3px solid var(--accent); border-radius:0 8px 8px 0; padding:12px 16px; margin-top:10px; }
  .fix .title { color:var(--accent); font-weight:600; margin:0 0 4px; font-size:13px; }
  .fix ul { margin:6px 0 0; padding-left:18px; color:var(--text-2); }
  .note { font-size:13px; color:var(--text-2); background:var(--surface-2); border-radius:8px; padding:12px 16px; margin-top:12px; }
  .conf { font-size:11px; font-weight:600; padding:2px 7px; border-radius:4px; margin-left:6px; white-space:nowrap; }
  .conf-ok { color:var(--good); background:var(--good-bg); }
  .conf-nv { color:var(--warning); background:var(--warning-bg); }
  .conf-bp { color:var(--neutral); background:var(--neutral-bg); }
  .na { font-size:13px; color:var(--muted); font-style:italic; }
  .table-wrap { overflow-x:auto; margin:10px 0; border:1px solid var(--border); border-radius:8px; }
  table.data { width:100%; border-collapse:collapse; font-size:13px; }
  table.data th { text-align:left; font-weight:600; color:var(--text-2); background:var(--surface); padding:8px 12px; border-bottom:1px solid var(--border); white-space:nowrap; }
  table.data td { padding:8px 12px; border-bottom:1px solid var(--surface-2); }
  table.data tr:last-child td { border-bottom:none; }
  table.data .num { text-align:right; font-variant-numeric:tabular-nums; }
  .chart-box { position:relative; width:100%; height:250px; margin:16px 0; }
  .legend { display:flex; gap:16px; font-size:12px; color:var(--text-2); margin-bottom:6px; }
  .legend span { display:flex; align-items:center; gap:6px; }
  .swatch { width:10px; height:10px; border-radius:2px; display:inline-block; }
  ol.prio { padding-left:20px; margin:8px 0 0; } ol.prio li { margin-bottom:6px; }
  footer { text-align:center; font-size:12px; color:var(--muted); margin-top:40px; }
  @media (max-width:720px) {
    .row { grid-template-columns:1fr; gap:4px; }
    .row a { justify-self:start; margin-top:6px; }
    .meta { text-align:left; }
  }
  @media print { body { padding:0; } .row a { display:none; } section { break-inside:avoid-page; } }
</style>
</head>
<body>
<div class="wrap">

<header>
  <div>
    <p class="eyebrow">Verificação de projeto elétrico predial</p>
    <h1>{{PROJETO}} — NBR 5410 e boas práticas</h1>
  </div>
  <div class="meta"><p>{{DATA}}</p><p>Gerado via MCP Builder</p></div>
</header>

<div class="box">
  <h2>Panorama do projeto</h2>
  <p>{{PANORAMA_TEXTO}}</p>
  <div class="grid">
    <div class="item"><p class="k">Tipo de edificação</p><p class="v">{{TIPO_EDIFICACAO}}</p></div>
    <div class="item"><p class="k">Pavimentos</p><p class="v">{{PAVIMENTOS}}</p></div>
    <div class="item"><p class="k">Quadros elétricos</p><p class="v">{{QUADROS}}</p></div>
    <div class="item"><p class="k">Geração fotovoltaica</p><p class="v">{{FV}}</p></div>
  </div>
</div>

<div class="box">
  <h2>Premissas da verificação</h2>
  <div class="grid">
    <div class="item"><p class="k">Origem da alimentação</p><p class="v">{{ORIGEM_ALIMENTACAO}}</p></div>
    <div class="item"><p class="k">Limite de queda de tensão adotado</p><p class="v">{{LIMITE_DV}}</p></div>
    <div class="item"><p class="k">Exposição a surtos (AQ2/AQ3)</p><p class="v">{{EXPOSICAO_SURTOS}}</p></div>
    <div class="item"><p class="k">Esquema de aterramento</p><p class="v">{{ESQUEMA_ATERRAMENTO}}</p></div>
    <div class="item"><p class="k">Eletrodutos por caixa de teto</p><p class="v">{{LIMITE_CAIXA_TETO}}</p></div>
    <div class="item"><p class="k">Limites por circuito</p><p class="v">{{LIMITES_CIRCUITO}}</p></div>
    <div class="item"><p class="k">Tolerância do centro de carga</p><p class="v">{{TOLERANCIA_CENTRO_CARGA}}</p></div>
  </div>
</div>

<div class="metrics">
  <div class="metric"><p class="label">Não conformidades</p><p class="value v-nc">{{N_NC}}</p></div>
  <div class="metric"><p class="label">Atenções</p><p class="value v-at">{{N_AT}}</p></div>
  <div class="metric"><p class="label">Dados incompletos</p><p class="value v-di">{{N_DI}}</p></div>
  <div class="metric"><p class="label">Boas práticas sugeridas</p><p class="value v-bp">{{N_BP}}</p></div>
  <div class="metric"><p class="label">Desbalanceamento de fases</p><p class="value v-at">{{DESBALANCEAMENTO}}</p></div>
</div>

<section id="s1">
  <h2>Seção 1 — Condutos e conexões no teto</h2>
  <!-- ACHADOS_S1 -->
</section>

<section id="s2">
  <h2>Seção 2 — Quadros (centro de carga, DPS, curto-circuito, reserva, aterramento)</h2>
  <!-- ACHADOS_S2 -->
</section>

<section id="s3">
  <h2>Seção 3 — Circuitos (divisão, distribuição de pontos, IDR, seções, coordenação, FCA, queda de tensão)</h2>
  <!-- ACHADOS_S3 -->
</section>

<section id="s4">
  <h2>Seção 4 — Previsão de cargas e pontos (locais de habitação)</h2>
  <!-- ACHADOS_S4 -->
</section>

<section id="s5">
  <h2>Seção 5 — Áreas comuns e condomínio</h2>
  <!-- ACHADOS_S5 -->
</section>

<section id="s6">
  <h2>Seção 6 — Boas práticas de projeto</h2>
  <p class="note">Recomendações técnicas sem exigência normativa. Não indicam não conformidade.</p>
  <!-- ACHADOS_S6 -->
</section>

<section id="s7">
  <h2>Seção 7 — Balanceamento de fases</h2>
  <div class="legend">
    <span><span class="swatch" style="background:#d9762b"></span>Corrente por fase</span>
    <span><span class="swatch" style="background:#8b93a0"></span>Média das fases</span>
  </div>
  <div class="chart-box"><canvas id="phaseChart" role="img" aria-label="{{CHART_ARIA}}"></canvas></div>
  <!-- ACHADOS_S7 -->
  <div class="note"><strong>Base normativa:</strong> a NBR 5410 não fixa percentual máximo de desbalanceamento entre fases.<span class="conf conf-bp">Boa prática</span></div>
</section>

<section id="resumo">
  <h2>Resumo priorizado</h2>
  <!-- RESUMO -->
</section>

<footer>Relatório gerado pela skill builder-nbr5410-analise. Verificação automatizada de apoio; não substitui a análise do responsável técnico.</footer>

</div>
<script>
  const fases = {{CHART_LABELS}};
  const correntes = {{CHART_DATA}};
  const media = correntes.reduce((a,b)=>a+b,0)/correntes.length;
  new Chart(document.getElementById('phaseChart'), {
    data: { labels: fases, datasets: [
      { type:'bar', label:'Corrente (A)', data:correntes, backgroundColor:'#d9762b', borderRadius:4, maxBarThickness:60 },
      { type:'line', label:'Média', data:fases.map(()=>+media.toFixed(1)), borderColor:'#8b93a0', borderDash:[6,4], pointRadius:0, borderWidth:2 }
    ]},
    options: { responsive:true, maintainAspectRatio:false, plugins:{ legend:{ display:false } },
      scales:{ y:{ beginAtZero:true, ticks:{ color:'#5f6672' }, grid:{ color:'#eef0f3' }, title:{ display:true, text:'Corrente (A)', color:'#5f6672' } },
               x:{ ticks:{ color:'#24282e' }, grid:{ display:false } } } }
  });
</script>
</body>
</html>
```