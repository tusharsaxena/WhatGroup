# Test and sim mode re-look, 2026-12-31, second run: inventory

Run by `/dev-copilot:wow-test-sim-mode-data release` (dev-copilot 3.2.0), as the `sim` step of
`/dev-copilot:wow-pre-release`, on `feat/2026-12-30-pre-release` at `a72bd77`. The first run of the day is
`docs/test-sim/2026-12-31/`; `9705b81` touched `core/` and `settings/` after it.

- **Standard:** v2.154.0 (2026-12-31), read from the sibling `WowAddonStandards` checkout, clean and at
  `git ls-remote origin master` (`e0d5927`). `preview-mode` has not changed since v2.153.1.
- **LibKa0s:** v1.152.0. No Sim file and not the test strip's file changed since v1.151.0; the kit did not either.
- **Clients:** retail, so one client column.

## What changed since the first run

| Commit | Change | On the popup, the chat summary or the samples? |
|---|---|---|
| `9705b81` | LibKa0s v1.152.0. `reloadProfile` no longer calls `DropSaveDrafts`; the library-absent stub loses three members | No. The addon has no text row, and no preview read them |
| `724ec86`, `31ea504` | Comments in `tests/`, docs, and the profile handler split (folded back by `9705b81`) | No |

The other commits touch docs only. `core/TestPreview.lua`, `modules/`, `locales/`, `defaults/` and the TOC did not
change.

## 1.1 to 1.5

As `docs/test-sim/2026-12-31/01_INVENTORY.md` has them: 68 rows, one test-mode handler, four literal session-only
samples (default, `sparse`, `long`, `raid`), the one-shot preview, no unlock preview and no simulator. No row, sample,
suite or smoke row was added or removed.

- **Game content.** Map 2805 and spell 1254400 are in the teleport list. Map 3004 is in the stored
  `GroupFinderActivity` table of build 12.1.7.71586; TEST-20 reads it in game. `## Interface: 120107` is unchanged.
- **Secret values and combat.** The render paths did not change, so the `Kit.secret` cases still cover them.
- **Smoke rows with a blank Result:** TEST-4, TEST-15, TEST-17, TEST-18, TEST-20 and PANEL-25, as before.

## 1.7 The baseline

At `a72bd77`: `lua tests/run.lua` 1251 passed, 0 failed, 1 skipped, at `--jobs 1` and `--jobs 4`; `luacheck .` 0
warnings / 0 errors in 86 files; the 26 seed tests pass. Green. One case fewer than the first run: `9705b81` deleted
the one for the unsaved settings text.
