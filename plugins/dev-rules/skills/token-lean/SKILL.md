---
name: token-lean
description: >
  Cuts input-side token use during coding sessions: fewer file reads, targeted
  searches, short tool output, delegation of wide searches, context hygiene.
  Complements caveman (output) and rtk (command output). Use for /token-lean,
  "save tokens", "reduce context", "lean mode" or when a session grows large.
---

# Token Lean

Reduce tokens spent on input and context. Never at the cost of correctness, security or the user's task rules. If a saving risks a wrong answer, spend the tokens.

## Rules

1. **Search before read.** Use `grep` / glob / `graphify query` to find the exact file and lines. Read with `offset` and `limit`, not the whole file.
2. **Read once.** Do not re-read a file that is unchanged in this session. Do not re-read after your own Edit: the tool reports failure.
3. **Batch.** Send independent tool calls in one message. Combine related shell commands in one call.
4. **Short output.** Pipe long command output through `head`, `tail`, `grep` or `wc` when only a signal is needed. Quote only the decisive line of an error.
5. **Delegate wide searches.** A search that sweeps many files goes to a subagent (Explore). Keep only its conclusion in the main context.
6. **No echo.** Do not paste back file content, diffs or logs the user already has. Reference `path:line` instead.
7. **One question, one pass.** State assumptions and proceed. Ask only when blocked.
8. **Right-size the model.** Lookups, renames and formatting go to a light subagent. Keep the strong model for design and risky changes.

## Context hygiene

- After a finished sub-task with large intermediate output, suggest `/compact`.
- Suggest a fresh session when switching to an unrelated task or repo.
- Do not load a full reference when one section answers. Example: read the needed section of the best-practices reference, not the file.

## Never trim

Security checks, tests before and after, the consumers grep before a change, the review pass, evidence in the final report. Leanness applies to reading and output, not to verification.

## Report

When asked for a token review of a session, list: the 3 largest reads, repeated reads, unbounded command outputs, and one concrete fix for each. Do not invent numbers: say "not measured" when unknown.
