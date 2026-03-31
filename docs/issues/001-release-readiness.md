# Issue 001: Release readiness cleanup

## Goal
Make the package publishable and less confusing for first-time adopters.

## Success criteria
- README uses the real repository URL instead of a placeholder.
- Repository includes a `LICENSE` file matching the README claim.
- Docs no longer promise behavior the SDK does not implement today.
- Release-readiness gaps are documented clearly.

## Scope
- `README.md`
- `LICENSE`
- `docs/plans/2026-03-31-lostark-ios-sdk.md`

## Why
- Current installation docs still point to `https://github.com/<org>/lostark-openapi-ios.git`.
- README claims MIT licensing, but no `LICENSE` file exists.
- The implementation plan says HTTP 429 auto-retries, but `HTTPClient` throws `rateLimitExceeded` instead.

## Verification
- Read updated docs for consistency.
- Run `swift test`.

## Priority
P0
