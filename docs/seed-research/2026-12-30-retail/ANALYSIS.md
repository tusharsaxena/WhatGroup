# Analysis — TeleportSpells re-validation, 2026-12-30 (Retail build 12.1.7.71586)

The second run of `tools/seeds/teleports.py`, under the contract `docs/validate-seeds.md`. It
re-checks `defaults/TeleportSpells.lua` against the live Retail build on wago.tools (product `wow`),
which has moved from 12.1.5.70783 (`docs/seed-research/2026-11-15-retail/`) to 12.1.7.71586. No row
changed, and no new ruling was needed. `RULINGS.md` beside this file lists every flag and candidate.

## What was checked

82 rows, 85 spell ids, under the same checks as the first run. The build raises 3 flags and 2
candidates, and all five keys already carry a ruling from 2026-11-15. The seven flags that run ruled
`rekey` are gone, because the rows were moved then.

## What moved between the two builds

- **GroupFinderActivity:** 1350 rows in both, and no value differs. The export's columns come in
  another order, which the tool does not mind: it reads them by name.
- **Map:** 14 rows added, none removed or changed, and one new column (`OceanLiquidTypeID`). None of
  the new maps carries a Group Finder activity, so none can reach the addon as a key.
- **Path-of spells:** no spell name containing "Path of" was added or removed. No spell gained or
  changed a "Teleport to the entrance ..." description.

## Flags: three, all kept

The text of both kept pairings was read again, as the first analysis asked, and is unchanged:
`131228` still says "Siege of Niuzao" (row 1011) and `373262` still says "Karazhan" (row 1651). Map
2441 is still "Tazavesh, the Veiled Market". The rulings of 2026-11-15 stand for the same reasons.

## Candidates: two, both already rejected

| Spell | Ruling | This build |
| --- | --- | --- |
| `412555` Path of the Naaru | reject | unchanged: a hearthstone, not a dungeon entrance |
| `467546` Path of the Waterworks | reject: **needs owner review** | unchanged: the description says Cinderbrew Meadery (2661), the subtext says Waterworks. Still no spellbook confirmation, so it is asked again as `SEED:retail:candidate:467546` in the pre-release attempt file |

**Owner ruling, 2026-12-31.** The owner answered `SEED:retail:candidate:467546`: keep the spell out.
The rejection now stands as the owner's own ruling and its "needs owner review" mark is gone;
`RULINGS.md` was regenerated from this bundle the same day. No row changed.

## What a later run should re-check

- **467546 Path of the Waterworks**, if a spellbook dump shows a player owns it or its text changes.
- **The two kept pairings** (1011, 1651), if either spell's text changes.
- **The current raids.** The Group Finder lists The Dreamrift, The Voidspire, March on Quel'Danas,
  Sporefall, The Tidebound Grotto, The Venomous Abyss and The Unbinding of Kith'ix, and this build
  has no Path-of teleport for any of them. A later season may add some.
- **The smoke checks** TELE-7 and TELE-8 (`docs/smoke-tests.md`) cover the first run's moved keys.
  This run changed no row, so it adds no check.
