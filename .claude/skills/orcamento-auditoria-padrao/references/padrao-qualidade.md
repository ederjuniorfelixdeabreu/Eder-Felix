# Padrão de Qualidade de Entrega — Escritório de Gestão de Custos
# ARQUIVO CONFIGURÁVEL: edite este arquivo com as regras do seu escritório

## INSTRUÇÕES
Este arquivo define os padrões internos do escritório para entrega de orçamentos de obras.
Cada regra tem um identificador, um critério mensurável e a fonte de dado no Visus.
Status possíveis: ✅ CONFORME | ❌ NÃO CONFORME | ⚠️ VERIFICAR MANUALMENTE | ➖ NÃO APLICÁVEL

---

## 1. BDI — BENEFÍCIOS E DESPESAS INDIRETAS

### BDI-01 | Faixa do BDI geral
- **Regra:** BDI geral deve estar entre 20% e 30%
- **Alertas:**
  - BDI < 18%: possível subprecificação — verificar se componentes foram omitidos
  - BDI > 35%: possível sobreprecificação — justificativa obrigatória
- **Fonte Visus:** `visus-get_bdi_report` → campo BDI geral
- **Aplicabilidade:** Obras de edificação privada. Para obras públicas, verificar referência do órgão contratante.
- **Observação:** Edite a faixa conforme o tipo de obra predominante do escritório.

### BDI-02 | BDI diferenciado para equipamentos
- **Regra:** Equipamentos (locação ou fornecimento) devem ter BDI diferenciado, menor que o BDI geral
- **Referência:** BDI de equipamentos deve ser entre 8% e 16% (sem incidência de ISS e lucro integral)
- **Fonte Visus:** `visus-get_bdi_report` → BDI diferenciado por tipo de custo
- **Aplicabilidade:** Somente quando o orçamento contém itens de locação de equipamentos
- **Fundamento:** Acórdão TCU 2369/2011 — BDI diferenciado é obrigatório em obras públicas e recomendado em obras privadas

### BDI-03 | Componentes do BDI declarados
- **Regra:** O BDI deve ter seus componentes discriminados:
  - Administração central (AC): 4% a 8%
  - Risco (R): 0,5% a 2%
  - Lucro (L): 5% a 10%
  - Impostos (I): mínimo ISS + PIS + COFINS + CSLL conforme regime tributário
- **Fonte Visus:** `visus-get_bdi_report` → componentes
- **Ação obrigatória se não declarado:** Orçamento não pode ser entregue sem abertura do BDI

### BDI-04 | BDI sobre materiais de alto valor
- **Regra:** Materiais de alto valor unitário (hidráulicos, elétricos, elevadores) devem ter BDI analisado separadamente — verificar se não há BDI de mão de obra aplicado sobre fornecimento de equipamentos
- **Fonte Visus:** `visus-get_cost` → itens com valorUnitario > R$ 50.000 + campo BDI
- **Verificação:** Comparar BDI do item com BDI diferenciado configurado para equipamentos

---

## 2. EAP — ESTRUTURA DO ORÇAMENTO

### EAP-01 | Hierarquia mínima
- **Regra:** O orçamento deve ter pelo menos 3 níveis hierárquicos
  - Nível 1: Frentes de trabalho (ex: Fundações, Estrutura, Alvenaria...)
  - Nível 2: Grupos de serviço (ex: Concreto estrutural, Formas, Armação...)
  - Nível 3: Itens de serviço (composições individuais)
- **Fonte Visus:** `visus-get_wbs` → campo hierarquia / níveis
- **Ação obrigatória se < 3 níveis:** Estruturar a EAP antes de entregar ao cliente

### EAP-02 | Frentes obrigatórias presentes
- **Regra:** Todo orçamento de edificação deve conter as seguintes frentes no nível 1:
  - Serviços Preliminares / Mobilização
  - Fundações (ou Infraestrutura)
  - Estrutura (ou Superestrutura)
  - Vedações / Alvenaria
  - Cobertura
  - Instalações (Hidráulica / Elétrica / SPDA)
  - Revestimentos / Acabamentos
  - Serviços Finais / Desmobilização
- **Fonte Visus:** `visus-get_wbs` → itens de nível 1
- **Aplicabilidade:** Edificações residenciais e comerciais. Adaptar para infraestrutura e reforma.
- **Observação:** Edite esta lista conforme a tipologia predominante de obras do escritório.

