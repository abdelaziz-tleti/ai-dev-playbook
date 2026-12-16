# Changelog

## Unreleased

- `./install.sh lean` also installs `save-session` and `resume-session` skills (save a session handoff note, resume from the last 10 by number).

## 1.4.0

- Installable as a Claude Code plugin (`ai-dev-playbook`): skills, review agent, core rules at session start. Marketplace now lists it next to `lean-status`.

## 1.3.0

- Added `./install.sh uninstall global|project [path]` (removes unmodified installed files and the project `.gitignore` block).

## 1.2.1

- CI: hook and status line tests; Dependabot for GitHub Actions.

## 1.2.0

- Added `./install.sh uninstall-lean` (removes the CLAUDE.md block and unmodified installed files; settings.json untouched).
- CI: idempotency, uninstall and global-mode checks; checkout without persisted credentials.
- `core.md`: removed duplicated wording.

## 1.1.1

- Project renamed to `ai-dev-playbook`; the installer migrates `ai-engineering-playbook` CLAUDE.md markers.

## 1.1.0

- Lean CLAUDE.md block: ultra-compact answers by default, explanations only on request.

## 1.0.0

- First public release (briefly published as `ai-engineering-playbook`, renamed back to `ai-dev-playbook`).
- Modes: `lean` (condensed always-loaded rules, recommended), `global`, `project`.
- `global` refuses to run over a lean install unless `--force`, to avoid loading the rules twice.
- Optional hooks: `effort-reminder.sh` (no context tokens), `stop-tsc-diff.py`.
- `lean-status` plugin: status line with model, effort, context and cost.
- Renamed from `ai-dev-playbook`; the installer migrates the old CLAUDE.md block markers.
