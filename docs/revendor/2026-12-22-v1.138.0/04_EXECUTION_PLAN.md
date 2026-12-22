# Execution plan: LibKa0s v1.138.0

1. **IR-RV-WhatGroup: re-vendor LibKa0s v1.138.0** (this bundle's commit). Both payloads whole from the local tag, the provenance line rolled to v1.138.0, `LibKa0s forever: no.` written under the icons line, the tag's `tools/prune-icons.lua` run (icons, sounds, Forever files), and the four 3g blockers fixed: `tests/loader.lua`'s explicit list, `H.KeepProbe` in `settings/OptionsSetup.lua`'s stub, and `tests/test_frame_skin.lua`'s title-anchor and crop assertions. Gate: `lua tests/run.lua` and `--jobs auto`, `luacheck .` 0/0, `tests/perf.lua`, the seed tests, the 1500-line cap; `docs/test-cases.md` unchanged (`diff <(lua tests/run.lua --list) docs/test-cases.md` silent).
2. **IR-RV-WhatGroup: standards reference v2.137.0** (separate commit).
3. **IR-R-WhatGroup** (later item of the same run): the icon crop sites and the zoom floor, test first.
