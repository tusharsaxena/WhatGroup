# WhatGroup: version proposal, 2026-12-31 (releasing-§3)

- Base: 2.2.0 (the TOC at 2.2.0-release)
- Proposed: **2.3.0 (minor)**. The owner confirms it.
- Range: 2.2.0-release..e8fc90c, 18 commits, merges left out

## The commits

- e8fc90c README check: one question for the owner: none. Touches only paths .pkgmeta ignores
- e2e442a Docs: sync with the code before the release: none. Touches only paths .pkgmeta ignores
- 2765128 Test mode: a raid sample, a missing leader and the server's playstyle text: raised to minor. The helper read patch; the diff adds `/wg test raid` and `/wg test notify raid`, which a player can type
- c211435 docs(debug): debug coverage bundle, 2026-12-30, nine findings awaiting rulings: none. Touches only paths .pkgmeta ignores
- 02a84f8 TeleportSpells: Retail re-validation against 12.1.7.71586 (2026-12-30): patch. Player files changed, nothing new named
- 54d0b07 Settings review 2026-12-30: 4 decisions, awaiting rulings: none. Touches only paths .pkgmeta ignores
- a84f4fd Audit 2026-12-30 against standard v2.153.1: none. Touches only paths .pkgmeta ignores
- bfaa470 Re-vendor LibKa0s v1.150.0: none. Touches only paths .pkgmeta ignores
- 485bf70 Docs: quirks catalog at standard v2.153.1, with the right AbbreviateNumbers call: none. Touches only paths .pkgmeta ignores
- 7e66db4 R2-WG: re-vendor LibKa0s v1.149.0 and name this addon's own tool windows: patch. Reads as a fix, re-vendor or wording change
- 3dbf323 Smoke: the owner passed the 2 checks of the 2026-12-28 issue batch: none. Touches only paths .pkgmeta ignores
- e4703d6 RV-WG: re-vendor LibKa0s v1.148.0 and add Tool window scale: minor. A new setting, Tool window scale
- ebe50f6 Link the README's License, Standard and Tests badges (LibKa0s#174): patch. Player files changed, nothing new named
- f215e95 Re-vendor LibKa0s v1.145.0: no change in game: patch. Reads as a fix, re-vendor or wording change
- 013454e Re-vendor LibKa0s v1.144.0: WebP is binary, no change in game: none. Touches only paths .pkgmeta ignores
- ef6e1d5 Showcase: publish to CurseForge: patch. Player files changed, nothing new named
- e5773a7 Showcase: render the deck: none. Touches only paths .pkgmeta ignores
- 76e8766 Re-vendor LibKa0s v1.143.0: no visible change: patch. Reads as a fix, re-vendor or wording change

Nothing in the range removes or renames a setting or a command, and the stored schema is unchanged, so it is not major.

## Flags

None.

## The drafted highlights

Drafted by the version step of this chain on 2026-12-30, with the de-AI pass run there. They are not the owner's words yet.

- Added a Tool window scale slider to the Window tab of the General page. It sizes the debug console, its copy window and the skin picker, from half to double size<br>- Added `/wg test raid`, which previews the popup with a raid group that has no teleport. `/wg test notify raid` plays the chat line and popup once for the same group<br>- Setting tooltips on the Master controls and Window tabs now say what the default is

They describe the tree at e8fc90c. An accepted question that changes what players see, such as the Group checkbox, needs a line added.

No perf sentence: `tests/perf.lua` exists and its suite runs.
