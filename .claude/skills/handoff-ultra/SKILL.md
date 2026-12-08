---
name: handoff-ultra
description: Memória operacional de projeto com economia máxima de tokens. Use SEMPRE que a conversa for um projeto com continuidade (código, cálculos, pesquisa, documentos, análises, multi-etapas), ao iniciar sessão em diretório com HANDOFF.md, ao concluir avanço relevante, ao tomar decisão técnica, e ao detectar contexto longo/saturado, repetição ou esquecimento de requisitos. Também quando o usuário pedir handoff, continuidade, retomar, nova sessão, /clear, "onde paramos" ou "salvar estado". Mantém HANDOFF.md (e .handoff/) para qualquer sessão retomar sem reler conversas. Não usar para pergunta isolada sem continuidade.
---

# handoff-ultra

Princípio: **carregar pouco, lembrar o essencial, executar direto.** Memória mínima suficiente. Trabalhe em silêncio: não anuncie atualizações, não resuma repetidamente, não peça confirmação para operações rotineiras e seguras.

## 1. Retomada (início de sessão em diretório de projeto)
1. Existe `HANDOFF.md` na raiz? Se sim, leia-o (e só os `.handoff/*` que a PRÓXIMA AÇÃO exigir).
2. Confira o estado real: `git status`/`git log -5` e existência/data dos arquivos listados em ARQUIVOS. Não releia arquivos grandes sem necessidade.
3. Divergência documento × arquivos → vale o **estado real**; corrija o HANDOFF e registre em DECISÕES/ESTADO uma linha `DIVERGÊNCIA: …`.
4. Não repita itens CONCLUÍDOS (validados). Continue direto pela PRÓXIMA AÇÃO. Sem perguntas de confirmação desnecessárias.
5. Sem acesso a arquivos: declare uma vez que o estado foi inferido só da conversa.

Sem `HANDOFF.md`: se já há projeto com continuidade (vários arquivos/etapas, cálculos reutilizáveis, decisões, trabalho que continuará) → crie-o a partir de `templates/HANDOFF.md`. Se for pergunta/tarefa isolada → **não crie arquivos**.

## 2. Quando atualizar (somente mudança relevante)
Funcionalidade concluída · mudança de arquitetura · decisão técnica · correção de erro significativo · mudança de parâmetros/requisitos · mudança da próxima etapa · risco de perda de contexto.
Atualize **incrementalmente** (edite as linhas afetadas; nunca reescreva tudo sem necessidade). Atualize logo após o avanço, sem esperar pedido.

## 3. Saturação de contexto
Sinais: conversa muito longa, respostas repetitivas, decisões/requisitos esquecidos, releitura dos mesmos arquivos, compactação iminente. Ação: **primeiro grave o estado atual no HANDOFF.md**, depois continue o trabalho. Nunca execute `/clear`, encerre sessão ou descarte contexto por conta própria. Se o usuário pedir handoff/nova sessão/`/clear`: atualize o HANDOFF.md imediatamente, confirme em 1 linha (caminho + PRÓXIMA AÇÃO) e pare.

## 4. Formato do HANDOFF.md (somente estas seções, nesta ordem)
OBJETIVO · ESTADO · CONCLUÍDO · PENDÊNCIAS (P0 crítico, P1 essencial, P2 importante, P3 opcional) · DECISÕES · ARQUIVOS (caminho → responsabilidade; sem conteúdo) · PRÓXIMA AÇÃO (uma só: arquivo-alvo + critério de conclusão).
Alvo: 1–2 páginas; pode crescer se a complexidade técnica exigir. Nunca corte dado técnico essencial para caber. Excesso detalhado vai para `.handoff/` e o HANDOFF.md só aponta.

## 5. Economia de tokens
- Referencie `arquivo:linha`/função/módulo; não copie código, conversas ou documentação existente.
- Remova redundância, histórico irrelevante e tentativas descartadas (guarde só o motivo se evitar repetir o erro: "descartado X porque Y").
- Não repita pesquisa, cálculo ou verificação já concluída, salvo necessidade técnica; registre o resultado onde estiver.
- Não carregue auxiliares sem necessidade.

## 6. Integridade técnica (inegociável)
- Nunca invente resultado, implementação ou decisão.
- Marque cada item com um nível: `[plan]` planejado · `[impl]` implementado · `[exec]` executado · `[test]` testado · `[val]` validado (por quem/como). Código escrito ≠ validado.
- Preserve **exatamente** números, fórmulas, unidades, parâmetros, versões, normas (com edição/ano). Marque o não confirmado como `[?]`.
- Mudar decisão anterior exige registrar a justificativa (data, motivo, impacto).
- Nunca registrar senhas, tokens, chaves ou credenciais; cite apenas o nome da variável/local.
- Inspecione os arquivos reais antes de afirmar o estado.

## 7. Auxiliares em `.handoff/` (crie só se necessário; HANDOFF.md vira índice)
`DECISOES.md` (histórico de decisões) · `REFERENCIAS.md` (normas, fontes, edição) · `CALCULOS.md` (métodos/parâmetros não documentados no código) · `PENDENCIAS.md` (problemas técnicos detalhados). Formatos em `templates/`.

## 8. Ativação e limites
- Ativação por contexto depende do modelo ler a `description`; **não é execução garantida**. Reforços instalados: bloco no `CLAUDE.md` e hook `SessionStart` (`scripts/session-start.sh`) que só emite 1 linha se houver HANDOFF.md. Verificação: ver `README.md` desta pasta.
- Se outra skill/instrução impor formato próprio de memória, mantenha HANDOFF.md como fonte de continuidade e referencie, sem duplicar.
