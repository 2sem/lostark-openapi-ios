# Issue 005: Armory model depth strategy (safe API evolution)

## Decision
Adopt a **staged richer-typing roadmap** while keeping the current armory response models as the stable baseline for now.

In practice: keep existing `tooltip: String?` fields unchanged in v1, and only add typed layers in additive, opt-in steps.

## Why this is the safest direction
- The current public API is already consistent and thin across armory models, with tooltip-heavy fields intentionally exposed as raw strings (for example: `ArmoryEquipment.tooltip`, `ArmoryCombatSkill.tooltip`, `ArmoryGem.Gem.tooltip`, `ArmoryCard.Card.tooltip`, `ArmoryEngraving.Slot.tooltip`).
  - References:
    - `Sources/LostArkAPI/Models/Armory/ArmoryEquipment.swift`
    - `Sources/LostArkAPI/Models/Armory/ArmoryCombatSkill.swift`
    - `Sources/LostArkAPI/Models/Armory/ArmoryGem.swift`
    - `Sources/LostArkAPI/Models/Armory/ArmoryCard.swift`
    - `Sources/LostArkAPI/Models/Armory/ArmoryEngraving.swift`
- Endpoint coverage/tests currently validate decode and transport shape, not deep tooltip semantics, so replacing existing string fields would create disproportionate compatibility risk.
  - Reference: `Tests/LostArkAPITests/ArmoryAPITests.swift`
- `ItemElement` (`type` + `value`) indicates parser intent but is too generic to guarantee stable domain meaning across all tooltip variants today.
  - Reference: `Sources/LostArkAPI/Models/Armory/ItemElement.swift`

## API strategy guardrails
1. **No breaking changes** to existing armory model properties.
2. Rich typing must be **additive** (new helper/model surface), never replacing `tooltip` in place.
3. Add typed slices only when backed by repeatable fixture coverage for that slice.
4. Avoid endpoint-by-endpoint ad hoc parsing; each new typed slice must define a reusable parsing contract.

## First small slice to type (next step)
Start with a **tooltip envelope parser for equipment only**:

- Scope target: `ArmoryEquipment.tooltip` from `Sources/LostArkAPI/Models/Armory/ArmoryEquipment.swift`
- Output target: a narrow typed helper focused on stable, cross-item metadata (e.g. item name/grade/tier-like summary fields) while preserving raw payload access.
- Why this slice first:
  - Equipment is one of the highest-usage armory surfaces.
  - It isolates complexity to one endpoint/model before touching skills/cards/gems.
  - It enables test fixture growth with minimal public API churn.

## Non-goals (for this issue)
- Do not fully type all tooltip trees across armory endpoints.
- Do not change current endpoint methods or response model signatures in `Sources/LostArkAPI/Endpoints/ArmoryAPI.swift`.
- Do not update README/API marketing language yet; finalize this after the first additive typed slice is implemented.

## Minimal-churn outcome for Issue 005
This issue is resolved by documenting the strategy decision only. No production model/API change is required in this step.

## Verification notes
- Decision is aligned with current codebase shape (thin transport-first armory models + raw tooltip strings).
- No code behavior changes introduced in this issue.

## Priority
P3
