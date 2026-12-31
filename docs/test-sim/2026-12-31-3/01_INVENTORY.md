# Test and sim mode re-look, 2026-12-31, third run: inventory

Run by `/dev-copilot:wow-test-sim-mode-data release` (dev-copilot 3.2.0), as the `sim` step of
`/dev-copilot:wow-pre-release`, on `feat/2026-12-30-pre-release` at `ef081aa`. The second run of the day is
`docs/test-sim/2026-12-31-2/`; `bcaacb3` touched `settings/` after it, which is why this run exists.

- **Standard:** v2.154.0 (2026-12-31), read from the sibling `WowAddonStandards` checkout, clean and at
  `git ls-remote origin master` (`e0d5927`), the same commit the second run read.
- **LibKa0s:** v1.152.0. Nothing under `libs/` or `tests/` changed since the second run.
- **Clients:** retail, so one client column.

## What changed since the second run

| Commit | Change | On the popup, the chat summary or the samples? |
|---|---|---|
| `bcaacb3` | One comment in `settings/Slash.lua` loses a line number; one comment in `.luacheckrc`; the audit pointer in `CLAUDE.md` | No. With comments stripped, `settings/Slash.lua` is byte-identical at `def6072` and `ef081aa` |
| `3917f7b`, `1c4acdb`, `ef081aa` | Docs and the pre-release attempt file | No |

`core/`, `modules/`, `locales/`, `defaults/` and the TOC did not change.

## 1.1 to 1.5

Carried over, not measured again: `docs/test-sim/2026-12-31/01_INVENTORY.md` has them (68 rows, one test-mode handler,
four literal session-only samples, the one-shot preview, no unlock preview and no simulator).

- **Smoke rows with a blank Result:** TEST-4, TEST-15, TEST-17, TEST-18, TEST-20 and PANEL-25, read again today.

## 1.7 The baseline

At `ef081aa`: `lua tests/run.lua` 1251 passed, 0 failed, 1 skipped, at `--jobs 1` and `--jobs 4`; `luacheck .` 0
warnings / 0 errors in 86 files; the seed tests pass. Green.
