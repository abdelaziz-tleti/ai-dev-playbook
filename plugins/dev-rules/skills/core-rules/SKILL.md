---
name: core-rules
description: Condensed engineering rules (security, zero regression, testing, review, investigation rigor). Use when writing, reviewing or debugging code, or when asked to follow the best practices.
---

# Core rules (condensed)

Condensed from the full rule files (coding-style, testing, git-workflow, development-workflow, code-review, security, debugging-investigation, philosophy). Read the full file on demand when a task needs its detail. The default task rules in project rules file  win over this file.

## Priorities
- Order: security, then zero regression, then SOLID design, then style and performance.
- Never assume it is fine: prove it in this session. Irreversible, destructive or production actions are a handoff: give the user the command.
- After an edit touching numbering, links or cross-references, re-check them.
- Rule gap: take the lower-risk path; verify if cheap, else say "unverified"; irreversible means handoff.

## Code
- Immutability: return a new object, never mutate the input.
- KISS, YAGNI, DRY only for real repetition.
- Zero regression: grep every caller before changing behavior; smallest reversible change; run the existing suite before and after. Name any unavoidable behavior change and its mitigation (flag, staged rollout, revert). If a change could affect an unrelated feature, say so and verify that feature (test or manual check) before calling it done.
- SOLID in proportion to real complexity: one reason to change; extend rather than edit stable code; subtypes keep the base contract; small interfaces; depend on abstractions (inject, repository pattern).
- Files 200-400 lines, 800 max, organized by feature. Functions under 50 lines. Nesting 4 levels max (early returns). No magic numbers or hardcoded values (constants or config). Clarity over cleverness; no premature optimization.
- Errors: handle explicitly at every level, user-friendly UI message, detailed server log, never swallow.
- Validate input at boundaries (schema), fail fast. Never trust external data (API responses, user input, files).
- Naming: camelCase variables and functions; is/has/should/can booleans; PascalCase types and components; UPPER_SNAKE_CASE constants; `use` prefix for automation steps.
- No console.log or debug statements left.

## Testing
- 80% coverage with meaningful tests only. All required: unit, integration (API, DB) and E2E for critical flows.
- TDD is mandatory: write the test, run it (must FAIL), minimal code, run it (must PASS), refactor.
- Use the project's documented test command and honor local "ask before running" rules.
- Uncovered code: add a characterization test before refactoring.
- Changing an existing test's expectation: confirm it is an intended contract change, not a hidden regression.
- AAA structure. Names describe behavior ("returns empty array when no markets match query").
- Failing test: check isolation and mocks; fix the code, not the test, unless the test is wrong. Agent: tdd-guide.

## Workflow and git
- Before new code: search existing implementations on the code host, then official docs (Context7), then package registries, then the web (Exa). Prefer proven libraries over hand-rolled code.
- Plan with the blast radius (planner agent), TDD, then code-reviewer right after writing. Fix CRITICAL and HIGH, MEDIUM when possible.
- Commit: `<type>: <description>`, types feat, fix, refactor, docs, test, chore, perf, ci. Attribution follows the active session config.
- PR: read the full history and the diff against the base branch, write summary and test plan with TODOs. Never publish the branch yourself unless the user's own rules allow it: hand the publish step to the user.
- Before requesting review: CI green, no conflicts, branch up to date.

## Review
- Triggers: any code change, before commit or merge, auth, payments, user data, architecture changes.
- security-reviewer for auth, user input, DB queries, file system, external APIs, crypto, payments. Language reviewers: typescript-, python-, go-, rust-, symfony-reviewer. Check the security checklist first.
- Checklist: the Security list below, full suite green, coverage, readable names, size limits, explicit errors, no debug output, tests for new code.
- Severity: CRITICAL (security, data loss) blocks; HIGH (bug) fix before merge; MEDIUM consider; LOW optional. Approve only with no CRITICAL or HIGH.
- Enumerate consumers; never assume a diff is isolated. Write "could regress X, please verify". A public API change updates every caller.
- Also catch: SQL injection, XSS, path traversal, missing CSRF, auth bypass, N+1, missing pagination or limits, missing caching, SOLID violations (god objects, stable code edited instead of extended, weakened subtype contracts, fat interfaces, concrete dependencies in business logic).

