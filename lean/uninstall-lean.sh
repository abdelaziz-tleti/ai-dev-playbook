#!/usr/bin/env bash
# Reverts `./install.sh lean`. Called by `./install.sh uninstall-lean`.
#
# Removes the marked CLAUDE.md block, and every installed file that is still
# byte-identical to this repo's copy (files you edited are kept). settings.json is
# never touched: remove the merged deny rules and statusLine by hand if wanted.
# Backups of earlier states stay in ~/.claude/backups/.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(dirname "$SCRIPT_DIR")"
CLAUDE_DIR="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"

command -v python3 >/dev/null || { echo "python3 is required" >&2; exit 1; }

# Removes $2 only when it is identical to $1.
remove_if_identical() {
  if [ -f "$2" ] && cmp -s "$1" "$2"; then
    rm "$2"
    echo "Removed $2"
  elif [ -f "$2" ]; then
    echo "Kept $2 (modified)"
  fi
}

remove_if_identical "$SCRIPT_DIR/core.md" "$CLAUDE_DIR/rules/best-practices/core.md"
for d in common web; do
  for f in "$REPO_DIR/rules/$d"/*.md; do remove_if_identical "$f" "$CLAUDE_DIR/rules-full/$d/$(basename "$f")"; done
done
remove_if_identical "$REPO_DIR/BEST_PRACTICES.md" "$CLAUDE_DIR/best-practices/BEST_PRACTICES.md"
remove_if_identical "$REPO_DIR/agents/best-practices-guardian.md" "$CLAUDE_DIR/agents/best-practices-guardian.md"
for s in caveman token-lean save-session resume-session; do remove_if_identical "$SCRIPT_DIR/skills/$s/SKILL.md" "$CLAUDE_DIR/skills/$s/SKILL.md"; done
remove_if_identical "$SCRIPT_DIR/statusline.sh" "$CLAUDE_DIR/statusline.sh"

python3 - "$CLAUDE_DIR/CLAUDE.md" <<'PY'
import os, re, sys
path = sys.argv[1]
start, end = "<!-- ai-dev-playbook:lean start -->", "<!-- ai-dev-playbook:lean end -->"
if not os.path.exists(path):
    sys.exit(0)
text = open(path, encoding="utf-8").read()
if start not in text or end not in text:
    print(f"No lean block in {path}")
    sys.exit(0)
text = re.sub(r"\n*" + re.escape(start) + r".*?" + re.escape(end) + r"\n?", "\n", text, count=1, flags=re.S)
with open(path, "w", encoding="utf-8") as f:
    f.write(text.strip("\n") + "\n" if text.strip() else "")
print(f"Removed lean block from {path}")
PY

# Prune empty directories left behind.
find "$CLAUDE_DIR/rules-full" "$CLAUDE_DIR/best-practices" "$CLAUDE_DIR/skills/caveman" "$CLAUDE_DIR/skills/token-lean" "$CLAUDE_DIR/skills/save-session" "$CLAUDE_DIR/skills/resume-session" -type d -empty -delete 2>/dev/null || true
echo "Done. settings.json untouched. Restart Claude Code."
