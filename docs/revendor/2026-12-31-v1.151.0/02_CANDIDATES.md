# Candidates: LibKa0s v1.150.0 -> v1.151.0

Read from the library's `CHANGELOG.md` block v1.151.0 and the two API documents it links.

| Surface | What it is | Class here |
|---|---|---|
| `O.DropSaveDrafts` | Forgets unsaved settings text | Owed, not offered: done in the re-vendor's commit (`01_DELTA.md`, *Blockers*) |
| `EditBox` rows as save boxes (OptionsWidgets 50) | A row shows whether its text is stored | Delivered by the copy; this addon has no such row |
| `O.SaveBox`, `O.SaveBoxState`, `draftKey` | The same for a box a page makes itself | Not a candidate: no settings page here makes a text box |
| `W.SaveBox` and its four companions | The same in a window | Not a candidate: the popup has no text box |

No candidate. The modules this addon declined earlier are settled in `docs/adoption-declines.md`, and nothing in this release
changes a premise there.
