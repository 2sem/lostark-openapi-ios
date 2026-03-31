# Issue 003: Expand public API test coverage

## Goal
Add direct test coverage for currently untested public endpoint methods.

## Success criteria
- Each public endpoint method has at least one focused decode/request test.
- Tests verify request path/method where helpful, not only payload decoding.

## Scope
- `Tests/LostArkAPITests/ArmoryAPITests.swift`
- `Tests/LostArkAPITests/MarketAPITests.swift`
- `Tests/LostArkAPITests/HTTPClientTests.swift`
- related mock helpers if needed

## Why
- Multiple armory methods and `recentTrades(_:)` are public but not directly tested.
- `MockURLSession.lastRequest` and `stubbedError` are underused.

## Verification
- Run targeted test files.
- Run full `swift test`.

## Priority
P1
