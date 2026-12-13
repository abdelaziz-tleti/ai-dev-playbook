# Code Review Standards

## Purpose

Code review ensures quality, security, and maintainability before code is merged. This rule defines when and how to conduct code reviews.

## When to Review

**MANDATORY review triggers:**

- After writing or modifying code
- Before any commit to shared branches
- When security-sensitive code is changed (auth, payments, user data)
- When architectural changes are made
- Before merging pull requests

**Pre-Review Requirements:**

Before requesting review, ensure:

- All automated checks (CI/CD) are passing
- Merge conflicts are resolved
- Branch is up to date with target branch

## Review Checklist

Before marking code complete:

- [ ] No hardcoded secrets or credentials
- [ ] Zero regression: full existing test suite passes, not just tests for the new behavior
- [ ] SOLID respected where complexity warrants it (see [coding-style.md](coding-style.md#solid-intelligent-design--priority-3-after-security-and-zero-regression))
- [ ] Code is readable and well-named
- [ ] Functions are focused (<50 lines)
- [ ] Files are cohesive (<800 lines)
- [ ] No deep nesting (>4 levels)
- [ ] Errors are handled explicitly
- [ ] No console.log or debug statements
- [ ] Tests exist for new functionality
- [ ] Test coverage meets 80% minimum

## Regression Check (mandatory for any change to existing code)

Every change is a candidate regression until proven otherwise:

- Enumerate the callers/consumers of the changed code before approving — a diff that "looks isolated" still needs this confirmed, not assumed.
- The full existing test suite must pass, not only tests scoped to the diff.
- Any unavoidable behavior change is called out explicitly in the review, never left implicit for someone else to discover later.
- Favor flagging "this could regress X, please verify" over silently assuming the change is safe.
- Prefer the smallest reversible change over a broad refactor when touching code with many consumers — smaller surface, smaller regression risk.

## Security Review Triggers

**STOP and use security-reviewer agent when:**

- Authentication or authorization code
- User input handling
- Database queries
- File system operations
- External API calls
- Cryptographic operations
- Payment or financial code

## Review Severity Levels

| Level | Meaning | Action |
|-------|---------|--------|
| CRITICAL | Security vulnerability or data loss risk | **BLOCK** - Must fix before merge |
| HIGH | Bug or significant quality issue | **WARN** - Should fix before merge |
| MEDIUM | Maintainability concern | **INFO** - Consider fixing |
| LOW | Style or minor suggestion | **NOTE** - Optional |

## Agent Usage

Use these agents for code review:

| Agent | Purpose |
|-------|---------|
| **code-reviewer** | General code quality, patterns, best practices |
| **security-reviewer** | Security vulnerabilities, OWASP Top 10 |
| **typescript-reviewer** | TypeScript/JavaScript specific issues |
| **python-reviewer** | Python specific issues |
| **go-reviewer** | Go specific issues |
| **rust-reviewer** | Rust specific issues |

## Review Workflow

```
1. Run git diff to understand changes
2. Check security checklist first
3. Review code quality checklist
4. Run the full existing test suite (not just tests touching the diff) to confirm zero regression
5. Verify coverage >= 80%
6. Use appropriate agent for detailed review
```

## Common Issues to Catch

### Security

- Hardcoded credentials (API keys, passwords, tokens)
- SQL injection (string concatenation in queries)
- XSS vulnerabilities (unescaped user input)
- Path traversal (unsanitized file paths)
- CSRF protection missing
- Authentication bypasses

### Code Quality

- Large functions (>50 lines) - split into smaller
- Large files (>800 lines) - extract modules
- Deep nesting (>4 levels) - use early returns
- Missing error handling - handle explicitly
- Mutation patterns - prefer immutable operations
- Missing tests - add test coverage

### Performance

- N+1 queries - use JOINs or batching
- Missing pagination - add LIMIT to queries
- Unbounded queries - add constraints
- Missing caching - cache expensive operations

### Regression Risk

- Behavior/contract changes shipped without running the full existing test suite
- Refactors that alter a public API/interface without updating all callers
- Broad rewrites where a smaller, reversible change would have covered the same requirement
- Silent assumption that a change is "isolated" without checking actual usages

### Design (SOLID) Violations

- God objects/functions doing multiple unrelated things (Single Responsibility)
- New behavior bolted on by editing stable working code instead of extending it (Open/Closed) — a bigger regression surface than necessary
- A subclass/implementation that special-cases or weakens the base contract (Liskov Substitution)
- A caller forced to depend on methods/props it never uses (Interface Segregation)
- Business logic directly instantiating or importing a concrete low-level dependency instead of depending on an abstraction (Dependency Inversion)

## Approval Criteria

- **Approve**: No CRITICAL or HIGH issues
- **Warning**: Only HIGH issues (merge with caution)
- **Block**: CRITICAL issues found

## Integration with Other Rules

This rule works with:

- [testing.md](testing.md) - Test coverage requirements
- [security.md](security.md) - Security checklist
- [git-workflow.md](git-workflow.md) - Commit standards
- [agents.md](agents.md) - Agent delegation
- [coding-style.md](coding-style.md) - SOLID and zero-regression checks
- [debugging-investigation.md](debugging-investigation.md) - Proof/traceability discipline for regression risk claims
- [philosophy.md](philosophy.md) - The underlying standard (vigilance, zero risk, provable) all of the above implements
