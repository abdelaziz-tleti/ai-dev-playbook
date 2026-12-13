# Security Guidelines

## Least-Privilege Agent Access

Same principle Anthropic's own `claude-code-security-review` tooling recommends: default to a restrictive tool/command allowlist on any repository holding production credentials or infrastructure code — allowlist only commands actually reviewed and trusted, never grant broad shell/write access "just in case." Review the actual diff before every commit, not only when something feels risky. See [philosophy.md](philosophy.md) for the underlying standard this implements.

## Mandatory Security Checks

Before ANY commit:
- [ ] No hardcoded secrets (API keys, passwords, tokens)
- [ ] All user inputs validated
- [ ] SQL injection prevention (parameterized queries)
- [ ] XSS prevention (sanitized HTML)
- [ ] CSRF protection enabled
- [ ] Authentication/authorization verified
- [ ] Rate limiting on all endpoints
- [ ] Error messages don't leak sensitive data

## Secret Management

- NEVER hardcode secrets in source code
- ALWAYS use environment variables or a secret manager
- Validate that required secrets are present at startup
- Rotate any secrets that may have been exposed

## Security Response Protocol

If security issue found:
1. STOP immediately
2. Use **security-reviewer** agent
3. Fix CRITICAL issues before continuing
4. Rotate any exposed secrets
5. Review entire codebase for similar issues

## OWASP Top 10 (2025) — Reference Checklist

Use as the default lens for any security review, regardless of language:

| # | Category | Watch for |
|---|---|---|
| A01 | Broken Access Control | missing ownership checks, IDOR, unvalidated redirects/server-side fetches (SSRF folded in here as of 2025) |
| A02 | Security Misconfiguration | default credentials, verbose error pages, open admin panels, permissive CORS |
| A03 | Software Supply Chain Failures | unpinned dependencies, unverified build provenance, malicious/typosquatted packages |
| A04 | Cryptographic Failures | weak/legacy algorithms, hardcoded keys, missing encryption in transit/at rest |
| A05 | Injection | SQL/NoSQL/OS/LDAP injection, unsanitized template rendering |
| A06 | Insecure Design | no threat model, missing rate limiting by design, unclear trust boundaries |
| A07 | Authentication Failures | weak session handling, no brute-force protection, missing MFA on sensitive actions |
| A08 | Software or Data Integrity Failures | unsigned updates, insecure deserialization, unverified CI/CD artifacts |
| A09 | Security Logging & Alerting Failures | no audit trail, no alerting on auth failures or privilege changes |
| A10 | Mishandling of Exceptional Conditions | error paths that fail open, unhandled exceptions leaking internals |

Source: [OWASP Top 10:2025](https://owasp.org/Top10/2025/0x00_2025-Introduction/).

## API Security (when building or consuming APIs)

Reference: [OWASP API Security Top 10 (2023)](https://owasp.org/www-project-api-security/). Apply proportionally — full checklist for public/third-party-facing APIs, the high-value subset (object/function-level authorization, rate limiting, inventory) for internal ones:

- Broken Object/Function Level Authorization — verify ownership on every object and endpoint, not just that the caller is authenticated.
- Unrestricted Resource Consumption — enforce pagination, payload size limits, and rate limiting per client.
- Improper Inventory Management — track every exposed version/environment; retire deprecated endpoints instead of leaving them reachable.
- Unsafe Consumption of APIs — validate and sanitize responses from third-party APIs the same way you would user input.

## Secrets Management (extended)

- Store secrets in a dedicated secret manager (Vault, cloud secrets manager, 1Password/Bitwarden) — never in code, a committed `.env`, or CI logs.
- Run secret scanning as a pre-commit hook for fast pattern-based blocking (e.g. gitleaks), and on a schedule for verified, live-credential detection (e.g. trufflehog). Don't rely on pattern matching alone — verification cuts false positives.
- Any secret that touched git history counts as compromised: rotate it, don't just delete/rewrite the commit.

## Supply Chain Security (proportional, not excessive)

- Pin dependencies via lockfile (`package-lock.json`, `poetry.lock`, `go.sum`, ...) to exact versions; avoid floating ranges in anything deployed.
- Run an automated dependency audit in CI (`npm audit`, `pip-audit`, `govulncheck`, etc.) — this alone covers most of the risk for internal tools.
- For anything shipped externally, handling sensitive data, or with real attacker exposure: generate an SBOM at build time (Syft/CycloneDX) and check new dependencies for maintainer activity and recent CVEs before adding them.
- Don't reach for full SLSA-level build provenance on small internal projects — match the rigor to the actual blast radius.
