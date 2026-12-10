---
name: orcamento-gerenciar-calendario
description: "Consulta e edita o calendário de dias especiais do planejamento da obra aberta no AltoQi Visus (Orçamento) pelo MCP: feriados, pontos facultativos e jornadas reduzidas. GRAVA. Use quando o usuário pedir \"cadastra os feriados\", \"adiciona feriado\", \"mostra os feriados da obra\", \"inclui o carnaval no calendário\", \"jornada reduzida em\", \"remove feriado\", \"calendário da obra\" ou variações."
---

# Gerenciar Calendário

Consulta, adiciona, atualiza e remove dias especiais do calendário de planejamento da obra — feriados, pontos facultativos e dias com jornada reduzida.

## Modos de operação

- **Consultar:** "mostra os feriados", "quais dias especiais estão cadastrados"
- **Adicionar/Atualizar:** "adiciona feriado em [data]", "cadastra os feriados nacionais de [ano]"
- **Remover:** "remove o feriado de [data]", "apaga o [data] do calendário"

## Obter sessionId

Se não disponível no contexto:
1. Chamar `projects-list_sessions`.
2. Com uma sessão, usar automaticamente. Com múltiplas, pedir escolha.
3. Se indisponível, solicitar o ID diretamente.

## Estrutura de um dia especial

| Campo      | Tipo    | Descrição                              |
|------------|---------|----------------------------------------|
| `data`     | string  | Data no formato `yyyy-MM-dd`           |
| `descricao`| string  | Nome do feriado/evento                 |
| `diaUtil`  | boolean | `true` = dia útil, `false` = não útil  |
| `hora`     | int     | Horas da jornada (padrão da obra)      |
| `minutos`  | int     | Minutos complementares da jornada      |

## Modo: Consultar

Chamar `visus-get_special_days(sessionId)` e apresentar:

```
CALENDÁRIO DE DIAS ESPECIAIS — [Nome da Obra]
Total: [N] dias cadastrados

DATA        | DESCRIÇÃO                  | ÚTIL? | JORNADA
[yyyy-MM-dd]| [Descrição]               | Não   | —
[yyyy-MM-dd]| [Descrição]               | Sim   | [H]h[M]min
...
```

Se não houver dias cadastrados, informar e perguntar se o usuário quer adicionar os feriados nacionais do ano corrente.

## Modo: Adicionar/Atualizar

Se o usuário pedir "feriados nacionais de [ano]", gerar automaticamente a lista com:
- Confraternização Universal (01/01)
- Carnaval (calcular data — segunda e terça, 47 dias antes da Páscoa)
- Sexta-feira Santa (calcular — 2 dias antes da Páscoa)
- Tiradentes (21/04)
- Dia do Trabalho (01/05)
- Corpus Christi (calcular — 60 dias após a Páscoa)
- Independência (07/09)
- Nossa Sra. Aparecida (12/10)
- Finados (02/11)
- Proclamação da República (15/11)
- Natal (25/12)

Apresentar a lista gerada para confirmação antes de enviar:

```
DIAS A CADASTRAR
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
[data] | [Descrição] | Não útil
...
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
[N] dias serão adicionados/atualizados.
Confirma? (sim/não)
```

Somente após confirmação:
```
visus-update_special_days(sessionId, dias: [array com todos os dias])
```

Depois chamar `project-save(sessionId)`.

Para dias individuais informados pelo usuário: perguntar descrição, se é dia útil e se tem jornada reduzida (quantas horas).

## Modo: Remover

Apresentar os dias cadastrados e confirmar quais serão removidos:

```
DIAS A REMOVER
[data] | [Descrição]
...
Confirma remoção? (sim/não)
```

Somente após confirmação:
```
visus-delete_special_days(sessionId, datas: ["yyyy-MM-dd", ...])
```

Depois chamar `project-save(sessionId)`.

## Resultado

Após qualquer operação de escrita, chamar `visus-get_special_days(sessionId)` para confirmar o estado atualizado e apresentar o calendário revisado ao usuário.

Informar que a alteração do calendário impacta os dias úteis calculados no planejamento — recomendável revisar a skill `custo-vs-cronograma` após alterações significativas.
