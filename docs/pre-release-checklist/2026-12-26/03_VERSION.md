# WhatGroup: version proposal, 2026-12-26 (releasing-§3)

- Base: 2.1.0 (TOC `## Version:` at 2.1.0-release)
- Proposed: **2.2.0**, by the owner's ruling (below); written by 961c18a "Release 2.2.0" (TOC `## Version: 2.2.0` at HEAD)
- releasing-§3's own proposal: **2.1.1 (patch)**, from the commits below

## The owner's ruling

- The owner ruled 2.2.0 for every addon (2026-12-26, after the 2.1.1 bump was pushed and synced): "for all of the addons, make them a minor version increase - so they should all be on 2.2.0 now" (Ka0sAddonsCommonTasks docs/2026-12-26-RELEASE/00_PLAN.md). WhatGroup was re-versioned from 2.1.1 to 2.2.0 by 961c18a (same Version History row, retitled; a fresh `--release 2.2.0` battery). The record names 2.2.0; the patch level releasing-§3 reads from the commits is set aside by that ruling, not because any commit adds a player surface.

## The commits, read against the diffs

- No commit adds a setting, a slash verb, a skin token or a feature. `settings/Slash.lua` and `defaults/` are unchanged since the tag.
- Fixes and polish (patch): 58cd0c8 the teleport icon art cropped 0.08; cf72e9f the debug console title reads "WhatGroup"; the LibKa0s re-vendors v1.137.0 to v1.142.0 (title band bounded, tab bodies kept across switches, settings panel `keep = true`).
- Debug and diagnostics (patch): 8a0c551 the popup's open prints [TIMING] lines; the diagnostics report's `timing` section; 3882216 the long-frame watch declined.
- Docs, README and tests (none or wording): SD-FIN-10, PRR, PL-R and IR-R docs, the README Usage restructure, the REL README fixes (3b11f9c), the quirks restamp (b19e873) and the TS3 test/sim bundle (e062198); 2458746 "Release 2.1.1" and 961c18a "Release 2.2.0" are the bumps themselves.

## Raised or lowered from the helper

- The helper proposes 2.2.0 (minor), from e1f7db1 "README: Usage in feature sub-sections". Lowered to patch: that commit restructures the README's wording and adds nothing a player can use. No other commit reaches minor.

## Flags

- None.
