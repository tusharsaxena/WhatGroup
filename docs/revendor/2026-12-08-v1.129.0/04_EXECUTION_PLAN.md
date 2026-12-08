# 04 Execution plan

Each adopted candidate: characterization test first, then the change, then `ka0s-bounded luacheck .` 0/0 and `ka0s-bounded lua tests/run.lua` green, then its own commit.

## B1: `O.SkinNoticeArm` (`54d6e4a`)

- Files: `core/SkinSetup.lua` (`NS.MaybeShowSkinNotice`, `NS.HideSkinPicker`, the `noticeTimer` local), docs naming the old timer (`docs/performance.md`, `docs/ARCHITECTURE.md`, `docs/stand-down.md`), `docs/smoke-tests.md` (SKIN-44).
- Characterization, written and green before the move (`tests/test_skinsetup.lua`, *skin notice:* cases): repeated combat asks arm one AceTimer retry that asks again; the chain stops once the ask no longer answers combat; `NS.HideSkinPicker` puts out the armed retry; stood down, the ask records only, answers `standdown` and arms nothing. `tests/test_disabled.lua` *disabled 4* (no timer, no write after the stand-down) is the second proof.
- The proving assertion: the live AceTimer count (`mock.__timers()`) and the ask count, which a per-ask timer, a handle-less timer or a missed cancel all move.

## B2: facade `S.Escape` (`726cee0`)

- Files: `modules/FrameSkin.lua` (`FrameSkin.Title`), `core/SkinSetup.lua` (`NS.SkinEscape` deleted), `docs/module-map.md`, `docs/skins.md`.
- Characterization, green before the move (`tests/test_frame_skin.lua`): the title's bytes pinned from the token, not through the helper (`|cffffd700WhatGroup|r — Group Info` on Ka0s Default; the computed `title.text` escape under another skin), and a new case pinning the library-absent title to the same bytes.
- The proving assertion: the title string, byte for byte, live and degraded.
