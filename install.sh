#!/usr/bin/env bash
# Installs this best-practices ruleset into a target location.
#
# Usage:
#   ./install.sh global [--force]    # ~/.claude/rules/best-practices/, ~/.claude/best-practices/BEST_PRACTICES.md, ~/.claude/agents/
#   ./install.sh lean                # token-lean global setup for Claude Code, see lean/install-lean.sh
#   ./install.sh uninstall-lean      # reverts the lean install, see lean/uninstall-lean.sh
#   ./install.sh uninstall global|project [path]   # reverts global or project, see uninstall.sh
#   ./install.sh project [path]      # <path>/.claude/{rules,best-practices,agents}/... ; path defaults to the current directory
#                                     # also gitignores the installed paths in that project (see below)
#
# Layout matters here: rules/common/ and rules/web/ go under .claude/rules/ because
# Claude Code auto-loads every *.md there as a standing instruction — that's the
# actual enforcement mechanism. BEST_PRACTICES.md is a *separate*, human/agent-facing
# consolidated copy of the exact same content, so it is installed OUTSIDE .claude/rules/
# (under .claude/best-practices/) specifically so it does NOT get auto-loaded a second
# time as a redundant, drifting duplicate of what rules/common+web already provide.
#
# Safe to re-run: it copies (overwrites) rather than merges, and never deletes
# files it didn't create in a previous run of this script.
#
# Duplicate-ruleset detection: before copying rules/common + rules/web, this script
# scans sibling folders under .claude/rules/ for a byte-for-byte identical common/ and
# web/ (e.g. an older local install of the same content under a different folder
# name). If found, it skips the rules copy entirely rather than loading the exact same
# instructions into every Claude Code session twice — only BEST_PRACTICES.md and the
# agent get installed in that case. This check requires an EXACT match on purpose: if
# your other folder has since diverged even slightly, that's a real difference, not a
# duplicate, and both get installed as designed.
#
# Why gitignore in "project" mode: this is developer tooling config (an opinionated
# standard + an agent that helps write code), not project source. It should never
# end up committed/pushed into someone else's repo, a work/client project, or shared
# with teammates who didn't ask for it — so the installed paths are added to that
# project's .gitignore automatically, under a clearly marked block you can remove
# by hand if you ever do want to commit and share them intentionally.

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MODE="${1:-}"

case "$MODE" in
  uninstall-lean)
    exec bash "$SCRIPT_DIR/lean/uninstall-lean.sh"
    ;;
  uninstall)
    shift
    exec bash "$SCRIPT_DIR/uninstall.sh" "$@"
    ;;
  lean)
    exec bash "$SCRIPT_DIR/lean/install-lean.sh"
    ;;
  global)
    DEST_RULES="$HOME/.claude/rules/best-practices"
    DEST_DOC="$HOME/.claude/best-practices"
    DEST_AGENTS="$HOME/.claude/agents"
    ;;
  project)
    TARGET="${2:-.}"
    DEST_RULES="$TARGET/.claude/rules/best-practices"
    DEST_DOC="$TARGET/.claude/best-practices"
    DEST_AGENTS="$TARGET/.claude/agents"
    ;;
  -h|--help|help|"")
    sed -n '3,10p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'
    exit 0
    ;;
  *)
    echo "Usage: $0 lean | uninstall-lean | global | project [path] | uninstall global|project [path]" >&2
    exit 1
    ;;
esac

# A lean install auto-loads core.md, a condensed copy of these rules. Adding the full
# rules next to it loads the same instructions twice, which defeats lean. Refuse unless
# the caller opts in with --force.
if [ "$MODE" != "project" ] && [ -f "$DEST_RULES/core.md" ] && [ "${2:-}" != "--force" ]; then
  echo "A lean install is present ($DEST_RULES/core.md)." >&2
  echo "Installing the full rules too would load them twice. Re-run with: $0 global --force" >&2
  exit 1
fi

mkdir -p "$DEST_DOC" "$DEST_AGENTS"

RULES_ROOT="$(dirname "$DEST_RULES")"
DUPLICATE_OF=""
if [ -d "$RULES_ROOT" ]; then
  for candidate in "$RULES_ROOT"/*/; do
    candidate="${candidate%/}"
    [ -d "$candidate" ] || continue
    [ "$(basename "$candidate")" = "best-practices" ] && continue
    if [ -d "$candidate/common" ] && [ -d "$candidate/web" ] \
      && diff -rq "$SCRIPT_DIR/rules/common" "$candidate/common" >/dev/null 2>&1 \
      && diff -rq "$SCRIPT_DIR/rules/web" "$candidate/web" >/dev/null 2>&1; then
      DUPLICATE_OF="$candidate"
      break
    fi
  done
fi

if [ -n "$DUPLICATE_OF" ]; then
  echo "Skipped rules copy: identical common/ and web/ already installed at $DUPLICATE_OF"
  echo "(that folder is already auto-loaded by Claude Code — no need to duplicate it)"
else
  mkdir -p "$DEST_RULES"
  cp -R "$SCRIPT_DIR/rules/common" "$DEST_RULES/"
  cp -R "$SCRIPT_DIR/rules/web" "$DEST_RULES/"
  echo "Installed rules to:      $DEST_RULES  (auto-loaded by Claude Code)"
fi

cp "$SCRIPT_DIR/BEST_PRACTICES.md" "$DEST_DOC/BEST_PRACTICES.md"
cp "$SCRIPT_DIR/agents/best-practices-guardian.md" "$DEST_AGENTS/best-practices-guardian.md"

echo "Installed reference to:  $DEST_DOC/BEST_PRACTICES.md  (NOT auto-loaded — read explicitly by the agent, or by hand)"
echo "Installed agent to:      $DEST_AGENTS/best-practices-guardian.md"

if [ "$MODE" = "project" ]; then
  GITIGNORE="$TARGET/.gitignore"
  MARKER_START="# --- ai-dev-playbook: developer tooling, never commit (installed by install.sh) ---"
  MARKER_END="# --- end ai-dev-playbook ---"
  if [ ! -f "$GITIGNORE" ] || ! grep -qF "$MARKER_START" "$GITIGNORE" 2>/dev/null; then
    {
      echo ""
      echo "$MARKER_START"
      echo ".claude/rules/best-practices/"
      echo ".claude/best-practices/"
      echo ".claude/agents/best-practices-guardian.md"
      echo "$MARKER_END"
    } >> "$GITIGNORE"
    echo "Gitignored installed paths in: $GITIGNORE"
  else
    echo "Gitignore entries already present in: $GITIGNORE"
  fi
fi

echo ""
echo "Claude Code will auto-load *.md files under .claude/rules/ as project/global instructions."
echo "Invoke the agent with: Task/Agent tool, subagent_type: best-practices-guardian"