### EAP-03 | Itens sem classificação hierárquica
- **Regra:** Itens sem hierarquia definida (campo `hierarquia` nulo ou vazio) devem representar no máximo 3% do valor total do orçamento
- **Fonte Visus:** `visus-get_cost` → itens com hierarquia = null ou ""
- **Ação corretiva:** Classificar todos os itens nas frentes correspondentes

### EAP-04 | Nível mínimo de detalhamento
- **Regra:** O orçamento deve conter no mínimo 50 itens de serviço para obras de edificação
- **Referência:** Orçamentos com menos de 50 itens são considerados paramétricos — não aceitáveis como orçamento executivo
- **Fonte Visus:** `visus-get_cost` → contagem total de itens
- **Aplicabilidade:** Obras novas de edificação. Reformas e serviços pontuais: mínimo de 15 itens.

---

## 3. TC — TABELAS E COMPOSIÇÕES

### TC-01 | Tabelas de preço reconhecidas
- **Regra:** No mínimo 60% dos itens (em valor) devem ser provenientes de tabelas reconhecidas: SINAPI, SICRO ou tabela estadual oficial (SETOP, SEINFRA, etc.)
- **Composições próprias:** Aceitáveis até 40% do valor total, mas devem ter memória de cálculo disponível
- **Fonte Visus:** `visus-get_cost` → campo `tabela` por item
- **Ação corretiva:** Substituir itens sem referência por composições SINAPI equivalentes, ou documentar a justificativa

### TC-02 | Itens com preço zerado ou inválido
- **Regra:** Nenhum item pode ter `valorUnitario` = 0 ou `quantidade` = 0 no orçamento finalizado
- **Exceção:** Itens informativos ou memorandos sem custo (devem ter observação no campo descrição)
- **Fonte Visus:** `visus-get_cost` → filtro valorUnitario = 0 ou quantidade = 0
- **Ação obrigatória:** Corrigir ou justificar cada item zerado antes da entrega

### TC-03 | Encargos sociais nas composições próprias
- **Regra:** Composições próprias com mão de obra devem aplicar encargos sociais entre 70% e 130% sobre o custo de mão de obra
- **Referência de mercado:** Horista urbano com FGTS ≈ 103–115%; horista com cooperativa ≈ 20–40%
- **Fonte Visus:** Verificar manualmente nas composições analíticas (`visus-get_cost(analit=true)`)
- **Ação obrigatória se < 70%:** Provável omissão de encargos — revisar antes de entregar

### TC-04 | Composições analíticas disponíveis
- **Regra:** O orçamento deve ter composições analíticas (nível insumo) para pelo menos 80% do valor total
- **Fonte Visus:** `visus-get_cost(analit=true)` → verificar se retorna itens com insumos detalhados
- **Exceção:** Itens de fornecimento de equipamentos e materiais unitários podem ser sintéticos

---

## 4. IN — INDICADORES DE CUSTO

### IN-01 | Custo por m² vs. referência
- **Regra:** O custo por m² (custo direto ÷ área construída) deve estar dentro da faixa de referência:
  - Obras residenciais padrão normal: 0,8 × CUB a 1,4 × CUB
  - Obras residenciais padrão alto: 1,2 × CUB a 2,2 × CUB
  - Obras comerciais: 0,9 × CUB a 1,8 × CUB
  - Obras industriais/galpões: 0,4 × CUB a 0,9 × CUB
- **Fonte Visus:** `project-get_data` → custo total + areaConstruida + CUB configurado
- **Ação se fora da faixa:** Justificativa técnica obrigatória (projeto especial, localização, complexidade)
- **Observação:** Edite as faixas com os benchmarks reais do seu portfólio de obras.

### IN-02 | Peso da mão de obra no custo direto
- **Regra:** O custo de mão de obra deve representar entre 18% e 38% do custo direto total
- **Alertas:**
  - < 15%: possível subrepresentação de mão de obra (encargos omitidos?)
  - > 45%: possível excesso de mão de obra (verificar produtividade das composições)
- **Fonte Visus:** `visus-get_cost` → somar itens com tipo/tabela = mão de obra

### IN-03 | Peso dos materiais no custo direto
- **Regra:** O custo de materiais deve representar entre 45% e 68% do custo direto total
- **Fonte Visus:** `visus-get_cost` → somar itens com tipo/tabela = material

