---
name: save-session
description: Save the current session state (goal, done, pending, next step, key files and commands) to a file so it can be resumed after /clear or in a new session. Use for /save, /save-session, "sauvegarde la session", "save session". Resume with "reprend" or /resume-session.
---

# Save session

Write a handoff note so a fresh session can resume without the lost context.

## Save (user says /save-session, "save", "sauvegarde")

1. Target file: `~/.claude/session-saves/<YYYY-MM-DD-HHMM>-<short-slug>.md`. Create the folder if missing. Also copy to `~/.claude/session-saves/LATEST.md` (overwrite).
2. Content, normal prose, short, no secrets, no tokens, no passwords. First line: `# <short title, max 60 chars>` (the resume list shows it). Then:
   - **Goal**: what the user asked, one or two lines.
   - **Folder**: absolute path on one line starting with `**Folder**:`, then repo and branch on the next lines. Path, current branch, last commit hash.
   - **Done**: one line per item, with the proof (command + result) when available.
   - **Pending**: what is not finished, in order.
   - **Next step**: the single first action to take on resume.
   - **Key files**: paths, with line numbers when useful.
   - **Decisions and assumptions**: choices made and why.
   - **Open questions / risks**: only what the user must decide.
3. Grab facts with commands, not memory: `git rev-parse --short HEAD`, `git branch --show-current`, `git status --short | head -20`.
4. Reply with one line: the saved path.

## Resume (user says "reprend", "resume", /resume-session)

Use the `resume-session` skill: it lists the 10 latest saves, the user picks a number, then the work resumes. If the user names a file or says "la dernière", read that file (or `LATEST.md`) directly.

## Boundaries

- Never save secrets, `.env` content, or API keys.
- Never overwrite a dated save: only `LATEST.md` is overwritten.
- Keep each save under about 60 lines.
