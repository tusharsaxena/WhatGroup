# WhatGroup: debug coverage, fix list, 2026-12-31, second run

Nothing to fix.

The code changed since the first bundle of today only lost lines, and it opened no gap. The nine rows of 2026-12-30 are
still built or written down in `docs/debug.md`. The newest audit (`docs/audits/2026-12-31/`) lists no debug-logging
finding.

## For LibKa0s

Nothing new. `DEBUG:unsafe:LibKa0s/DebugLogTiming.lua:OpenTimer` was reported to LibKa0s on 2026-12-31 and is still in the
vendored v1.152.0 (`libs/LibKa0s/DebugLogTiming.lua:122`).

## Side findings

None. `CCN:core/WhatGroup.lua:reloadProfile`, the side finding of the first bundle, is gone: no function is above 15.
