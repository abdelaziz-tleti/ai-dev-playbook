# AI Dev Playbook

An opinionated engineering standard — coding style, testing, security, performance, patterns, code review, and debugging/investigation rigor — written once and reused across any project, with any AI coding agent.

This is not a linter config and not a style guide for one stack. It's a portable rulebook: plain Markdown, no build step, no dependency on a specific tool. Anything that can read a file (Claude Code, Cursor, Windsurf, a human) can use it.

## Quick Start

```bash
git clone https://github.com/abdelaziz-tleti/ai-dev-playbook.git
cd ai-dev-playbook
```

Then pick **one** of these (`./install.sh --help` lists them). It only copies files into `~/.claude` (or your project), and you can undo it with `uninstall`:

| I want... | Run |
|---|---|
| Claude Code, global, light context, with my shorter-answer defaults (opinionated: starts the `caveman` skill each session, edits a marked block of `~/.claude/CLAUDE.md`) | `./install.sh lean` |
| Only the rules, no behaviour change, on **every** project on my machine | `./install.sh global` |
| This in **one specific** repo only | `./install.sh project /path/to/repo` |

That's it — see [Lean install](#lean-install) and [Installation](#installation) below for what each does, how to verify it, and how to update later.

## Install as a Claude Code plugin

Inside Claude Code:

```
/plugin marketplace add abdelaziz-tleti/ai-dev-playbook
/plugin install ai-dev-playbook@ai-dev-playbook
```

Or in one line: `/plugin install ai-dev-playbook --marketplace abdelaziz-tleti/ai-dev-playbook`.

You get the `caveman` and `token-lean` skills, the `best-practices-guardian` agent, and the condensed core rules injected at each session start. Update with `/plugin marketplace update`, remove with `/plugin uninstall ai-dev-playbook`. A plugin cannot edit `CLAUDE.md`, `settings.json` or the status line: use `./install.sh lean` for those. Do not use both, they overlap.

## Lean install

`./install.sh lean` sets up Claude Code globally with the smallest always-loaded context. Requires `python3`; the status line also needs `jq`.

| Installed | Where | Why |
|---|---|---|
| [`lean/core.md`](lean/core.md) (~10 KB) | `~/.claude/rules/best-practices/core.md` (auto-loaded) | Condensed rules, instead of ~45 KB of full rules every session |
| `rules/common`, `rules/web`, `BEST_PRACTICES.md`, guardian agent | `~/.claude/rules-full/`, `~/.claude/best-practices/`, `~/.claude/agents/` (not auto-loaded, except the agent) | Full detail, read on demand |
| `caveman`, `token-lean`, `save-session` and `resume-session` skills | `~/.claude/skills/` | Shorter answers, fewer and smaller reads; save a session to `~/.claude/session-saves/` and resume from the last 10 by number |
| [`lean/statusline.sh`](lean/statusline.sh) | `~/.claude/statusline.sh` | Shows model, effort, context size and session cost; adds `new task? /clear` past 120k tokens (`CLEAR_HINT_TOKENS`). Costs no context tokens |
| [`lean/settings.lean.json`](lean/settings.lean.json) | merged into `~/.claude/settings.json` | Read-deny on lockfiles, build output, minified files, `.env`; sub-agents on Sonnet by default; auto-compact at 200k tokens |
| [`lean/CLAUDE.block.md`](lean/CLAUDE.block.md) + the default task rules from `BEST_PRACTICES.md` | marked block in `~/.claude/CLAUDE.md` | Starts caveman and token-lean every session, ultra-compact answers by default |

Safe to re-run: identical files are skipped, replaced files are backed up to `~/.claude/backups/ai-dev-playbook-<timestamp>/`, existing `env` keys and `statusLine` are kept, deny rules are merged, and the `CLAUDE.md` block is updated in place. If a previous `./install.sh global` put full rules under `~/.claude/rules/best-practices/{common,web}`, they are moved out so they are not loaded twice.

To revert: `./install.sh uninstall-lean` removes the CLAUDE.md block and every installed file you have not modified. `settings.json` is left alone. For `global` or `project` installs: `./install.sh uninstall global` or `./install.sh uninstall project [path]` (also removes the project `.gitignore` block).

