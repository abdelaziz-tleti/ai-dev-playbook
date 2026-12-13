#!/usr/bin/env bash
# Reverts `./install.sh global` or `./install.sh project`.
# Called by `./install.sh uninstall global | project [path]`.
#
# Removes only files that are still byte-identical to this repo's copies (files you
# edited are kept). For project mode it also removes the .gitignore block.
# For the lean setup use `./install.sh uninstall-lean` instead.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MODE="${1:-}"

case "$MODE" in
  global)
    BASE="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
    ;;
  project)
    BASE="${2:-.}/.claude"
    ;;
  *)
    echo "Usage: $0 global | project [path]" >&2
    exit 1
    ;;
esac

remove_if_identical() {
  if [ -f "$2" ] && cmp -s "$1" "$2"; then
    rm "$2"
    echo "Removed $2"
  elif [ -f "$2" ]; then
    echo "Kept $2 (modified)"
  fi
}

for d in common web; do
  for f in "$SCRIPT_DIR/rules/$d"/*.md; do
    remove_if_identical "$f" "$BASE/rules/best-practices/$d/$(basename "$f")"
  done
done
remove_if_identical "$SCRIPT_DIR/BEST_PRACTICES.md" "$BASE/best-practices/BEST_PRACTICES.md"
remove_if_identical "$SCRIPT_DIR/agents/best-practices-guardian.md" "$BASE/agents/best-practices-guardian.md"

if [ "$MODE" = "project" ]; then
  GITIGNORE="${2:-.}/.gitignore"
  if [ -f "$GITIGNORE" ] && grep -qF "# --- ai-dev-playbook:" "$GITIGNORE"; then
    python3 - "$GITIGNORE" <<'PY'
import re, sys
p = sys.argv[1]
t = open(p, encoding="utf-8").read()
t = re.sub(r"\n*# --- ai-dev-playbook: .*?# --- end ai-dev-playbook ---\n?", "\n", t, count=1, flags=re.S)
open(p, "w", encoding="utf-8").write(t.strip("\n") + "\n" if t.strip() else "")
print(f"Removed gitignore block from {p}")
PY
  fi
fi

find "$BASE/rules/best-practices" "$BASE/best-practices" -type d -empty -delete 2>/dev/null || true
echo "Done."