### IN-04 | Peso dos serviços preliminares
- **Regra:** Serviços preliminares (mobilização, canteiro, tapumes, etc.) devem representar entre 2% e 8% do custo direto total
- **Alertas:**
  - < 2%: possível omissão de custos de implantação de canteiro
  - > 12%: verificar se não há itens classificados indevidamente em preliminares
- **Fonte Visus:** `visus-get_cost` → somar itens da frente "Serviços Preliminares" no nível 1 da EAP

### IN-05 | Peso das instalações
- **Regra:** O conjunto de instalações (hidráulica + elétrica + SPDA + cabeamento) deve representar entre 10% e 28% do custo direto de edificações
- **Alertas:**
  - < 8%: possível orçamento de instalações incompleto
  - > 35%: verificar se o projeto é predominantemente de instalações ou se há item duplicado
- **Fonte Visus:** `visus-get_cost` → somar frente "Instalações" no nível 1 da EAP

---

## 5. EO — ENTREGÁVEIS OBRIGATÓRIOS

### EO-01 | Dados cadastrais do projeto preenchidos
- **Regra:** Todos os campos obrigatórios do projeto devem estar preenchidos:
  - Nome da obra
  - Cliente
  - Endereço / Localização
  - Área construída (m²)
  - CUB de referência (ou justificativa de ausência)
- **Fonte Visus:** `project-get_data` → verificar campos
- **Ação obrigatória se incompleto:** Preencher dados antes de gerar o relatório para o cliente

### EO-02 | Área construída informada
- **Regra:** A área construída deve estar informada e ser maior que zero
- **Crítico:** Sem área construída, o indicador de custo/m² fica indisponível
- **Fonte Visus:** `project-get_data` → campo areaConstruida

### EO-03 | Cronograma físico vinculado
- **Regra:** O orçamento deve ter um cronograma físico-financeiro vinculado (planejamento no Visus)
- **Critério:** Pelo menos 1 atividade de planejamento cadastrada e vinculada ao orçamento
- **Fonte Visus:** `visus-get_planning` → verificar se retorna atividades
- **Aplicabilidade:** Orçamentos executivos. Orçamentos paramétricos ou preliminares: ⚠️ RECOMENDADO

### EO-04 | Modelo BIM vinculado
- **Regra:** O orçamento deve ter pelo menos um modelo BIM (IFC ou nativo) vinculado
- **Exceção:** Orçamentos baseados em projetos 2D sem conversão BIM — marcar como ⚠️ e registrar justificativa
- **Fonte Visus:** `project-get_models` → verificar se retorna modelos

### EO-05 | Memória de cálculo de quantitativos
- **Regra:** A memória de cálculo deve estar disponível (planilha ou documento anexo) para todos os serviços com quantitativo superior a R$ 50.000
- **Verificação:** Manual — verificar se há documento de memória de cálculo anexado ao processo da obra
- **Ação obrigatória:** Solicitar memória de cálculo ao colaborador antes da entrega

---

## 6. VE — VEDAÇÕES DO ESCRITÓRIO

### VE-01 | Verbas genéricas excessivas
- **Regra:** Itens do tipo "verba" ou "global" (identificados por palavras-chave no nome: "verba", "vb", "global", "gl", "diversos") não podem representar mais de 5% do valor total do orçamento
- **Fundamento:** Verbas mascaram o escopo e criam conflito na medição
- **Exceção:** Uma verba de contingência de até 3% do total é aceita, desde que discriminada e identificada como "Reserva de Contingência"
- **Fonte Visus:** `visus-get_cost` → filtrar descrições com as palavras-chave acima

### VE-02 | Itens duplicados
- **Regra:** Não pode haver itens com o mesmo código de composição (campo `codigo`) lançados mais de uma vez dentro da mesma frente da EAP
- **Exceção:** O mesmo código pode aparecer em frentes diferentes da EAP (ex: concreto em fundações e em estrutura)
- **Fonte Visus:** `visus-get_cost` → verificar duplicatas de `codigo` dentro do mesmo nível de `hierarquia`

### VE-03 | BDI de mão de obra aplicado sobre equipamentos
- **Regra:** Equipamentos com fornecimento (elevadores, ar-condicionado, geradores) não devem ter o BDI cheio de mão de obra — devem ter BDI diferenciado conforme BDI-02
- **Identificação:** Itens com código de fornecimento de equipamento + BDI igual ao BDI geral
- **Fonte Visus:** `visus-get_bdi_report` + `visus-get_cost` → cruzar itens de equipamento com BDI aplicado

