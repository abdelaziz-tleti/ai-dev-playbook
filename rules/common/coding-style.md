# Coding Style

## Immutability (CRITICAL)

ALWAYS create new objects, NEVER mutate existing ones:

```
// Pseudocode
WRONG:  modify(original, field, value) → changes original in-place
CORRECT: update(original, field, value) → returns new copy with change
```

Rationale: Immutable data prevents hidden side effects, makes debugging easier, and enables safe concurrency.

## Core Principles

### KISS (Keep It Simple)

- Prefer the simplest solution that actually works
- Avoid premature optimization
- Optimize for clarity over cleverness

### DRY (Don't Repeat Yourself)

- Extract repeated logic into shared functions or utilities
- Avoid copy-paste implementation drift
- Introduce abstractions when repetition is real, not speculative

### YAGNI (You Aren't Gonna Need It)

- Do not build features or abstractions before they are needed
- Avoid speculative generality
- Start simple, then refactor when the pressure is real

### Zero-Regression Mindset (CRITICAL)

Every change must be deliberate, not just "working" — think through the blast radius before touching existing code. Correctness of the new code is not the goal; **zero regression on everything that already worked** is.

- Before modifying existing behavior, identify every caller/consumer by grepping actual usages — never assume nothing depends on it.
- Prefer the smallest, most reversible change that solves the problem over a broad rewrite; smaller diffs are easier to verify for regressions.
- Run the **existing** test suite before AND after the change, not just new tests written for the new behavior — new tests passing does not prove old behavior still works.
- If a change could plausibly affect an unrelated feature, say so explicitly and verify that feature (test or manual check) before calling the work done.
- When a regression risk is unavoidable, flag it and propose a mitigation (feature flag, staged rollout, easy revert) — never ship a known risk silently.

### SOLID (intelligent design — priority #3, after security and zero-regression)

Design intelligently before writing the implementation, especially for anything beyond a trivial script:

- **S — Single Responsibility**: a module/class/function has one reason to change. If describing what it does needs "and", split it.
- **O — Open/Closed**: open for extension, closed for modification. Prefer adding new code paths (new function, new implementation of an interface) over editing stable, working code — this directly reduces regression risk, it isn't just style.
- **L — Liskov Substitution**: a subtype must be usable anywhere its base type is expected without breaking the caller's assumptions. If a subclass/implementation has to special-case or weaken a contract, the hierarchy is wrong.
- **I — Interface Segregation**: prefer several small, specific interfaces over one large general-purpose one. Callers should not depend on methods they don't use.
- **D — Dependency Inversion**: high-level modules depend on abstractions, not concrete low-level details. Inject dependencies (or use the Repository pattern, see [patterns.md](patterns.md)) instead of reaching into a concrete implementation directly.

Apply proportionally: a 20-line script doesn't need five interfaces. Reach for SOLID when a module has real complexity, multiple consumers, or is likely to grow — not as a default shape for everything.

## File Organization

MANY SMALL FILES > FEW LARGE FILES:
- High cohesion, low coupling
- 200-400 lines typical, 800 max
- Extract utilities from large modules
- Organize by feature/domain, not by type

## Error Handling

ALWAYS handle errors comprehensively:
- Handle errors explicitly at every level
- Provide user-friendly error messages in UI-facing code
- Log detailed error context on the server side
- Never silently swallow errors

## Input Validation

ALWAYS validate at system boundaries:
- Validate all user input before processing
- Use schema-based validation where available
- Fail fast with clear error messages
- Never trust external data (API responses, user input, file content)

## Naming Conventions

- Variables and functions: `camelCase` with descriptive names
- Booleans: prefer `is`, `has`, `should`, or `can` prefixes
- Interfaces, types, and components: `PascalCase`
- Constants: `UPPER_SNAKE_CASE`
- Custom hooks: `camelCase` with a `use` prefix

## Code Smells to Avoid

### Deep Nesting

Prefer early returns over nested conditionals once the logic starts stacking.

### Magic Numbers

Use named constants for meaningful thresholds, delays, and limits.

### Long Functions

Split large functions into focused pieces with clear responsibilities.

## Code Quality Checklist

Before marking work complete:
- [ ] Code is readable and well-named
- [ ] Functions are small (<50 lines)
- [ ] Files are focused (<800 lines)
- [ ] No deep nesting (>4 levels)
- [ ] Proper error handling
- [ ] No hardcoded values (use constants or config)
- [ ] No mutation (immutable patterns used)
- [ ] Blast radius identified; existing test suite still passes (zero regression)
- [ ] SOLID respected where the module's complexity warrants it (single responsibility, extend don't modify, no leaky interfaces)
