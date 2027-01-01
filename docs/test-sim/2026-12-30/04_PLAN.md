# Test and sim mode re-look, 2026-12-30: the plan

Approval: the owner's ruling of 2026-12-28 that a release runs this re-look and closes what the sample data can close,
without asking. All three rows of `03_FIX_LIST.md` are taken.

## Calls made here

- **The raid is The Venomous Abyss, Heroic.** The client's Group Finder table at build 12.1.7.71586 lists it as map 3004
  (activities 1955 to 1957), and the teleport list has no spell for that map, so the empty Teleport row is a real case.
  Only the client can show that the Group Finder offers it this season, so TEST-20 reads that in game.
- **A state word, not a busier default.** The default sample stays the Mythic+ one, and `/wg test raid` shows the raid
  on demand.
- **Healer.** The default draws the damage role and `sparse` none, so `raid` draws the healer.
- **`Unknown` for the missing leader.** That is what a live capture stores (`buildCapture`), not an empty field.
- **`Beat the timer`** is a literal in the sample, like its title: it stands in for text the server sends.
- **Smoke.** TEST-4, TEST-15, TEST-17 and TEST-18 changed, so their pass marks came off.

## Ledger

| ID | Status | Commit |
|---|---|---|
| TS3-1 | done | the commit that adds this file |
| TS3-2 | done | the same |
| TS3-3 | done | the same |

Each new or widened case was seen to fail before the data landed: 7 failures, then 0.

## The gate after the fixes

`lua tests/run.lua` and `--jobs auto`: 1230 passed, 0 failed, 1 skipped. `luacheck .`: 0 warnings / 0 errors in 82
files. Seed tests: 26, OK.
