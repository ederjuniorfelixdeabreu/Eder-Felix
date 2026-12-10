# Referência Normativa — ABNT NBR 5419 (Edição 2015)
# Sistema de Proteção contra Descargas Atmosféricas (SPDA)

> A NBR 5419 é composta de 4 partes independentes porém complementares.

---

## PARTE 1 — Princípios Gerais (NBR 5419-1)

### Definições Fundamentais

| Termo | Definição |
|-------|-----------|
| SPDA | Sistema de Proteção contra Descargas Atmosféricas — conjunto de medidas para proteger uma estrutura contra os efeitos das descargas atmosféricas |
| SPDAe | SPDA Externo — captores, condutores de descida e sistema de aterramento |
| SPDAi | SPDA Interno — equipotencialização, DPS, blindagem e separação |
| LPS | Lightning Protection System (equivalente internacional ao SPDA) |
| LPZ | Zona de Proteção contra Raios (Lightning Protection Zone) |
| Nível de Proteção (NP) | Classificação do SPDA: I, II, III ou IV (eficiência decrescente) |

### Componentes do SPDAe

**Captores (Sistema de Captação):**
- **Hastes**: elementos verticais metálicos que capturam o raio
- **Condutores horizontais (cabos aéreos)**: instalados no topo e arestas da estrutura
- **Condutores em malha (gaiola de Faraday)**: malha condutora envolvendo a estrutura
- **Captores naturais**: elementos metálicos existentes (cobertura, calhas, estruturas metálicas) que podem ser aproveitados

**Condutores de Descida:**
- Conectam o sistema de captação ao aterramento
- Devem ser o mais reto possível, sem loops ou dobras acentuadas
- Espaçamento mínimo entre condutores de descida por NP:

| Nível de Proteção | Espaçamento Máximo |
|-------------------|-------------------|
| I | 10 m |
| II | 10 m |
| III | 15 m |
| IV | 20 m |

**Sistema de Aterramento:**
- Eletrodo de aterramento tipo anel (preferencialmente) ao redor da base da estrutura
- Eletrodos verticais ou horizontais complementares
- Resistência de aterramento deve ser a menor possível (< 10 Ω recomendado)

---

## PARTE 2 — Gerenciamento de Risco (NBR 5419-2)

### Metodologia de Análise de Risco

A norma define o risco R como função de perdas e probabilidade de danos. O projetista deve calcular:

**Componentes de Risco:**
- **RA**: risco de perda de vidas humanas por lesão por tensão de toque e passo
- **RB**: risco de perda de vidas por falha de sistemas internos
- **RC**: risco de perda de serviços públicos
- **RM**: risco de perda de patrimônio cultural

**Tolerâncias de Risco (RT):**
| Tipo de Perda | Risco Tolerável (RT) |
|---------------|----------------------|
| Perda de vidas humanas | 10⁻⁵ (por ano) |
| Perda de serviço público | 10⁻³ (por ano) |
| Perda econômica | Definido pelo cliente |
| Perda de patrimônio cultural | 10⁻⁴ (por ano) |

**Decisão de Proteger:** Se R > RT → SPDA necessário

### Parâmetros para Cálculo de Risco

- **Ng**: densidade de descargas atmosféricas para o solo (descargas/km²/ano) — obtido em mapa isoceráunico do INMET
- **Ad**: área de captação equivalente da estrutura (m²)
- **Cd**: fator de localização (estrutura isolada, em área urbana, etc.)
- **Características da estrutura**: dimensões, tipo de construção, ocupação

---

## PARTE 3 — Danos Físicos e Perigos à Vida (NBR 5419-3)

### Níveis de Proteção e Parâmetros

| Parâmetro | NP I | NP II | NP III | NP IV |
|-----------|------|-------|--------|-------|
| Eficiência mínima | 99% | 97% | 91% | 84% |
| Raio de rolagem (r) | 20 m | 30 m | 45 m | 60 m |
| Tamanho de malha | 5×5 m | 10×10 m | 15×15 m | 20×20 m |
| Ângulo de proteção (α) | Varia com altura | Varia com altura | Varia com altura | Varia com altura |

### Métodos de Dimensionamento do SPDAe

