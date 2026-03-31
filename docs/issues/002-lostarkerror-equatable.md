# Issue 002: Fix `LostArkError` Equatable contract

## Goal
Make the public error contract internally consistent and testable.

## Success criteria
- Either all `LostArkError` cases participate in meaningful equality, or docs are narrowed to match actual behavior.
- Add tests that lock the intended behavior.

## Scope
- `Sources/LostArkAPI/Errors/LostArkError.swift`
- `Tests/LostArkAPITests/LostArkErrorTests.swift`
- `README.md`

## Why
- The enum conforms to `Equatable`, but equality currently ignores `.invalidConfiguration`, `.decodingError`, and `.networkError`.
- README implies `LostArkError` is broadly equatable for easy testing.

## Verification
- Run `swift test --filter LostArkErrorTests`.
- Run full `swift test`.

## Priority
P1