Not installed (machine-specific, add by hand if wanted):
- API gateway settings (`ANTHROPIC_BASE_URL`, `ANTHROPIC_AUTH_TOKEN`): secrets stay out of this repo.
- Memory files (`~/.claude/projects/*/memory/`): they hold project and incident data.
- Hooks that need extra binaries: `rtk` (compresses command output), `graphify`, a push/merge guard.
- The ponytail plugin: `claude plugin marketplace add dietrichgebert/ponytail` then `claude plugin install ponytail@ponytail`. It injects about 880 words at every session start and about 800 into every sub-agent; to keep it on demand only (`/ponytail`), set `"PONYTAIL_DEFAULT_MODE": "off"` in `env` and put a few-line summary of its rules in `~/.claude/CLAUDE.md`.

Optional, global: [`lean/hooks/effort-reminder.sh`](lean/hooks/effort-reminder.sh), a `UserPromptSubmit` hook that shows you (not Claude) `Hard task? /effort high` when a prompt mentions a bug, debug, crash, race, fraud, incident, investigation, security, migration, regression or perf. It answers with a JSON `systemMessage` only, so it adds no context tokens. Needs `jq`. Copy it to `~/.claude/hooks/` and add to `~/.claude/settings.json`:

```json
"UserPromptSubmit": [
  { "hooks": [ { "type": "command", "command": "~/.claude/hooks/effort-reminder.sh", "timeout": 5 } ] }
]
```

Optional, per project: [`lean/hooks/stop-tsc-diff.py`](lean/hooks/stop-tsc-diff.py), a `Stop` hook that turns "claim done only after a check" into a harness rule for TypeScript/Vue repos. It runs the type check only when `.ts`/`.vue` files changed, and blocks the end of a turn only for errors on lines changed vs `HEAD` (or in untracked files), so a repo with old errors does not block every turn. Copy it to `~/.claude/hooks/`, then add to the project's `.claude/settings.local.json` (and to `.git/info/exclude` to keep it uncommitted):

```json
{
  "hooks": {
    "Stop": [
      {
        "hooks": [
          {
            "type": "command",
            "command": "python3 ~/.claude/hooks/stop-tsc-diff.py npx vue-tsc --noEmit -p tsconfig.app.json",
            "timeout": 120
          }
        ]
      }
    ]
  }
}
```

Use the command that really checks your sources: a root `type-check` script can point at a `tsconfig.json` that includes no source files. Limit: an error your change causes in an untouched file is not caught.

Optional, desktop app: the `statusLine` setting draws only in the terminal. [`plugins/lean-status`](plugins/lean-status) is a Claude Code mod (function hooks, early-access API) that pins the same line in the app's Code tab: model, effort, context used, session cost, and `new task? /clear` past 120k tokens. Install it once, at the prompt of a session:

```
/plugin install lean-status --marketplace abdelaziz-tleti/ai-dev-playbook
```

Answer `y` to add the marketplace, then pick a scope. The effort appears from the first model request after the mod loads.

Optional, desktop app: [`lean/scheduled-tasks/archive-idle-sessions-3h`](lean/scheduled-tasks/archive-idle-sessions-3h/SKILL.md) is a scheduled task that archives local sessions idle for more than 3 hours (states `idle` and `needs_input`, never `working` or pinned), so idle processes stop using RAM. An archived session stays in the Archived list and can be resumed. Copy the folder to `~/.claude/scheduled-tasks/` and create the task with schedule `0 * * * *`, or ask Claude to create it from this prompt. It runs only while the app is open and the Mac is awake, and each run costs one model call. The native `auto_archive_inactive_days` setting (whole days, minimum 1) costs nothing if a day is enough.

Tune after install: `CLAUDE_CODE_AUTO_COMPACT_WINDOW` (default `200000`; `300000` if compaction loses useful context, remove it for the 1M default), `CLAUDE_CODE_SUBAGENT_MODEL` (remove it to let sub-agents inherit the main model).

## What's here

