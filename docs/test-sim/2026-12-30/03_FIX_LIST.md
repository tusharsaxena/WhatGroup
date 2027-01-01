# Test and sim mode re-look, 2026-12-30: the fix list

Retail only. No P1 and no P2 row. Three P3 rows, each carried over from earlier bundles, where it was left for the owner.
Under `release` they are taken, because each closes in the sample data.

| ID | First listed as | Priority | Closes | Kind | Files | Case that pins it | Smoke |
|---|---|---|---|---|---|---|---|
| TS3-1 | TS2-4 (2026-12-16), TS-1 (2026-12-26) | P3 | Row 18: Leader reads `Unknown` | data in `sparse` | `core/TestPreview.lua` | *the sparse sample shows an unknown leader, on the popup and in chat* | TEST-15 and TEST-18 amended |
| TS3-2 | TS2-5 (2026-12-16), TS-2 (2026-12-26) | P3 | Row 16a: Type `Raid (Current)`, a healer, a real map with no teleport | a held **state** word, `raid` | `core/TestPreview.lua`, `settings/Slash.lua`, `locales/enUS.lua` | *`/wg test raid` holds the raid sample*; *`/wg test notify raid` prints the raid summary* | TEST-20 new; TEST-4 and TEST-18 amended |
| TS3-3 | TS2-6 (2026-12-16), TS-3 (2026-12-26) | P3 | Row 23: the server's playstyle text | data in `long` | `core/TestPreview.lua` | *the long sample shows the server's own playstyle text* | TEST-17 amended |

## Left for later

None.

## Side findings

None. (The 2026-12-16 one, TEST-13's blank Result, is closed: the owner reported a pass on 2026-12-25.)

## Upstream items

None.