## Security
- Before commit: no hardcoded secrets, inputs validated, parameterized queries, sanitized HTML, CSRF on, authn and authz verified, rate limiting on all endpoints, error messages leak nothing.
- Secrets: env vars or a secret manager, checked at startup; never in code, a committed .env or CI logs, even in private repos. A secret in git history is compromised: rotate it. a secret scanner before commit and a verified-secret scanner on a schedule.
- Issue found: stop, run security-reviewer, fix CRITICAL first, rotate exposed secrets, search the codebase for the same issue.
- OWASP Top 10 2025: A01 access control (IDOR, unvalidated redirects, SSRF), A02 misconfiguration, A03 supply chain, A04 crypto, A05 injection, A06 insecure design, A07 authentication, A08 integrity and deserialization, A09 logging and alerting, A10 error paths that fail open.
- APIs: object and function-level authz on every endpoint; pagination, payload and rate limits; inventory of versions, retire old ones; validate third-party responses like user input.
- Supply chain: lockfile with exact versions, dependency audit in CI. SBOM and maintainer/CVE checks only for code shipped externally or handling sensitive data.
- Least privilege: restrictive tool allowlists; review the diff before every commit.

## Auth, money and audit
Applies when code touches login, 2FA, password reset, e-mail change, sessions, tokens, roles, orders, payments, payouts or audit logs. Security review mandatory (security-reviewer, plus the language reviewer).
- Before coding: grep every path that opens a session or grants access (login forms, API tokens, SSO / identity provider, mobile login, password reset). State which paths change and which similar endpoints need the same control. State the proof test per path: "correct password, no 2FA, access refused".
- 2FA on every session path. Any bypass is explicit, on a named list, logged and expiring. Never trust a client flag to skip a check. Codes are single-use, short-lived, bound to one attempt, rate-limited. Keep history: never overwrite a code's creation timestamp. Never claim 2FA is active or fixed without reading that exact path (an identity provider may have its own OTP and bypass attributes). A code sent is not a code used.
- Reset link only to the account's verified address. A reset invalidates sessions and forces 2FA at next login; token single-use, short expiry. An e-mail, password or phone change alerts the old address; without a verified address, block sensitive operations for a cooling-off period. Reject disposable addresses for privileged accounts.
- Authz: the role says who, not on what. Check ownership server-side (an admin acts only on their own organization). Same control on all similar endpoints and variants (extra parameter, GET vs POST). Default deny on missing config. Revalidate client-sent id, tenant, file name, e-mail, IP.
- Money: survive double submit and replay (idempotency key or state check). Funds only to the authenticated owner's account, verified server-side. Amount and frequency limits per account and organization. Extra check or a flag right after a secret values change or from a new, hosting or VPN IP. Take states and enums from their source of truth in code, never memory.
- Audit: author user id, IP, user agent, auth path, timestamp on every sensitive action. No table may drop the author. Log login success and failure, 2FA sent and used, reset requested and consumed, e-mail or password change, bypass applied, financial operations. Never log secrets.
- Test the abuse case: replay with another account's or organization's id. Data returned instead of a refusal means not done.

## Investigation and status claims
Applies to bugs, incidents, fraud, data anomalies, performance, and any "done / working / fine" claim.
- Back every claim with an artifact (query result, log line, trace, repro). Label PROVEN, HYPOTHESIS or RULED OUT. Absence of evidence proves nothing; a theoretical weakness is not a proven exploit.
- "Done", "passing", "fixed", "no regression" only after a check in this session. "Is it really ok?" means re-verify, not repeat. If unverifiable, say so.
- Scope the check to the claim: repo consistency is not end-to-end. For anything deployed or run elsewhere, run it on a realistic target and inspect the result.
- Full depth on the first review: structure, runtime, factual accuracy, cross-file consistency. A repeat ask that finds new bugs means a missing check category: name it.
- Traceability: exact command or query, time, data source, literal result. Concrete IDs (transaction, user, request, SHA, timestamp), never "some users". Keep the query log.
- No inflation: deduplicate; say whether net or gross; give a range when unsure.
- Report: summary with confidence, evidence, methodology, confidence per claim, open questions, prioritized next steps. Never present a hypothesis as a conclusion.
- Findings must be reproducible by someone else. Never claim a mechanism (bypass, injection, race condition) without evidence it was exercised. Report net impact (after mitigation, reversal, refund) by default.
- Read-only while investigating: never run data-changing queries or open remote shells on production; hand mutating commands to the user. If a write seems needed to confirm a hypothesis, flag it and ask before proposing it.
