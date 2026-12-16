# Test and sim mode re-look: execution plan (2026-12-16)

Phase 2b of `/dev-copilot:wow-test-sim-mode-data`, run from `03_FIX_LIST.md` (frozen with 01 and 02
from approval on; only the ledger below moves). Branch `feat/2026-12-16-pre-release`, opened by the
run lead for the pre-release run (Ka0sAddonsCommonTasks `84c330f PR-PLAN`). Retail only (roster
Clients `retail`). Standard v2.134.0, LibKa0s v1.135.0.

## Approved rows

| ID | Priority | What lands |
|---|---|---|
| TS2-1 | P1 | The one-shot preview (`/wg test notify [sparse\|long]`, the panel's *Test notification* button) wears a second amber `TestStrip`, `f.previewStrip`, built lazily on the first preview, docked under the title bar, reading `PREVIEW: …`, right-click *End preview*. A load with no Widgets library marks the title instead. Smoke TEST-19 added; POPUP-1 and TEST-9 Results cleared. Supersedes Q4 of the 2026-12-09 approval. |
| TS2-2 | P3 | Suite case: no sample hands its synthetic activityID 990001 to `C_LFGList.GetActivityInfoTable` or to a spell read. |
| TS2-3 | P3 | Docs for TS2-1 and TS2-2: `docs/frame.md`, `docs/slash-dispatch.md`, README usage line, `docs/testing.md`, `docs/test-cases.md` and the badge, the `modules/FrameLayout.lua` header comment. |

## The owner's answers

The run lead relayed the owner's request ("update test/sim mode data … for all addons that support
it") and the run rule in `03_FIX_LIST.md` → `## Owner approval`. No further questions were asked.

## Claude's calls

- **Two strips, not one** (`03_FIX_LIST.md`, open decision 1). The library fixes a strip's end label
  and `onEnd` at birth, so the preview gets its own strip with its own *End preview* row. Only one
  ever shows: a preview ends test mode, and test mode's start hides the preview strip.
- **The preview strip's end** runs the Close button's body (`dismissPopup`), so a right-click is a
  dismissal in the full sense: the popup goes away and the preview ends.
- **The no-Widgets title word** for the preview is `L["Preview"]`, added beside `L["Test mode"]`.
- **Where the strip is shown:** `ShowFrame(preview)`, once the gate allows the show, just before the
  popup goes up. Every end of the preview (`endPreview`: f's OnHide, `dismissPopup`, the next
  `ShowFrame`, the gate's hide, `declineShow`, the stand-down) hides it, and so does test mode's start.

## Left for later

TS2-4, TS2-5 and TS2-6 stay DEFERRED for the owner, as `03_FIX_LIST.md` records (each an old K-only
state of a feature unchanged since `2.0.0-release`).

## Ledger

| ID | Status | Commit |
|---|---|---|
| TS2-1 | Done: `f.previewStrip` + title word, 6 cases, TEST-19, POPUP-1/TEST-9 amended; Retail 1208/0/1, luacheck 0/0, perf api/iter unchanged | `def317e` |
| TS2-2 | Done: 1 case, falsified by a `Compat.GetActivityInfoTable(990001)` read in `SampleInfo` (red), reverted; Retail 1209/0/1, luacheck 0/0 | `afb6414` |
| TS2-3 | Done: `docs/frame.md`, `docs/slash-dispatch.md`, README usage line and badge (1209/1209), `docs/scope.md`, `docs/module-map.md`, `docs/testing.md`, regenerated `docs/test-cases.md`; the `modules/FrameLayout.lua` and `modules/FrameSkin.lua` header comments landed with TS2-1; `docs/test-sim/` was already in the ARCHITECTURE documentation map. Retail 1209/0/1, luacheck 0/0 | this commit (`TS2-3:`) |