| Path | What it is |
|---|---|
| [`BEST_PRACTICES.md`](BEST_PRACTICES.md) | Single consolidated reference — a "Guiding Philosophy" preamble plus all 14 sections in one file. Read this first, or paste it into a system prompt / project doc in one shot. |
| [`rules/common/philosophy.md`](rules/common/philosophy.md) | The "why" behind everything else: Vigilance, Zero Risk, Provable — and the Verify-vs-Handoff split for status claims vs. destructive/production actions. |
| [`rules/common/`](rules/common) | Language-agnostic rules: philosophy, coding style, git workflow, testing, performance, patterns, hooks, agent orchestration, security, code review, development workflow, debugging & investigation. |
| [`rules/web/`](rules/web) | Web/frontend-specific rules that extend `common/`: coding style, testing, performance, patterns, hooks, design quality, security. |
| [`agents/best-practices-guardian.md`](agents/best-practices-guardian.md) | A Claude Code subagent definition that reads `BEST_PRACTICES.md` as its source of truth and audits/fixes code against it — security first, zero-regression second, SOLID third — or runs a debugging/investigation with proof-and-traceability discipline. |
| [`install.sh`](install.sh), [`uninstall.sh`](uninstall.sh) | Copies the rules (and the agent, for Claude Code) into a project or into your global config, and reverts it. |
| [`plugins/lean-status/`](plugins/lean-status) + [`.claude-plugin/marketplace.json`](.claude-plugin/marketplace.json) | Status-line mod for the desktop app, installed with `/plugin install` (see Lean install). |

## Why it's structured this way

- **`common/` vs `web/`**: language-agnostic principles first, framework/stack-specific rules layered on top and explicitly referencing what they extend. Add a new stack (`python/`, `golang/`, `swift/`...) the same way without touching `common/`.
- **One file per topic**: an agent or a human can load just what's relevant (e.g. only `security.md` for a security-focused task) instead of parsing one giant document.
- **One consolidated file too**: `BEST_PRACTICES.md` exists because some workflows (a system prompt, a quick paste into another tool, a human skim) want everything in one place. Both forms are generated from the same rules — treat `rules/**` as the source of truth when the two ever disagree.

## Installation

Requires `bash` and `cp` (already on macOS/Linux). Clone this repo once, then run `install.sh` from inside it as many times as needed, targeting whatever machine/project you're on.

```bash
git clone https://github.com/abdelaziz-tleti/ai-dev-playbook.git
cd ai-dev-playbook
```

### Global install (once per machine)

> After a `./install.sh lean`, `global` refuses to run: the full rules would load next to `core.md` and double the always-loaded context. Pass `--force` to override.

```bash
./install.sh global
```

Copies to three places, deliberately kept separate:

| Installed to | Auto-loaded by Claude Code? | What it is |
|---|---|---|
| `~/.claude/rules/best-practices/{common,web}/` | **Yes** — this is the actual enforcement | The individual rule files |
| `~/.claude/best-practices/BEST_PRACTICES.md` | **No** — deliberately kept out of `.claude/rules/` | Consolidated reference, for the agent/humans/other tools to read explicitly |
| `~/.claude/agents/best-practices-guardian.md` | N/A (invoked, not auto-loaded) | The enforcing subagent |

`BEST_PRACTICES.md` lives outside `.claude/rules/` on purpose: it's the same content as `rules/common` + `rules/web` in one file, and if it were also auto-loaded from under `.claude/rules/`, every session would load that content **twice**. This applies to **every** project you open with Claude Code on that machine — nothing to repeat per-project, and nothing here lives inside any project's own repo.

**Already have another ruleset installed under `~/.claude/rules/`?** `install.sh` checks for this automatically: before copying `rules/common` + `rules/web`, it scans sibling folders under `~/.claude/rules/` for a byte-for-byte identical `common/` and `web/`. If it finds one, it skips the rules copy entirely (only `BEST_PRACTICES.md` and the agent get installed) rather than loading the same instructions into every session twice. The match has to be exact — if your other folder has since diverged even slightly, both get installed, since that's no longer a true duplicate.

To check this yourself, or to understand why a run said "Skipped rules copy":

```bash
diff -rq ~/.claude/rules/best-practices/common ~/.claude/rules/<your-other-folder>/common
```

