# 02 Candidates, LibKa0s v1.113.0 -> v1.124.0

Sources: Ka0sAddonsCommonTasks `docs/2026-12-01-REVENDOR_LIBKA0S_V1_124/inputs/discovery.json` (entry `"addon": "WhatGroup"`, a scan and a skeptic pass over the whole span). Each candidate was re-verified against this repo after the RV124-WG copy and against LibKa0s `docs/api/Tooltip/version-2-docs.md`, `docs/api/Widgets/version-31.4.7.18.3.8.8.7.3.2.1-docs.md` and the vendored `libs/LibKa0s/Tooltip.lua`, `libs/LibKa0s/WidgetsHeader.lua` and `tests/_kit/bindings_xml.lua`. Both passes rated all three `adopt`, and the skeptic refuted none.

## `placeor`: Tooltip minor 2 `PlaceOr`, `FollowGrowth` and `HideFor` for the teleport button tooltip

Shipped v1.123.0 (Tooltip minor 2, LK-124A). Effort S, not user-visible except the leave fix.

Evidence (line numbers as discovery read them, before RV124A-WG):

- Host code: `modules/Frame.lua:561` (a local `TIP_GAP` copy), `:563-569` (`placeTeleportTip`, which runs `PlaceBeside(tip, btn, f)` and otherwise attaches BOTTOM on TOP + `TIP_GAP` by hand), `:571-576` (`onTeleportEnter`: `SetOwner` at `ANCHOR_NONE`, `SetSpellByID`, `Show`, then place), `:578` (`onTeleportLeave = GameTooltip:Hide()`, with no owner check).
- Library: Tooltip version-2 doc, `PlaceOr`, `FollowGrowth` and `HideFor` (*What a consumer owes*: replace the wrapper with `PlaceOr`, the growth hook with `FollowGrowth` and hide-for-owner with `HideFor`, feature-detected on `type(Tip.PlaceOr) == "function"`). `Tooltip.lua` `lib.PlaceOr` runs `lib.PlaceBeside(tip, el, group)`, else `lib.PlaceAttached`, else `attachAbove`. `lib.HideFor` hides only while `owns(tip, owner)`.

Change proposed: the teleport tooltip places through `Tip.PlaceOr(GameTooltip, btn, nil, popup)`, follows growth with `Tip.FollowGrowth(GameTooltip, btn)`, and the leave becomes `Tip.HideFor(GameTooltip, btn)`, else `if GameTooltip:IsOwned(btn) then GameTooltip:Hide() end`. Add tests that pin the `PlaceOr` call, the re-place on growth and the leave sparing another owner's tooltip.

Value: about six lines of wrapper go. Leaving the button stops hiding another frame's tooltip, and a spell tooltip that grows after Show is placed again instead of staying at a stale point.

Risk: low. When `PlaceBeside` fails on readable geometry, `PlaceOr` tries `PlaceAttached` before the attach-above, so the tooltip can flip below the button when there is no room above. That flip is the standard's attach rule. `FollowGrowth` installs two `HookScript`s on `GameTooltip` once.

## `headerart`: WidgetsHeader minor 3 `btn:SetArt` for the lock mark's state-driven face

Shipped v1.123.0 (WidgetsHeader minor 3). Effort S, not user-visible.

Evidence: `modules/FrameLayout.lua:78-94` (`PaintLock` writes `b.__tip`, then `b.icon:SetTexture(NS.Icon(icon))`). In the library, `WidgetsHeader.lua` `artOf` resolves `Media.Icon(owner, name)`, the build records `b.__art = spec.icon`, `setArt` sets the texture through `artOf`, records `__art` and re-applies the crop, and `SetArt` / `GetArt` are installed on every mark. The Widgets doc says never to set a mark's texture by hand, or the recorded art and crop go stale.

Change proposed: `PaintLock` calls `b:SetArt(icon)` when the mark has it, and keeps the `NS.Icon` + `SetTexture` lines as the fallback for a copy without it (or a `SetArt` that answers false). The lock cases assert `b:GetArt()` after each toggle.

Value: the mark's recorded state matches its face, and the addon stops writing the mark's texture itself, which the library documents as unsupported.

Risk: minimal. `setArt` answers false and changes nothing when the art cannot be resolved, and the fallback then paints the texture.

## `keybindmock`: kit revision 68, `Kit.keybindThroughTab` takes a trailing mock

Shipped v1.123.0 (kit revision 68, LK-115). Effort S, test-only.

Evidence: `tests/run.lua:121-124` (`useBindingMock = function(m) Kit.__exposedMock = m end`, a write to a kit-private field), `tests/test_keybinds.lua:16`, `:84` (`T.useBindingMock(mock)`), `:163`, `:188-189` (`T.keybindThroughTab(rows[1], slot, key[, mods])`). In the kit, `bindings_xml.lua` `Kit.keybindThroughTab(row, slot, key, mods, mock)` uses `mock or env()` and fails on a non-table mock.

Change proposed: `keybindRows()` drops `T.useBindingMock(mock)`, each `T.keybindThroughTab` call passes the case's mock fifth (with `nil` mods where there are none), and `useBindingMock` leaves the harness table.

Value: the keybind cases stop depending on `Kit.__exposedMock`.

Risk: none at runtime. A revision-67 kit would ignore the fifth argument, so the change lands after the kit copy (RV124-WG).

## Checked, no candidate

From discovery's `notApplicable`, confirmed: `Core.PixelSize` (no `__PixelSize` read or pixel math); TooltipBlock (the addon writes into no tooltip it does not own); Tooltip `ShowLines` (the only addon tooltip is a spell tooltip, and the launcher and header-mark tips are the library's); `O.IconChooser` and IconBrowser `Lease` / `Resolve` (no icon choice in settings); the DragHandle place spec, dock, `DropRecord`, snap and WidgetsDragPlace (the popup is a window dragged by its title bar, not a DragHandle anchor); `shownWhen {all=}` (no `shownWhen` rows); the header mark badge and `SetShownState` (the lock always shows and its face carries its state); Feed, FeedPreview and toasts (no toast feed); the page banner's fourth act (no banner); ForeverDB (Retail-only, no item or NPC lookups); Verdict and `Sim:Cover` (no gear judging; Sim is used only for `Sim.Sample`); the class-list seed contract (the seeds are teleport spells); the Media dash icon, Spots, vendx, named objects, the countdown bar look, part text style and feed drag (no use site); `core/CoreSetup.lua`'s `SetBackdrop` (the library-absent skin fallback); the kit's unresolved-tag skip (automatic).

## Blockers

All three were fixed in the RV124-WG copy commit (01_DELTA.md, 05_SUMMARY.md): the `test_toc_paths` kit suite entry in `tests/run.lua`, the new files in `tests/loader.lua`'s XML-ordered list, and the five `O.IconChooser*` names on `tests/test_surface_parity.lua`'s Options ignore list.
