# 04 Execution plan

One M2 item in this repo, on `feat/2026-12-01-revendor-libka0s-v1-124`, after RV124-WG.

## RV124A-WG: clear-win adoptions (`placeor`, `headerart`, `keybindmock`)

1. **Characterize today.** The existing `tests/test_frame_tooltip.lua` cases pin where the teleport tooltip opens (right of the popup, left without room, `PlaceBeside` once with the popup as group, attached above on unreadable geometry and with the major absent, hidden on leave). The `tests/test_frame_header.lua` lock cases pin the drawn art (`GetTexture`) and the tip through every toggle path. The keybind cases pin the client store. All green before any production change. A new header case pins the fallback: a `SetArt` that answers false still repaints the face.
2. **The new behaviour, red first.** Four new cases, red against the pre-RV124A-WG code: the placer is `Tip.PlaceOr` (body kind, the popup as group); a tooltip that grows after Show is re-placed while the button owns it and not after another owner takes it; the leave spares another owner's tooltip; the lock mark's `GetArt` follows its face through `SetArt`. One more case, red against the old harness: no host test file reaches `Kit.__exposedMock` and the harness has no `useBindingMock`.
3. **Implement.** `modules/Frame.lua`: `placeTeleportTip` retired; `onTeleportEnter` calls `PlaceOr` and `FollowGrowth` (feature-detected), else attaches above by hand; `onTeleportLeave` calls `HideFor`, else hides only while `IsOwned`. `modules/FrameLayout.lua`: `PaintLock` through `SetArt` with the `SetTexture` fallback. `tests/run.lua` and `tests/test_keybinds.lua`: the trailing mock. No icon is newly drawn, so the `LibKa0s icons:` line and the prune are unchanged.
4. **Gate.** `ka0s-bounded luacheck .` 0/0; `ka0s-bounded lua tests/run.lua` green; the seed contract's unittest; the 1500-line cap; `tests/perf.lua` (recorded only). `docs/test-cases.md` regenerated (this also adds the missing `test_toc_paths`), the README badge set, and `docs/ARCHITECTURE.md`, `docs/frame.md`, `docs/module-map.md` and `docs/testing.md` updated where they named the retired code.
5. **Smoke.** TELE-10 and POPUP-16 added to `docs/smoke-tests.md` (the owner runs them).
6. **Commit** `RV124A-WG: ...`, with this bundle's 02-04 and the updated 05_SUMMARY.md.
