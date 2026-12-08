# handoff-ultra — instalação e verificação
Arquivos: `SKILL.md` (carregado sob demanda), `templates/` (só ao criar), `scripts/session-start.sh` (hook).
Camadas de ativação (nenhuma garante execução; juntas maximizam):
1. `description` do SKILL.md → o modelo decide carregar por contexto.
2. Bloco `handoff-ultra` no `CLAUDE.md` → regra permanente de ~6 linhas.
3. Hook `SessionStart` em `.claude/settings.json` → 1 linha só se houver HANDOFF.md.
Verificar: `/skills` (deve listar handoff-ultra) · iniciar sessão no projeto com HANDOFF.md e checar a linha `[handoff-ultra]` · `bash scripts/session-start.sh`.
Cópia global (todos os projetos): `cp -r .claude/skills/handoff-ultra ~/.claude/skills/` e replicar o hook em `~/.claude/settings.json`.
