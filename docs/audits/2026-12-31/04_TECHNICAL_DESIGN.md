# 04 - Technical design (2026-12-31)

Nothing here changes code, saved data or anything a player sees.

## 1. WG-97: correct the two sentences

**File:** `docs/ARCHITECTURE.md`.

Line 359, before:
```
The kit's prose gate skips the last three by name from kit revision 73.
```
After:
```
The kit's prose gate skips `docs/seed-research/`, `docs/test-sim/` and `docs/settings-rework/` by name from kit revision 73.
```
Named, the sentence stays true when the next store joins the list.

Line 439: `core/WhatGroup.lua` at 1284 becomes 1280. Measure again in the commit that makes the change, because another ruled-in fix may
move it.

**Tests.** None needed. `tests/test_docmap.lua` and `tests/_kit/test_layout_cap.lua` stay green.

**Risk:** none.

## 2. WG-76: leave the hub as it is

439 against "roughly 400", with no section over its threshold. The owner left it on 2026-12-31. Look again when a section passes
60 lines or the file passes 500.