#### 1. Método da Esfera Rolante (Rolling Sphere)
- Simula uma esfera de raio r (conforme NP) rolando sobre a estrutura
- Qualquer ponto tocado pela esfera necessita de captor
- Mais preciso para estruturas complexas

#### 2. Método da Malha (Mesh Method)
- Malha condutora colocada sobre a cobertura
- Dimensões da malha conforme NP (tabela acima)
- Aplicável a coberturas planas ou levemente inclinadas

#### 3. Método do Ângulo de Proteção (Protective Angle)
- Zona protegida forma um cone com ângulo α a partir do topo do captor
- Ângulo varia com a altura do captor e o NP
- Limitado a estruturas simples de pequena altura

**Nota:** Para estruturas complexas, o método da esfera rolante é o recomendado. Os três métodos podem ser combinados.

### Distância de Separação (s)

Para evitar faíscas perigosas entre o SPDAe e elementos metálicos internos:

```
s = ki × (kc / km) × l
```

Onde:
- **ki**: fator dependente do NP (0,08 para NP I; 0,06 para NP II; 0,04 para NP III e IV)
- **kc**: fator dependente da corrente no condutor
- **km**: fator dependente do material isolante (1 para ar; 0,5 para concreto/tijolos)
- **l**: comprimento do condutor de descida desde o captor até o ponto em questão

Se a separação física não for possível → **equipotencialização obrigatória**.

### Materiais e Seções Mínimas

**Para condutores de descida e captores:**

| Material | Seção Mínima (mm²) | Espessura mínima (mm) |
|----------|--------------------|-----------------------|
| Cobre | 50 | — |
| Alumínio | 70 | — |
| Aço galvanizado | 50 | 2,5 |
| Aço inoxidável | 50 | — |

**Para hastes de captação:**

| Material | Diâmetro mínimo |
|----------|-----------------|
| Cobre maciço | 16 mm² (seção) |
| Cobre tubular | 20 mm (diâmetro ext.) |
| Aço coberto com cobre | 16 mm (diâmetro) |
| Aço galvanizado | 16 mm (diâmetro) |

---

## PARTE 4 — Sistemas Elétricos e Eletrônicos Internos (NBR 5419-4)

### Conceito de LPZ (Lightning Protection Zones)

As Zonas de Proteção delimitam regiões com diferentes níveis de risco eletromagnético:

| Zona | Descrição | Risco |
|------|-----------|-------|
| LPZ 0A | Exterior à estrutura — sujeito ao raio direto e campo eletromagnético total | Máximo |
| LPZ 0B | Exterior protegido pelo SPDAe — sem risco de raio direto, campo total | Alto |
| LPZ 1 | Interior da estrutura — atenuação parcial do campo | Médio |
| LPZ 2+ | Recintos internos com blindagem adicional | Baixo |

### DPS — Dispositivos de Proteção contra Surtos

**Classificação por Ensaio:**

| Classe | Aplicação | Local de Instalação |
|--------|-----------|---------------------|
| Classe I (Tipo 1) | Proteção contra surtos por raio direto | QG/QDG — entrada da instalação |
| Classe II (Tipo 2) | Proteção contra surtos por indução | QDs principais e secundários |
| Classe III (Tipo 3) | Proteção fina junto ao equipamento | Próximo a equipamentos sensíveis |

**Parâmetros Chave dos DPS:**

| Parâmetro | Símbolo | Descrição |
|-----------|---------|-----------|
| Tensão máxima de operação contínua | Uc | Tensão máxima que o DPS suporta continuamente |
| Nível de proteção em tensão | Up | Tensão máxima nos terminais durante o surto |
| Corrente de descarga nominal | In | Corrente de ensaio (DPS Classe II) |
| Corrente de impulso | Iimp | Corrente de ensaio (DPS Classe I) |
| Corrente máxima de descarga | Imax | Corrente máxima suportada uma vez |

**Coordenação entre DPS:**

- Distância mínima por cabo entre DPS Classe I e Classe II: **≥ 10 m** (ou coordenação comprovada pelo fabricante)
- Nível de proteção em tensão (Up) deve ser inferior à tensão suportável do equipamento a proteger
- Tensão suportável de impulso (Uw) conforme categoria da instalação:

