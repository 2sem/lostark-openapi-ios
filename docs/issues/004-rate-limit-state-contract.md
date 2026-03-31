# Issue 004: Clarify or redesign shared rate-limit state

## Goal
Reduce ambiguity and misuse around `client.lastRateLimitInfo` in concurrent use.

## Success criteria
- Public contract clearly states what `lastRateLimitInfo` means.
- Implementation and docs match that contract.
- Add tests for the chosen behavior where practical.

## Scope
- `Sources/LostArkAPI/Networking/HTTPClient.swift`
- `Sources/LostArkAPI/LostArkClient.swift`
- `README.md`
- tests as needed

## Why
- Shared mutable state can become stale or misleading when multiple requests are in flight.

## Verification
- Run targeted tests.
- Run full `swift test`.

## Priority
P2
