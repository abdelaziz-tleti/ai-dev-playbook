#!/usr/bin/env python3
"""Stop hook: block the end of a turn when the type check reports errors on lines
changed in the working tree (vs HEAD, plus untracked files).

Pre-existing errors on untouched lines are ignored, so a repo with a dirty
baseline does not block every turn. Exit 2 sends stderr back to Claude.

Usage (in a project's .claude/settings.local.json):
  "command": "python3 ~/.claude/hooks/stop-tsc-diff.py npx vue-tsc --noEmit -p tsconfig.app.json"
"""
import json
import os
import re
import subprocess
import sys

EXTENSIONS = (".ts", ".tsx", ".vue", ".mts", ".cts")
ERROR_LINE = re.compile(r"^(?P<file>[^\s(]+)\((?P<line>\d+),\d+\): error ")
HUNK = re.compile(r"^@@ -\S+ \+(\d+)(?:,(\d+))? @@")
MAX_REPORTED = 30


def git(*args):
    return subprocess.run(["git", "-c", "core.quotepath=off", *args], capture_output=True, text=True).stdout


def repo_path(path, root):
    """Normalize a path printed by the type checker (cwd-relative or absolute) to repo-root-relative."""
    return os.path.relpath(os.path.abspath(path), root)


def changed_lines():
    """Map file -> set of added line numbers; None means every line (untracked)."""
    changed = {}
    current = None
    for row in git("diff", "-U0", "--no-color", "HEAD").splitlines():
        if row.startswith("+++ "):
            path = row[4:]
            current = path[2:] if path.startswith("b/") else None
            if current and current.endswith(EXTENSIONS):
                changed.setdefault(current, set())
            else:
                current = None
            continue
        match = HUNK.match(row)
        if match and current:
            start, count = int(match.group(1)), int(match.group(2) or 1)
            changed[current].update(range(start, start + count))
    for path in git("ls-files", "--full-name", "--others", "--exclude-standard").splitlines():
        if path.endswith(EXTENSIONS):
            changed[path] = None
    return changed


def main():
    command = sys.argv[1:]
    if not command:
        sys.exit("stop-tsc-diff.py: missing type-check command")
    try:
        json.load(sys.stdin)
    except ValueError:
        pass
    changed = changed_lines()
    if not changed:
        return
    root = git("rev-parse", "--show-toplevel").strip()
    try:
        result = subprocess.run(command, capture_output=True, text=True)
    except OSError as e:
        print(f"Type check could not start ({e}). Run it yourself before claiming done.", file=sys.stderr)
        sys.exit(2)
    output = result.stdout + result.stderr
    if result.returncode != 0 and not any(ERROR_LINE.match(row) for row in output.splitlines()):
        print(f"Type check failed without type errors (exit {result.returncode}):\n{output[-2000:]}", file=sys.stderr)
        sys.exit(2)
    errors = []
    for row in output.splitlines():
        match = ERROR_LINE.match(row)
        if not match:
            continue
        lines = changed.get(repo_path(match.group("file"), root), set())
        if lines is None or int(match.group("line")) in lines:
            errors.append(row)
    if errors:
        shown = "\n".join(errors[:MAX_REPORTED])
        more = f"\n... and {len(errors) - MAX_REPORTED} more" if len(errors) > MAX_REPORTED else ""
        print(f"Type errors on lines you changed ({len(errors)}). Fix them before finishing:\n{shown}{more}",
              file=sys.stderr)
        sys.exit(2)


if __name__ == "__main__":
    main()
