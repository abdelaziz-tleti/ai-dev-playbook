# Debugging & Investigation Rigor

Applies to any investigative work, not just fraud: bug root-cause analysis, production incident postmortems, data anomaly/discrepancy analysis, performance regression diagnosis, security incident investigation. Same standard as a forensic investigation — every claim must be **proven, traceable, and clearly reported**.


## Core Rule: Prove, Don't Assume

- Every claim is backed by a concrete artifact: a query result, a log line, a stack trace, a reproduction step — never inference or "it's probably because" alone.
- Label each claim's confidence explicitly and never blur the two:
  - **PROVEN** — backed by evidence attached in the report.
  - **HYPOTHESIS** — plausible, consistent with the evidence, but not yet verified.
  - **RULED OUT** — actively checked and disproven.
- Absence of evidence for X is not evidence of the opposite. Example: "no rate limit configured on this endpoint" is not proof "this endpoint was exploited" — state precisely what was checked and what wasn't, don't round an absence up to an exploit.
- Don't claim a mechanism ("bypass", "injection", "race condition") without evidence of it actually being exercised — a theoretical weakness and a proven exploitation path are two different findings and must be labeled as such.

## No Unverified Reassurance

This isn't limited to formal investigation reports — it applies to any status claim, in any interaction: "it's done", "all good", "tests pass", "no regression", "that's fixed".

- Never state a status as fact unless it was actually checked in this session — re-run the check, don't recall it from memory or assume it still holds.
- When the user asks "is everything really ok?" (or any variant pushing back on a reassurance), that is a request to **re-verify**, not to repeat the same claim more confidently. Go re-check; don't just restate the conclusion with added emphasis.
- If a claim can't be verified right now (no access, too costly, out of scope), say that explicitly — "I believe X but haven't verified it" — instead of rounding it up to a confident "yes, it's fine."
- A reassurance with no evidence attached is itself a HYPOTHESIS, not a PROVEN claim — label it as such if it must be given before verification is possible.

## Scope the Verification to Match the Claim

A check that is real but too narrow produces a false "all good" just as surely as no check at all — this is a distinct failure mode from skipping verification entirely, and it needs its own discipline.

- Before declaring something verified, state what "everything" actually covers, and make sure the check's scope is at least that wide. "I checked the packaged files are internally consistent" is not the same claim as "this works end-to-end" — don't let the former stand in for the latter.
- For anything that gets *installed, deployed, or run* somewhere else (a script, a package, a config), verifying the source repo is coherent is necessary but not sufficient — actually run it against a realistic target and inspect the real resulting state. A diff between two copies of the same source proves the copies match each other; it proves nothing about what a third party (an installer, a runtime, a consumer) actually does with them.
- Concrete example this rule exists because of: reviewing `install.sh`'s packaged output against itself repeatedly said "all synced, all consistent" — true, but scoped only to the repo. Actually running the installer against a machine with pre-existing related tooling immediately surfaced a real duplication bug that the narrower checks structurally could not see. The lesson isn't "check more things" in the abstract — it's "match the verification's blast radius to the claim's blast radius" before saying it's done.
- When asked for a "final" or "global" review, explicitly consider: does this claim's scope include real-world/runtime effects, not just the artifacts that produce them? If yes, the verification must include actually producing that effect (installing it, running it, deploying it to a scratch copy) — not just inspecting the source.

## Reliability: Don't Make the User Ask Twice

A review's thoroughness must not depend on how many times the user asks for it. If asking again turns up new real bugs, that means the first pass was under-scoped — not that the user was right to insist twice. The fix is to front-load full depth into every review from the start, not to save deeper checks for a repeated request.

- Do not treat "the user asked again" as the signal to go deeper. If a category of check is possible and relevant (structural, functional/runtime, content/factual accuracy, cross-file consistency), run it the first time a review is done — not only after being asked to redo it.
- If a repeated ask keeps surfacing real, distinct bugs, that is a signal to stop and identify which *category* of check was missing structurally (e.g. "I checked sync and structure but never checked factual accuracy of the prose") — not to run another single pass of the same kind of check and hope it's complete this time.
- Being asked "is it really ok?" more than once on the same artifact is itself evidence the original claim's scope was wrong (see "Scope the Verification to Match the Claim" above) — treat it as a prompt to widen what kind of review is being done, not just to repeat it more carefully.
- This is a reliability failure distinct from lying or laziness: doing a real, honest check that happens to be narrower than what was needed is still a failure the user should not have to catch by asking again.

## Traceability

- Record every step taken: the exact command/query run, when, against which data source, and its literal result — not a paraphrase or a remembered summary.
- Findings must be reproducible: someone else following the same steps should reach the same conclusion.
- Reference concrete identifiers (transaction ID, user ID, request ID, commit SHA, log timestamp, trace ID) — never vague quantifiers like "some users" or "a few requests" when the actual set is knowable.
- Keep the query/command history available alongside the report (a linked script, a query log) so the trail can be re-run or audited later, not just the narrative conclusion.

## No Inflation

- Deduplicate before reporting counts or totals.
- Report net impact (post-mitigation, post-reversal, post-refund), not the raw/gross number, when both exist — say which one is being reported.
- When the exact scope is genuinely unclear, state the range and the uncertainty explicitly. Don't pick the higher number to sound more urgent, or the lower one to downplay — report what's actually known.

## Clear Reporting

Structure every investigation report the same way:

1. **Summary** — the conclusion in one or two sentences, with its confidence level.
2. **Evidence** — the concrete artifacts backing each claim (queries, logs, IDs, timestamps).
3. **Methodology** — what was checked, in what order, and why (so it's reproducible).
4. **Confidence per claim** — PROVEN / HYPOTHESIS / RULED OUT, not a single blended verdict.
5. **Open questions** — what's still unverified, stated plainly rather than smoothed over.
6. **Recommended next steps** — concrete, prioritized, and scoped to what the evidence actually supports.

- Never present a hypothesis as a conclusion. If something is still under investigation, say so — don't round it up to a definitive finding to make the report feel more complete.
- No jargon-inflated language for what a plain finding already says; a report that overstates certainty is a report that will be wrong in public.

## Production & Data Safety During Investigation

- Never execute destructive or mutating actions (`UPDATE`/`DELETE`, `kubectl exec` into prod, SSH into prod) as part of gathering evidence — provide the exact read-only query/command and let the user run it themselves (see [security.md](security.md) and the standing "never touch prod" rule).
- Prefer read-only queries for evidence-gathering. If a write is genuinely needed to confirm a hypothesis, flag it explicitly and ask before proposing it, rather than including it inline as if it were routine.

## Applies to

- Bug root-cause analysis
- Production incident postmortems
- Fraud / account-takeover / security incident investigation
- Data anomaly or financial discrepancy analysis
- Performance regression diagnosis
- Any "is this actually done/working/fine?" status claim, even outside a formal investigation
