# 02 - Findings (2026-12-31)

Against Ka0s WoW Addon Standard v2.153.1. A second look after the rulings of `docs/settings/2026-12-30/` were built. Nothing new
was found, so there is nothing to rule.

## Coverage now

| | Covered | Fixed by design | Not covered | Cannot apply |
|---|---|---|---|---|
| Elements (25) | 16 | 8 | 0 | 1 |
| Knobs (9) | 2 | 7 | 0 | 0 |

On 2026-12-30 nine elements and six knobs were not covered, and one knob had only a command.

## Missing (SC)

None.

## Misplaced (SL)

None. The new *Group* row sits first among the line toggles, as its line prints first.

## Badly worded (SR)

None in the addon's own rows. All thirteen rows on *Notifications* state their default, and each closing sentence comes after it. No
label is over 40 characters.

## Upstream items

None new. SR-4 and SR-5 of 2026-12-30, on the shared *Window* tab, were reported on LibKa0s on 2026-12-31. The files this step reads
for that tab did not change in v1.151.0.

## Side findings

None.

## Taste notes

Unchanged from 2026-12-30: the short line labels and *Width (px)* / *Height (px)* stay as they are, both on purpose.

## For another part

None: all three parts ran.

## Carried forward

Nothing. All four decisions of 2026-12-30 were ruled, and no row's *Re-open when* has happened.
