#!/usr/bin/env bash
# Token-lean global install for Claude Code. Called by `./install.sh lean`.
#
# Auto-loads only lean/core.md (~10 KB) instead of the full rules (~45 KB); the
# full rules go to ~/.claude/rules-full/ and are read on demand. Also installs the
# caveman and token-lean skills, a context status line, merges token settings into
# ~/.claude/settings.json and adds a marked block to ~/.claude/CLAUDE.md.
#
# Safe to re-run. Every file it replaces is copied first to
# ~/.claude/backups/ai-engineering-playbook-<timestamp>/. Existing settings are merged,
# never overwritten: env keys and statusLine are only added when absent.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_DIR="$(dirname "$SCRIPT_DIR")"
CLAUDE_DIR="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
BACKUP_DIR="$CLAUDE_DIR/backups/ai-engineering-playbook-$(date +%Y%m%d-%H%M%S)-$$"

command -v python3 >/dev/null || { echo "python3 is required" >&2; exit 1; }
mkdir -p "$CLAUDE_DIR"

# Keeps the path relative to $CLAUDE_DIR so same-named files never overwrite each other.
backup() {
  [ -e "$1" ] || return 0
  local rel="${1#"$CLAUDE_DIR"/}"
  mkdir -p "$BACKUP_DIR/$(dirname "$rel")"
  cp -R "$1" "$BACKUP_DIR/$rel"
}

# Copies $1 to $2 unless identical; backs up a differing destination first.
install_file() {
  if [ -f "$2" ] && cmp -s "$1" "$2"; then return 0; fi
  backup "$2"
  mkdir -p "$(dirname "$2")"
  cp "$1" "$2"
  echo "Installed $2"
}

# 1. Auto-loaded rules: core.md only. Skip if an identical copy is already loaded elsewhere.
RULES_DIR="$CLAUDE_DIR/rules"
EXISTING_CORE=""
if [ -d "$RULES_DIR" ]; then
  while IFS= read -r f; do
    if cmp -s "$f" "$SCRIPT_DIR/core.md"; then EXISTING_CORE="$f"; break; fi
  done < <(find "$RULES_DIR" -name 'core.md' -type f)
fi
if [ -n "$EXISTING_CORE" ] && [ "$EXISTING_CORE" != "$RULES_DIR/best-practices/core.md" ]; then
  echo "Skipped core.md: identical copy already auto-loaded at $EXISTING_CORE"
else
  install_file "$SCRIPT_DIR/core.md" "$RULES_DIR/best-practices/core.md"
fi
# A previous `./install.sh global` loads the full rules: move them out to avoid loading them twice.
for d in common web; do
  if [ -d "$RULES_DIR/best-practices/$d" ]; then
    backup "$RULES_DIR/best-practices/$d"
    rm -rf "$RULES_DIR/best-practices/$d"
    echo "Moved full rules out of auto-load: $RULES_DIR/best-practices/$d (backup in $BACKUP_DIR)"
  fi
done

