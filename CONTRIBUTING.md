# Contributing

Issues and pull requests are welcome.

## Ground rules

- Rules are plain Markdown. Keep them generic: no employer, product or codebase names.
- `BEST_PRACTICES.md` is the source of truth. `lean/core.md` is its condensed form: update both together.
- Installer changes must keep `bash -n` clean and work in a throwaway `HOME` (see CI for the exact checks).
- Never add secrets, tokens or personal paths.

## Before opening a PR

```bash
bash -n install.sh uninstall.sh lean/*.sh lean/hooks/*.sh
shellcheck -S warning install.sh uninstall.sh lean/*.sh lean/hooks/*.sh
for f in .claude-plugin/marketplace.json plugins/lean-status/.claude-plugin/plugin.json lean/settings.lean.json; do jq . "$f" >/dev/null; done
export HOME="$(mktemp -d)" && ./install.sh lean && ./install.sh uninstall-lean
```

Commit messages: `<type>: <description>` with type feat, fix, refactor, docs, test, chore, perf or ci.