### VE-04 | Reajuste embutido no preço unitário
- **Regra:** É vedado aplicar índices de reajuste (INCC, IPCA, CUB) diretamente no preço unitário dos itens — reajuste deve ser tratado contratualmente, não orçamentariamente
- **Verificação:** Manual — identificar se o colaborador aplicou fator de atualização multiplicando os preços unitários
- **Sinal de alerta:** Preços unitários SINAPI com datas antigas mas valores acima da tabela vigente

### VE-05 | Cotações de insumos críticos
- **Regra:** Insumos que representam mais de 5% do custo total individualmente (ex: concreto usinado, aço, elevadores) devem ter cotação de mercado documentada
- **Verificação:** Manual — verificar se há cotações ou notas fiscais de referência anexadas
- **Ação:** Solicitar ao colaborador as cotações dos insumos críticos antes de fechar o orçamento

---

## 7. QT — QUALIDADE DOS QUANTITATIVOS

### QT-01 | Itens com quantidade zero
- **Regra:** Nenhum item pode ter quantidade = 0 no orçamento finalizado (exceto itens informativos)
- **Fonte Visus:** `visus-get_cost` → filtrar quantidade = 0
- **Ação obrigatória:** Corrigir ou remover todos os itens com quantidade zero

### QT-02 | Unidades de medida consistentes
- **Regra:** As unidades de medida dos itens devem ser consistentes com as tabelas de referência:
  - Concreto: m³ (não kg, não m²)
  - Alvenaria: m² (não m³, não peça)
  - Tubulação: m (não m², não unidade)
  - Impermeabilização: m² (não m, não kg)
- **Fonte Visus:** `visus-get_cost` → campo `unidade` de cada item — verificar inconsistências com padrão SINAPI
- **Ação corretiva:** Revisar e corrigir unidades de medida incorretas

### QT-03 | Completude mínima do orçamento
- **Regra:** O orçamento deve cobrir todas as disciplinas indicadas no projeto:
  - Se há projeto hidráulico: deve haver itens de instalações hidráulicas
  - Se há projeto elétrico: deve haver itens de instalações elétricas
  - Se há projeto de estrutura: deve haver itens de estrutura (fundação + superestrutura)
- **Fonte Visus:** `visus-get_wbs` + `project-get_models` → cruzar modelos BIM vinculados com frentes do orçamento
- **Ação:** Verificar se alguma disciplina do projeto está sem orçamento correspondente

---

## NOTAS DE CONFIGURAÇÃO

- **Para personalizar as faixas de BDI:** alterar os valores em BDI-01 e BDI-02
- **Para adicionar frentes obrigatórias:** editar a lista em EAP-02
- **Para ajustar benchmarks de custo/m²:** editar as faixas em IN-01 com dados do seu portfólio
- **Para adicionar novas vedações:** criar VE-06, VE-07, etc. seguindo o mesmo formato
- **Para desativar uma regra:** adicionar a linha `- **Status padrão:** ➖ NÃO APLICÁVEL` na regra

---

## TABELA RESUMO DE PESOS

| Categoria | Peso na triagem | Bloqueante? |
|-----------|----------------|-------------|
| BDI — BDI fora da faixa (BDI-01) | Alto | ❌ Sim |
| BDI — Sem componentes declarados (BDI-03) | Alto | ❌ Sim |
| EAP — Hierarquia insuficiente (EAP-01) | Alto | ❌ Sim |
| EAP — Itens sem classificação > 3% (EAP-03) | Médio | ⚠️ Não |
| TC — Itens com preço zerado (TC-02) | Alto | ❌ Sim |
| TC — Tabelas não reconhecidas < 60% (TC-01) | Médio | ⚠️ Não |
| IN — Custo/m² fora da faixa (IN-01) | Médio | ⚠️ Não |
| EO — Dados cadastrais incompletos (EO-01) | Alto | ❌ Sim |
| EO — Sem cronograma vinculado (EO-03) | Médio | ⚠️ Não |
| VE — Verbas > 5% (VE-01) | Médio | ⚠️ Não |
| VE — Itens duplicados (VE-02) | Alto | ❌ Sim |
| QT — Itens com quantidade zero (QT-01) | Alto | ❌ Sim |