# 2. Full rules and reference, not auto-loaded.
for d in common web; do
  mkdir -p "$CLAUDE_DIR/rules-full/$d"
  for f in "$REPO_DIR/rules/$d"/*.md; do install_file "$f" "$CLAUDE_DIR/rules-full/$d/$(basename "$f")"; done
done
if [ -L "$CLAUDE_DIR/best-practices/BEST_PRACTICES.md" ]; then
  echo "Skipped BEST_PRACTICES.md: $CLAUDE_DIR/best-practices/BEST_PRACTICES.md is a symlink"
else
  install_file "$REPO_DIR/BEST_PRACTICES.md" "$CLAUDE_DIR/best-practices/BEST_PRACTICES.md"
fi
install_file "$REPO_DIR/agents/best-practices-guardian.md" "$CLAUDE_DIR/agents/best-practices-guardian.md"

# 3. Skills and status line.
for s in caveman token-lean; do
  install_file "$SCRIPT_DIR/skills/$s/SKILL.md" "$CLAUDE_DIR/skills/$s/SKILL.md"
done
install_file "$SCRIPT_DIR/statusline.sh" "$CLAUDE_DIR/statusline.sh"
chmod +x "$CLAUDE_DIR/statusline.sh"
command -v jq >/dev/null || echo "Warning: jq not found, the status line needs it (brew install jq / apt install jq)"

# 4. Merge settings: union of deny rules, env keys and statusLine only when absent.
backup "$CLAUDE_DIR/settings.json"
python3 - "$CLAUDE_DIR/settings.json" "$SCRIPT_DIR/settings.lean.json" <<'PY'
import json, os, sys
path, lean_path = sys.argv[1], sys.argv[2]
try:
    current = json.load(open(path, encoding="utf-8")) if os.path.exists(path) else {}
except ValueError as e:
    sys.exit(f"Cannot parse {path} ({e}); fix it or merge lean/settings.lean.json by hand")
lean = json.load(open(lean_path, encoding="utf-8"))
env = {**lean["env"], **(current.get("env") or {})}
perms = current.get("permissions") or {}
deny = perms.get("deny") or []
deny = deny + [r for r in lean["permissions"]["deny"] if r not in deny]
merged = {**current, "env": env, "permissions": {**perms, "deny": deny}}
if not merged.get("statusLine"):
    merged["statusLine"] = lean["statusLine"]
tmp = path + ".tmp"
with open(tmp, "w", encoding="utf-8") as f:
    json.dump(merged, f, indent=2, ensure_ascii=False)
    f.write("\n")
os.replace(tmp, path)
print(f"Merged settings into {path}")
PY

# 5. CLAUDE.md block (response style + default task rules), replaced in place on re-run.
backup "$CLAUDE_DIR/CLAUDE.md"
python3 - "$CLAUDE_DIR/CLAUDE.md" "$SCRIPT_DIR/CLAUDE.block.md" "$REPO_DIR/BEST_PRACTICES.md" <<'PY'
import os, re, sys
path, block_path, bp_path = sys.argv[1], sys.argv[2], sys.argv[3]
start = "<!-- ai-engineering-playbook:lean start -->"
end = "<!-- ai-engineering-playbook:lean end -->"
rules = re.search(r"\*\*Before acting\*\*.*?Final report:[^\n]*\n", open(bp_path, encoding="utf-8").read(), re.S)
if not rules:
    sys.exit("Default task rules block not found in BEST_PRACTICES.md")
# Machine-specific exceptions (local paths, local hooks) stay out of other machines.
task_rules = re.sub(r"^[ \t]*Exception \(user decision[^\n]*\n", "", rules.group(0), flags=re.M)
block = f"{start}\n{open(block_path, encoding='utf-8').read()}{task_rules}{end}\n"
text = open(path, encoding="utf-8").read() if os.path.exists(path) else ""
# Migrate markers from earlier releases (this project was previously named ai-dev-playbook).
text = text.replace("<!-- ai-dev-playbook:lean start -->", start).replace("<!-- ai-dev-playbook:lean end -->", end)
has_start, has_end = start in text, end in text
if has_start != has_end or (has_start and text.index(start) > text.index(end)):
    sys.exit(f"Broken lean markers in {path}: fix or remove them, then re-run")
if has_start:
    text = re.sub(re.escape(start) + r".*?" + re.escape(end) + r"\n?", lambda m: block, text, count=1, flags=re.S)
    print(f"Updated lean block in {path}")
elif "invoke the `caveman` skill" in text:
    print(f"Skipped CLAUDE.md block: {path} already sets caveman/token-lean")
    sys.exit(0)
else:
    text = (text.rstrip("\n") + "\n\n" if text else "") + block
    print(f"Added lean block to {path}")
with open(path, "w", encoding="utf-8") as f:
    f.write(text)
PY

if [ -d "$BACKUP_DIR" ]; then echo "Backups: $BACKUP_DIR"; fi
echo "Done. Restart Claude Code. Optional extras (not installed): see README, section Lean install."
