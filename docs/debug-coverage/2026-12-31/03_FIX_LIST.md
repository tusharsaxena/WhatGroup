# WhatGroup: debug coverage, fix list, 2026-12-31

Nothing to fix.

The nine rows of 2026-12-30 are built or written down (`docs/debug-coverage/2026-12-30/04_PLAN.md`), and the code changed
since then opened no gap. A verb or the key refused under a performance capture has its line and names the hold. A changed
*Group* checkbox is a settings write like any other, and the report prints it when it is off. The newest audit
(`docs/audits/2026-12-30/`) lists no debug-logging finding.

## For LibKa0s

Nothing new. `DEBUG:unsafe:LibKa0s/DebugLogTiming.lua:OpenTimer`, from the last bundle, was reported to LibKa0s on
2026-12-31. It stays in the vendored copy until the library ships the change.

## Side findings

- `CCN:core/WhatGroup.lua:reloadProfile` (`core/WhatGroup.lua:248`): the function measures a complexity of 17, over the
  limit of 15. It was 15 until the LibKa0s v1.151.0 re-vendor (cd0ae94) added the call that drops unsaved settings text. It
  is not debug code, so it is not changed here. The question is in `docs/pre-release-checklist/attempt.json` for the
  fixes step. No other function is above 15.
