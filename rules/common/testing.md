# Testing Requirements

## Minimum Test Coverage: 80% (reached with meaningful tests only, never hollow tests: global rule 6)

Test Types (ALL required):
1. **Unit Tests** - Individual functions, utilities, components
2. **Integration Tests** - API endpoints, database operations
3. **E2E Tests** - Critical user flows (framework chosen per language)

## Regression Testing (mandatory before marking any change complete)

New tests passing is not sufficient proof of correctness — the **existing** suite must still pass:

- Run the full existing test suite before starting (baseline) and after the change (verification), not just the tests scoped to the diff. Use the project's documented command and honor local "ask before running" rules (global rule 5).
- A change that requires updating an existing test's expected behavior is a signal to double-check: is this an intentional contract change, or a regression in disguise?
- For code with no existing test coverage, add a characterization test capturing current behavior before refactoring it — otherwise there is nothing to regress against.

## Test-Driven Development

MANDATORY workflow:
1. Write test first (RED)
2. Run test - it should FAIL
3. Write minimal implementation (GREEN)
4. Run test - it should PASS
5. Refactor (IMPROVE)
6. Verify coverage (80%+)

## Troubleshooting Test Failures

1. Use **tdd-guide** agent
2. Check test isolation
3. Verify mocks are correct
4. Fix implementation, not tests (unless tests are wrong)

## Agent Support

- **tdd-guide** - Use PROACTIVELY for new features, enforces write-tests-first

## Test Structure (AAA Pattern)

Prefer Arrange-Act-Assert structure for tests:

```typescript
test('calculates similarity correctly', () => {
  // Arrange
  const vector1 = [1, 0, 0]
  const vector2 = [0, 1, 0]

  // Act
  const similarity = calculateCosineSimilarity(vector1, vector2)

  // Assert
  expect(similarity).toBe(0)
})
```

### Test Naming

Use descriptive names that explain the behavior under test:

```typescript
test('returns empty array when no markets match query', () => {})
test('throws error when API key is missing', () => {})
test('falls back to substring search when Redis is unavailable', () => {})
```
