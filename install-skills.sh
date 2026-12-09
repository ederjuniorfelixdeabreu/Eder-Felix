#!/usr/bin/env bash
# Instala globalmente (~/.claude) as skills deste repositório, o bloco handoff-ultra no
# ~/.claude/CLAUDE.md e o hook SessionStart em ~/.claude/settings.json.
# Uso: ./install-skills.sh [--force] [--no-hook] [--no-claude-md] [--dry-run]
#  --force          sobrescreve skills já existentes (padrão: pula as existentes)
#  --no-hook        não altera settings.json
#  --no-claude-md   não altera CLAUDE.md
#  --dry-run        só mostra o que faria
set -euo pipefail
FORCE=0; HOOK=1; CMD=1; DRY=0
for a in "$@"; do case "$a" in
  --force) FORCE=1;; --no-hook) HOOK=0;; --no-claude-md) CMD=0;; --dry-run) DRY=1;;
  -h|--help) sed -n 2,9p "$0"; exit 0;; *) echo "opção desconhecida: $a" >&2; exit 2;; esac; done

SRC="$(cd "$(dirname "$0")" && pwd)/.claude/skills"
CLAUDE_HOME="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
DST="$CLAUDE_HOME/skills"
[ -d "$SRC" ] || { echo "Pasta de origem não encontrada: $SRC" >&2; exit 1; }
run(){ if [ "$DRY" = 1 ]; then echo "[dry-run] $*"; else "$@"; fi; }

run mkdir -p "$DST"
ok=0; skip=0
for d in "$SRC"/*/; do
  n="$(basename "$d")"; [ -f "$d/SKILL.md" ] || continue
  if [ -e "$DST/$n" ] && [ "$FORCE" = 0 ]; then skip=$((skip+1)); continue; fi
  if [ -e "$DST/$n" ]; then run rm -rf -- "${DST:?}/$n"; fi
  run cp -r "$d" "$DST/$n"; ok=$((ok+1))
done
echo "Skills: $ok instaladas, $skip já existentes (use --force para sobrescrever)."

# --- CLAUDE.md global (bloco idempotente entre marcadores) ---
if [ "$CMD" = 1 ] && [ -f "$(dirname "$SRC")/../CLAUDE.md" ]; then
  BLOCK="$(sed -n '/<!-- handoff-ultra:start -->/,/<!-- handoff-ultra:end -->/p' "$(dirname "$SRC")/../CLAUDE.md")"
  TARGET="$CLAUDE_HOME/CLAUDE.md"
  if [ -n "$BLOCK" ]; then
    if [ -f "$TARGET" ] && grep -q 'handoff-ultra:start' "$TARGET"; then echo "CLAUDE.md: bloco handoff-ultra já presente."
    elif [ "$DRY" = 1 ]; then echo "[dry-run] adicionaria bloco handoff-ultra em $TARGET"
    else printf '\n%s\n' "$BLOCK" >> "$TARGET"; echo "CLAUDE.md: bloco adicionado em $TARGET"; fi
  fi
fi

# --- Hook SessionStart (merge em settings.json, com backup) ---
if [ "$HOOK" = 1 ] && [ -f "$DST/handoff-ultra/scripts/session-start.sh" ]; then
  S="$CLAUDE_HOME/settings.json"
  CMDSTR='bash "$HOME/.claude/skills/handoff-ultra/scripts/session-start.sh"'
  [ -n "${CLAUDE_CONFIG_DIR:-}" ] && CMDSTR="bash \"$DST/handoff-ultra/scripts/session-start.sh\""
  if [ "$DRY" = 1 ]; then echo "[dry-run] mesclaria hook SessionStart em $S"
  else
    [ -f "$S" ] && cp "$S" "$S.bak.$(date +%s)"
    PY="$(command -v python3 || command -v python || true)"
    if [ -n "$PY" ]; then
      "$PY" - "$S" "$CMDSTR" <<'PYEOF'
import json, os, sys
p, cmd = sys.argv[1], sys.argv[2]
d = json.load(open(p, encoding="utf-8")) if os.path.exists(p) and os.path.getsize(p) else {}
ss = d.setdefault("hooks", {}).setdefault("SessionStart", [])
if any("handoff-ultra" in h.get("command", "") for e in ss for h in e.get("hooks", [])):
    print("settings.json: hook já presente.")
else:
    ss.append({"hooks": [{"type": "command", "command": cmd}]})
    json.dump(d, open(p, "w", encoding="utf-8"), indent=2, ensure_ascii=False)
    print("settings.json: hook SessionStart adicionado em", p)
PYEOF
    elif command -v node >/dev/null; then
      node -e '
const fs=require("fs"),[p,cmd]=process.argv.slice(1);
const d=fs.existsSync(p)&&fs.statSync(p).size?JSON.parse(fs.readFileSync(p,"utf8")):{};
d.hooks=d.hooks||{};const ss=d.hooks.SessionStart=d.hooks.SessionStart||[];
if(ss.some(e=>(e.hooks||[]).some(h=>(h.command||"").includes("handoff-ultra")))){console.log("settings.json: hook já presente.");}
else{ss.push({hooks:[{type:"command",command:cmd}]});fs.writeFileSync(p,JSON.stringify(d,null,2));console.log("settings.json: hook SessionStart adicionado em",p);}
' "$S" "$CMDSTR"
    else echo "Sem python/node: adicione manualmente o hook SessionStart ($CMDSTR) em $S"; fi
  fi
fi
echo "Pronto. Abra uma nova sessão do Claude Code e rode /skills para conferir."
