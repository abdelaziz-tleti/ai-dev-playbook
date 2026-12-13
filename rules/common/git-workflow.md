# Git Workflow

## Commit Message Format
```
<type>: <description>

<optional body>
```

Types: feat, fix, refactor, docs, test, chore, perf, ci

Note: Whether commits/PRs need Co-Authored-By or "Generated with" attribution depends on the current session's/environment's configuration — this changes over time and per deployment, so follow whatever is actively instructed rather than assuming a fixed on/off state.

## Pull Request Workflow

When creating PRs:
1. Analyze full commit history (not just latest commit)
2. Use `git diff [base-branch]...HEAD` to see all changes
3. Draft comprehensive PR summary
4. Include test plan with TODOs
5. Never push yourself unless the user's own rules allow it. Give the user the command `git push -u origin <branch>` to run

> For the full development process (planning, TDD, code review) before git operations,
> see [development-workflow.md](./development-workflow.md).
