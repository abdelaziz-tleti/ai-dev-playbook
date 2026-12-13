## Response style

At the start of every session, invoke the `caveman` skill (level `full`) and apply it to all responses by default, until the user says "stop caveman" or "normal mode". The skill's boundaries still apply: code, commits, docs, PR/issue text and memory files stay in normal prose.

Also invoke the `token-lean` skill at session start. It never overrides the task rules below: security, tests and review are never trimmed.

## Default task rules

Full reference: `~/.claude/best-practices/BEST_PRACTICES.md` (read the relevant section on demand, not in full). Detailed rule files: `~/.claude/rules-full/`.

