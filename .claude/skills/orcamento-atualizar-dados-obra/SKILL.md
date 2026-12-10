---
name: orcamento-atualizar-dados-obra
description: "Atualiza os dados cadastrais da obra aberta no AltoQi Visus (Orçamento) pelo MCP: nome, cliente, endereço, área construída, tipo de obra, BDI e CUB, mostrando o antes e o depois. GRAVA. Use quando o usuário disser \"atualiza os dados da obra\", \"muda o cliente para\", \"a área é X m²\", \"corrige o nome da obra\", \"muda o BDI para\", \"atualiza o CUB\", \"edita o cadastro da obra\" ou variações."
---

# Atualizar Dados da Obra

Atualiza os metadados cadastrais da obra (nome, cliente, área, BDI, CUB, endereço, tipo, etc.) diretamente no Visus Desktop.

## ⚠️ Aviso importante

Esta skill **modifica dados** no Visus Desktop. Sempre exibir o resumo de alterações e confirmar com o usuário antes de executar `project-update_data`.

## Campos editáveis

| Campo          | Descrição                        | Exemplo                  |
|----------------|----------------------------------|--------------------------|
| `nome`         | Nome da obra                     | "Residencial Alpha"      |
| `cliente`      | Nome do cliente                  | "Construtora XYZ"        |
| `descricao`    | Descrição livre                  | "Edifício residencial..."  |
| `tipo`         | Tipo de obra                     | "Residencial", "Comercial" |
| `endereco`     | Endereço                         | "Rua das Flores, 100"    |
| `cidade`       | Cidade                           | "Florianópolis"          |
| `estado`       | UF                               | "SC"                     |
| `areaConstruida`| Área construída em m²           | "2500"                   |
| `areaPrivativa` | Área privativa em m²            | "1800"                   |
| `areaTerreno`  | Área do terreno em m²            | "5000"                   |
| `bdi`          | BDI geral da obra (%)            | "24.5"                   |
| `cub`          | CUB de referência (R$/m²)        | "2350.00"                |

## Obter sessionId

Se não disponível no contexto:
1. Chamar `projects-list_sessions`.
2. Com uma sessão, usar automaticamente. Com múltiplas, pedir escolha.
3. Se indisponível, solicitar o ID diretamente.

## Etapa 1: Verificar estado atual

Chamar `project-get_data(sessionId)` e apresentar os valores atuais dos campos que o usuário quer alterar:

```
DADOS ATUAIS DA OBRA
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
[Campo]     Atual: [valor]  →  Novo: [valor informado]
...
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Confirma as alterações? (sim/não)
```

Aguardar confirmação explícita antes de prosseguir.

## Etapa 2: Validações

Antes de enviar, validar:
- `bdi`: deve ser um número entre 0 e 100. Se o usuário digitou "24,5", converter para "24.5".
- `areaConstruida`, `areaPrivativa`, `areaTerreno`, `cub`: devem ser números positivos.
- `estado`: deve ser uma UF válida (2 letras maiúsculas).
- Alertar o usuário se algum valor parecer fora do esperado (ex: BDI > 50% → "⚠️ BDI acima de 50% — confirma?").

## Etapa 3: Executar atualização

Somente após confirmação, chamar `project-update_data(sessionId, [apenas os campos alterados])`.

Em seguida, chamar `project-save(sessionId)` para persistir.

## Etapa 4: Confirmar e apresentar impacto

Chamar `project-get_data(sessionId)` para verificar os novos valores e apresentar:

```
ATUALIZAÇÃO REALIZADA ✅
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
[Campo]    [Valor anterior]  →  [Novo valor]
...

IMPACTO POTENCIAL
```

Se `bdi` foi alterado: "O BDI afeta o custo total. Recomenda-se revisar o orçamento com a skill `analisar-orcamento` para verificar o novo custo total com BDI."

Se `areaConstruida` foi alterada: "O custo por m² será recalculado automaticamente na próxima análise de orçamento."

Se `cub` foi alterado: "O indicador de custo/CUB será atualizado na próxima análise."