See [Maintaining this repo](#maintaining-this-repo-editing-the-rules-themselves) for which folder should be the source of truth if you do have two similar-but-diverged rulesets.

### Project install (one specific repo)

```bash
./install.sh project /path/to/some/repo   # or just `./install.sh project` from inside it
```

Copies the same three things into `<repo>/.claude/rules/best-practices/`, `<repo>/.claude/best-practices/BEST_PRACTICES.md`, and `<repo>/.claude/agents/best-practices-guardian.md` — useful when a project needs this standard even without the global install (e.g. a shared machine, a CI container, a repo you want self-contained).

**This is developer tooling, not project code — it must never get committed into someone else's repo.** These files are an opinionated standard and an agent that *helps write* code; they are not part of what the project ships. So `install.sh project` automatically appends a clearly marked block to that repo's `.gitignore`:

```gitignore
# --- ai-dev-playbook: developer tooling, never commit (installed by install.sh) ---
.claude/rules/best-practices/
.claude/best-practices/
.claude/agents/best-practices-guardian.md
# --- end ai-dev-playbook ---
```

Safe to run more than once (it won't duplicate the block). If you ever *do* want to share this standard with a specific team on purpose, remove that block by hand and commit the files deliberately — that should be an explicit choice, never a default.

### Verifying an install

```bash
ls .claude/best-practices/BEST_PRACTICES.md .claude/agents/best-practices-guardian.md .claude/rules/best-practices/common/coding-style.md
git check-ignore -v .claude/rules/best-practices    # (project mode only) confirms it's ignored
```

### Updating an existing install

> **`git pull` alone does NOT update what's installed.** `install.sh` **copies** files — it does not symlink them. Once installed, the copies under `.claude/` (global or per-project) are a frozen snapshot, disconnected from the repo. Pulling new commits only updates your local clone of this repo; the installed copy stays exactly as it was until you reinstall.

So, to actually pick up an update:

```bash
cd ai-dev-playbook        # wherever you cloned this repo
git pull origin main      # updates the CLONE only
./install.sh global       # re-run whichever mode/target you originally used —
                           # this is what actually updates the installed copy
# or: ./install.sh project /path/to/repo
```

Safe to re-run any time: it overwrites the previous installed copies with the current repo content, and in `project` mode it won't duplicate the `.gitignore` block it already added.

## How to use it

Once installed, Claude Code auto-loads `*.md` files under `.claude/rules/` as standing instructions, and the copied agent becomes callable as `best-practices-guardian` via the Agent/Task tool.

### With any other AI coding agent (Cursor, Windsurf, Copilot Chat, a custom agent, ...)

Point the tool's "rules"/"custom instructions" mechanism at `BEST_PRACTICES.md` (or the relevant files under `rules/`), for example:

- Cursor: copy into `.cursor/rules/` (split by topic) or reference `BEST_PRACTICES.md` from `.cursorrules`.
- A custom agent/script: read `BEST_PRACTICES.md` and inject it into the system prompt, or grep the specific `rules/**/*.md` file relevant to the current task.

### As a human

Just read [`BEST_PRACTICES.md`](BEST_PRACTICES.md) top to bottom, or jump to a section from its table of contents.

## Maintaining this repo (editing the rules themselves)

Not to be confused with ["Updating an existing install"](#updating-an-existing-install) above — this is about changing the *content* of the rules, not pulling someone else's changes.

When a rule changes, update the relevant file(s) under `rules/common/` or `rules/web/` first — that's the source of truth — then regenerate or manually mirror the change into `BEST_PRACTICES.md` so the two stay in sync. After inserting or removing a section, re-check heading numbers and anchor links (`grep -n "^## [0-9]"` on the changed files) — numbering drift after an edit is an easy, easy-to-miss regression.

## Non-negotiables (the short version)

1. **Security first** — OWASP Top 10:2025 as the default lens, OWASP API Security Top 10 (2023) for APIs. Any CRITICAL finding blocks.
2. **Zero regression second** — identify blast radius, run the *existing* test suite before and after, never ship a known risk silently.
3. **SOLID / intelligent design third** — proportional to actual complexity, not a default shape for a 20-line script.
4. **Prove, trace, report clearly** for any debugging or investigation — PROVEN / HYPOTHESIS / RULED OUT, concrete evidence, no inflated numbers, structured report. Never run destructive actions against production to gather evidence.

See `BEST_PRACTICES.md` for the full detail behind each of these.

---

*Not affiliated with any employer or codebase. Structured to be dropped into any project or fed to any AI coding agent.*