| Categoria | Uw (230/400 V) | Exemplos |
|-----------|----------------|----------|
| IV | 6 kV | Medidores, equipamentos de entrada |
| III | 4 kV | Quadros, equipamentos fixos |
| II | 2,5 kV | Equipamentos domésticos, tomadas |
| I | 1,5 kV | Equipamentos eletrônicos sensíveis |

### Equipotencialização para Proteção contra Raios (EQP)

**Barra de Equipotencialização Principal (BEP):**
- Conecta ao aterramento: condutores de descida, tubulações metálicas, estruturas metálicas, PE da instalação elétrica, blindagens de cabos

**Equipotencialização nas Fronteiras de LPZ:**
- Na passagem de LPZ 0 → LPZ 1: equipotencialização de condutores metálicos + DPS Classe I em condutores ativos
- Na passagem de LPZ 1 → LPZ 2: DPS Classe II + equipotencialização adicional

### Blindagem Eletromagnética

**Malha de blindagem da estrutura (MS — Mesh Size):**

| NP | Dimensão máxima da malha |
|----|--------------------------|
| I | 5 m × 5 m |
| II | 10 m × 10 m |
| III/IV | 20 m × 20 m |

---

## Critérios de Verificação do Projeto SPDA

### Checklist de Conformidade

#### SPDAe — Sistema Externo

- [ ] Nível de Proteção definido com base na análise de risco (NBR 5419-2)
- [ ] Método de dimensionamento dos captores especificado e correto (esfera rolante, malha ou ângulo)
- [ ] Cobertura da zona de proteção verificada para toda a estrutura
- [ ] Espaçamento entre condutores de descida conforme NP
- [ ] Seção dos condutores de captação e descida conforme tabela de materiais
- [ ] Sistema de aterramento projetado (resistência < 10 Ω recomendado)
- [ ] Distância de separação (s) calculada ou equipotencialização prevista
- [ ] Juntas de medição (test links) previstas nos condutores de descida

#### SPDAi — Sistema Interno

- [ ] Zonas LPZ definidas na planta
- [ ] DPS Classe I previsto no QG/QDG (fronteira LPZ 0 → 1)
- [ ] DPS Classe II previsto nos QDs principais (fronteira LPZ 1 → 2)
- [ ] DPS Classe III previsto junto a equipamentos sensíveis (se aplicável)
- [ ] Coordenação entre DPS verificada (distância ≥ 10 m ou coordenação por fabricante)
- [ ] Nível de proteção Up dos DPS inferior à tensão suportável Uw dos equipamentos
- [ ] BEP (Barra de Equipotencialização Principal) prevista
- [ ] Equipotencialização de tubulações, estruturas e blindagens prevista

---

## Classificação de Não Conformidades

| Severidade | Critério | Exemplos |
|------------|----------|---------|
| ❌ CRÍTICO | Risco imediato à vida ou patrimônio | Sem SPDA em estrutura com R > RT; ausência de DPS Classe I; captor sem condutor de descida; condutor de descida sem aterramento |
| ⚠️ ATENÇÃO | Conformidade parcial ou ambígua | Espaçamento de condutores de descida acima do limite; seção de condutor abaixo do mínimo; ausência de junta de medição; DPS sem coordenação verificada |
| ✅ CONFORME | Dentro dos parâmetros normativos | — |

---

## Normas Correlatas e Referências Cruzadas

| Norma | Assunto |
|-------|---------|
| ABNT NBR 5419-1:2015 | Princípios gerais do SPDA |
| ABNT NBR 5419-2:2015 | Gerenciamento de risco |
| ABNT NBR 5419-3:2015 | Danos físicos e perigos à vida |
| ABNT NBR 5419-4:2015 | Sistemas elétricos e eletrônicos internos |
| ABNT NBR IEC 61643-11 | DPS para sistemas de baixa tensão — Parte 11: Requisitos e métodos de ensaio |
| ABNT NBR IEC 61643-12 | DPS para sistemas de baixa tensão — Parte 12: Princípios de seleção e aplicação |
| ABNT NBR 5410:2004 | Instalações elétricas de baixa tensão (interface com DPS) |
| IEC 62305 (série) | Equivalente internacional da NBR 5419 |
