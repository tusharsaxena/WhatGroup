Delta: LibKa0s v1.150.0 -> v1.151.0

Taken from the tag (`ac03634a`) by the `libka0s` step of `/dev-copilot:wow-pre-release`. The tag was local, not yet pushed.

## Base

`CLAUDE.md`'s provenance line named v1.150.0 (`grep -n '[Bb]undles' CLAUDE.md`), and so did it at `bfaa470`, the last commit
that touched either payload (`git log -1 -- libs/LibKa0s tests/_kit`). The newest bundle, `2026-12-30-v1.150.0/`, states
base v1.149.0, and the line at `bfaa470^` named v1.149.0, so it needs no correction. Every tag this addon vendored since
its first bundle has a record (100 vendored, 100 recorded), so no span bundle is owed.

## Payload before the copy

`diff -rq` of the v1.150.0 tag against `libs/LibKa0s/` and `tests/_kit/`: only the undeclared icons, the voice pack and the ten
Forever files are missing here. Nothing had forked. After the copy, both diffs against v1.151.0 were empty, content and bytes.

## Per-file minors

`git diff v1.150.0 v1.151.0 -- LibKa0s` in the library: four Lua files and the XML that loads them.

| File | Old | New |
|---|---|---|
| `Options.lua` | 43 | 44 |
| `OptionsWidgets.lua` | 49 | 50 |
| `WidgetsSaveBox.lua` | new | 1 |
| `OptionsSaveBox.lua` | new | 1 |

## Test kit

Revision 84, unchanged. The two `testkit/` folders are identical.

## Contract changes under the majors this addon looks up

From `docs/api/Options/version-44.5.50.5.7.3.10.19.6.2.4.23.5.15.8.5.8.10.16.4.1.2.6.3.1.2.1-docs.md` and the v1.151.0 block of
the library's `CHANGELOG.md`:

- Every `dialogControl = "EditBox"` row is now a save box: a refresh keeps text that is being typed, and Enter on unchanged
  text writes nothing. **This addon has no such row** and makes no AceGUI `EditBox`. The one library composer that emits such a
  row is `CalloutSettings.lua`, which this addon does not call
  (`grep -rn 'dialogControl *= *"EditBox"' settings core modules libs/LibKa0s`), so nothing on screen changes.
- `O.RestoreDefaults` and `O.RestoreAllDefaults` forget the unsaved text of the rows they reset. The host's own
  `RestoreAllDefaults` is a profile reset, so it reaches the same call through the profile handler below.

There is no `__Attach` call outside `libs/` and `tests/_kit/`.

## Blockers

The library's *What a consumer owes*, each with one right fix, done in the re-vendor's commit:

| Owed | Here |
|---|---|
| `O.DropSaveDrafts()` on profile changed, copied and reset | `core/WhatGroup.lua`, `reloadProfile`, before the refresh; all three events end there |
| A stand-in held to the surface adds the new members | `settings/OptionsSetup.lua`: `SaveBox`, `SaveBoxState`, `DropSaveDrafts` |
| A harness that loads files by name adds the two | `tests/loader.lua` |
| Re-pin `Options` 43 and `OptionsWidgets` 49 | Not applicable: no suite pins them |
| A smoke row for its text rows | Not applicable: there is no text row to check |

## Declarations

- **Icons:** kept. The save box draws `confirm`, which the line already names.
- **Forever:** `no.` kept. No addon file reads ForeverDB, Recipes or GatherNodes. The TOC loads `libs\LibKa0s\LibKa0s.xml`
  (line 41) and does not name `LibKa0sForever.xml`.
