#!/usr/bin/env bash
# SessionStart hook: custo ~0 tokens. Emite 1 linha só se existir HANDOFF.md.
d="${CLAUDE_PROJECT_DIR:-$PWD}"
if [ -f "$d/HANDOFF.md" ]; then
  echo "[handoff-ultra] HANDOFF.md presente em $d: leia-o, confira o estado real dos arquivos e retome pela PRÓXIMA AÇÃO sem repetir o concluído."
fi
exit 0
