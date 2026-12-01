# 03 Decisions

No interview and no GitHub issue in this run. The owner ruled upfront (Ka0sAddonsCommonTasks `docs/2026-12-01-REVENDOR_LIBKA0S_V1_124/00_PLAN.md`, *Owner rulings*, 2026-12-01), and declines are recorded here rather than filed (owner rulings of 2026-11-06 and 2026-12-01).

## The rulings that reach this addon

| Ruling | Effect here |
|---|---|
| *Clear-win adoptions: the lead decides, adopting every candidate both discovery passes rated `adopt`* | All three WhatGroup candidates were rated `adopt` by both passes, so all three are adopted as RV124A-WG. |
| DragHandle place spec (#120), adopt in six named addons | Not this addon: the popup is a window dragged by its title bar and builds no DragHandle. |
| TooltipBlock full port in ItemSearch and LootHistory only | Not this addon: it writes into no tooltip it does not own. |
| Icon chooser rows, new icon settings, header mark badges, Skin Tester samples | Not this addon: none names WhatGroup. |
| PFE `W.DropRecord`, PanelMaster `W.SnapNearest` declined | Not this addon. |
| Sync-docs citation ruling | M3 (SD124-WG), not this item. |

## Adopted

All three in one item, RV124A-WG.

**`placeor`.** The teleport tooltip places through `Tip.PlaceOr(GameTooltip, btn, nil, popup)`, follows late growth through `Tip.FollowGrowth`, and the leave hides it through `Tip.HideFor`. The host wrapper `placeTeleportTip` is retired, including its minor-1 `PlaceBeside`-then-attach arm: this addon vendors Tooltip minor 2, and LibStub never lets an older minor win over it, so that arm could only run if the vendored copy were removed. The library-absent arm stays, as the repo's degradation convention requires: the hand attach above the button (`TIP_GAP`) and an `IsOwned` check on leave. The visible placement is unchanged (TELE-9). One documented difference: with readable geometry and no room beside the popup, the chain now tries `PlaceAttached` before the attach-above, so the tooltip may open below the button when there is no room above it. That is the standard's attach rule.

**`headerart`.** `FrameLayout.PaintLock` repaints the lock mark through `b:SetArt(icon)`, so `GetArt` and the recorded crop follow the face. It falls back to `NS.Icon` + `SetTexture` when the mark has no `SetArt`, or when `SetArt` answers false because no Media copy resolves the art. The `__tip` write and the re-show of an open tooltip stay unchanged, because minor 3 has no tip setter.

**`keybindmock`.** The keybind cases hand their mock to `Kit.keybindThroughTab` as its trailing argument, and `tests/run.lua`'s `useBindingMock` (the write to `Kit.__exposedMock`) is removed.

Carried from the M1 review: `docs/test-cases.md` was stale and lacked `test_toc_paths`. It is regenerated in this item.

## Declined

None for this addon. `plan-data/declined.tsv` has no WhatGroup row, and discovery named no other candidate (02_CANDIDATES.md, *Checked, no candidate*).
