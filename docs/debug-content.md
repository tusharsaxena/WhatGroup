# Debug content

The on-screen debug console is **LibKa0s-DebugLog-1.0**, wired by `core/DebugLogSetup.lua` from a
descriptor. The window, the line format, the buffer, the scrollbar and line counter, the copy and
clear controls, the enable seam and the diagnostics report's frame are all the library's, and the
library documents them once: LibKa0s `docs/api/DebugLog/` (major `LibKa0s-DebugLog-1.0`, minor 28 with
its secondary files `DebugLogDiagnostics.lua` at minor 19, `DebugLogGates.lua` at minor 2,
`DebugLogWindow.lua` at minor 7 and `DebugLogTiming.lua` at minor 1, documented as version 28.19.2.7.1; the vendored tag is the one on the `CLAUDE.md` provenance line). This page does not restate any of it.

What this page holds is the part only WhatGroup knows: what the descriptor hands the library, the
tags this addon logs under, where the session flag lives, what `/wg debug` does, and how to add a
line. It is a Tier 3 doc (see `ARCHITECTURE.md` → `## Documentation map`). The diagnostics report
(`/wg diagnostics`, `debug-logging-§14`) is a debug surface beyond the console, so the Tier 2
[debug.md](./debug.md) now ships beside this page and documents the report: its two forms, what it
prints section by section, its caps and what it never does.

## What the descriptor supplies

`core/DebugLogSetup.lua` hands `lib:New` only what the library cannot know:

- `name = addonName` — seeds the frame globals `WhatGroupDebugWindow`,
  `WhatGroupDebugCopyWindow`, `WhatGroupDebugCopyScroll`, the names `/framestack` and any Esc-close
  muscle memory expect.
- `title = NS.BRAND_SHORT` (`"WhatGroup"`) — the plain name without the brand word (WT-WG); the library appends its own `" — Debug"`.
- `font = resolveConsoleFont(NS.FONT_MONO)` — `NS.FONT_MONO` is the library payload's JetBrains Mono,
  resolved through `core/MediaSetup.lua`'s `NS.MediaFont` seam. The path is **probed** once at load
  (`CreateFont("WhatGroupFontProbe"):SetFont(path, 10, "")`) and `Fonts\ARIALN.TTF` is passed instead
  when the probe fails (debug-logging-§2's fetch-failure fallback). `SetFont` answers `false` on a file
  it cannot load and raises nothing, so without the probe a packager that dropped the library's
  `media/` would give a proportional console with nothing in the error log to say why. The probe
  resolves at load because the library validates `descriptor.font` as a string at `:New` time.
- `slash = "/wg"` — only composes the console checkbox's tooltip.
- `addonName = addonName` — passed **beside** `name`, not instead of it. `name` seeds frame globals;
  `addonName` is what the library builds a **texture path** from, so its close, clear and copy
  controls draw the collection's marks rather than a multiplication sign and the words `Clear` and
  `Copy`. A wrong value draws nothing and raises nothing.
- `isEnabled` / `setEnabled` — the flag **stays this addon's** (`NS.State.debug`); see below.
- `print` / `safeToString` — thin **call-time** forwarders to `NS.Print` / `NS.SafeToString`
  (`NS.SafeToString` is published by `core/CoreSetup.lua`; `NS.Print` is `core/WhatGroup.lua`'s
  reclaim of the printer CoreSetup publishes as `NS.Util.print`, which AceConsole's `:Print` mixin
  would otherwise clobber). Never captured references, so a later re-publish is honored.
- `initSummary` — `WhatGroup:InitSummary()`. The library owns *when* the `[Init]` line is written
  (on enable, right after the `[Debug] logging enabled` bracket); only the addon knows what it says.
- `onVisibilityChanged` — calls `Settings.Helpers.RefreshAll()` so the Master controls tab's console
  checkbox re-syncs when the window is closed with Esc or the `×`.
- `brandName = "Ka0s WhatGroup"` — the full brand the diagnostics report's begin and end markers
  carry, so a paste holding several addons' reports can be split.
- `diagnostics` — a function that answers `NS.Diagnostics.Sections()`, read at **run** time, because
  `modules/Diagnostics.lua` loads after this file. Its sections are [debug.md](./debug.md)'s subject.
- `L` — a **plain** table holding one key, `DIAG_WRITTEN`, the report's chat line resolved through
  `NS.L`. It is the one console string a player reads in chat, so it is the one this addon routes.
  Never `NS.L` itself: its metatable answers every key with the key, and the console would render
  `DEBUG_ON` in place of English. The library reads the table with `rawget`, so every other key keeps
  the library's English.

Deliberately **not** passed: `skin` / `applySkin` / `makeCloseButton`, because the library's own
default is the normative Ka0s window edge.

**TOC slot: after `core/WhatGroup.lua`.** The library validates `name`, `title`, `font`, `isEnabled`
and `setEnabled` at `:New` time, and both `NS.FONT_MONO` and `NS.State.debug` are defined in
`core/WhatGroup.lua`. Nothing calls `NS.Debug` at file load.

What `core/DebugLogSetup.lua` publishes: **`NS.Debug(tag, fmt, ...)`**, bound **bare** from the
library's `D.Debug` so every call site passes its tag first, and **`NS.DebugLog`**, the library
instance. Their contracts (gating, zero allocation when off, secret-safe formatting, the members of
the instance) are the library's document, not this page.

## The `[Init]` line

`WhatGroup:InitSummary()` (in `core/WhatGroup.lua`) is a pure builder. It returns the identity fields
the standard requires first, `WhatGroup v<version>, schema v<schemaVersion>, profile '<profile>'`, then
the runtime state `(enabled=…, notify.delay=…s, autoShow=…, inGroup=…, hasPending=…)` on the same line
(debug-logging-§5). When `registerFeatureEvents` refused an event name, the line ends
`, rejected events: <names>`, read from the session-only `NS.RejectedEvents` that
`NS.SafeRegisterEvent` fills (WG-06). That clause is the only record of a refused name; nothing is
printed to chat. It is absent when every name registered. On a client without Blizzard's addon link
type the line then ends `, link route: SetItemRef post-hook (degraded client)`: the one dependency a
"the chat link does nothing" report turns on, logged here because this line lands once, at enable,
and the flag is off at login. It is absent on a client with the normal route.

## Tag vocabulary

Each console line carries its tag in brackets; the tag is the first argument at the call site.

- **Lifecycle** — `Init` (the summary above), `Migrate` (only when `RunMigrations` actually moves the
  version, `core/Database.lua`, through the console's at-enable queue so the login run lands when
  logging is first turned on). The latch's stand-down and stand-up edges are the library's
  `Lifecycle` line (below); this addon writes no edge line of its own.
- **Capture flow** (`core/WhatGroup.lua`) — `Apply` (one merged line per apply:
  `id=… captured "…" (activity=… map=… m+=…)`), `Capture` (no-op / wipe decisions), `LFG` (status
  events), `Invite` (accepted, with the captured role and the winning `source=fresh|queued`), `Roster` (in-group transitions
  only), `Notify` (`scheduling` / `fired` / `canceled` / skip), `ChatLink`, `Test`.
- **Frame** (`modules/Frame.lua`) — `Frame` (`popup shown …` or `popup not shown …`, `teleport spellID=… known=…`, the
  teleport button press) and `Test`.
- **Settings** — `Set`, the tag every settings line carries (debug-logging-§10):
  - `[Set] <path> = <value>` — the one canonical settings-change line, written by
    `LibKa0s-Schema-1.0`'s write seam through the `debug` forwarder `settings/Schema.lua` passes it. A
    single-row `/wg reset <path>` lands here too.
  - `[Set] reset profile '<name>' to defaults (N rows)` — the whole-profile reset (`/wg resetall` and
    the panel's Defaults button), logged once by the `OnProfileReset` handler in `core/WhatGroup.lua`.
    N is the rows the reset changed. A reset driven straight at the db logs the line without a count.
  - `[Set] copied profile '<A>' → '<B>'` — a profile copy, logged once by `OnProfileCopied`.
  - `[Set] deleted profile '<name>'` — a profile deletion, logged once by `OnProfileDeleted`.
  - `[Set] reset <scope>: N rows` — the bulk bracket's one line around the library's reset walks.
    N is the rows whose stored value changed.

  A bulk act that ends in an error still logs its one line, with ` (stopped by an error)` appended.
- **Profile** — `[Profile] switched to '<name>'`, a profile switch, logged once by
  `WhatGroup:OnProfileChanged` in `core/WhatGroup.lua`. A switch rewrites no row through the seam, so
  it carries no `[Set]` line (debug-logging-§10, [profiles.md](./profiles.md)).
- **Library lines through this addon's sink** (LibKa0s v1.65.0) — each module writes its own
  refusals and edges through the `debug(tag, message)` forwarder its descriptor is passed, and this
  addon MUST NOT write a second copy of any of them (debug-logging-§8):
  - `Cmd` (`LibKa0s-Slash-1.0` minor 18, `settings/Slash.lua`): `refused <verb>[ <arg>]: <guard>`
    for every refusal the dispatcher decides (the disabled gate, an unknown verb, get/set/reset usage
    and not-found, a parse or write refusal, the profile verb's refusals).
  - `Lifecycle` (`LibKa0s-Lifecycle-1.0` minor 3, `core/LifecycleSetup.lua`): `stood down: added
    <key> (holds: <set>)` / `stood up: released <key> (holds: none)`, once per edge.
  - `Cfg` (`LibKa0s-Options-1.0`, `settings/OptionsSetup.lua`): the category parked in combat and
    flushed at combat end, opened or refused in combat, and each write, Defaults, button or tab the
    combat lock refuses (`<what> refused (in combat)`, once per combat).
  - `Launcher` (`LibKa0s-Launcher-1.0` minor 5, `core/LauncherSetup.lua`): its events through
    `debug`, and its registration state lines through `debugAtEnable`, the console's at-enable queue.
- **Change gates** — a line that must land once, or only when it changes, goes through the
  console's own gate, never a memo of this addon's: `NS.DebugErrorOnce` is `D.DebugOnce` keyed by
  site and error, and the teleport state line is `D.DebugChanged`. The library re-arms both on
  `Clear` and on turning logging on.
- **Console** — `Debug` (the enable/disable bracket lines, written by the library).

Every line each tag carries, and when, is the [Coverage](./debug.md#coverage) table in debug.md.
The set is otherwise open; add a tag as needed. The content rules the addon follows are **coverage**
of the main flows (debug-logging-§8), **coalescing** to one summary line per pass (debug-logging-§9),
and **one `[Set]` line per settings change at the single seam** (debug-logging-§10).

## The enabled flag is this addon's

`NS.State.debug` is a **runtime flag independent of the window's visibility**:

- **Session-only**: default off, never in SavedVariables, reset to off on every `/reload` and login.
  It is **not** a schema row (WG-12), so there is no `/wg set debug`.
- The **window's visibility** is one, on the Master controls tab: `options-ui-§15` makes "Debug
  console" one of the canonical nine, so it is a `sessionOnly` schema row on the path
  `state.debugConsole`. `settings/Schema.lua`'s `SESSION` table binds that row to
  `D:ConsoleCheckbox()`'s own `get`/`set`, so nothing about it reaches `db.profile`. `BuildDefaults`
  skips the row; `RestoreAllDefaults` sweeps it by hand (`options-ui-§12`).
- Logging and the window are independent, so a bug can be reproduced first and the log opened after.
- The slash verb and the header toggle both write the flag through the library's one `SetEnabled`
  seam, which calls back into the descriptor's `setEnabled` (debug-logging-§5).

## Slash semantics (`/wg debug`)

Handled by `runDebug` in `settings/Slash.lua`:

- `/wg debug diagnostics` — writes the diagnostics report (`D:RunDiagnostics()`). Tested **first**,
  in any case; see [debug.md](./debug.md).
- `/wg debug` — **toggles the console window** (`D:Toggle()`); logging state untouched.
- `/wg debug on` / `/wg debug off` — set the session flag through `D:SetEnabled`.
- Any other word — the three-line usage. `diag` is such a word: no short name runs the report.

See [slash-dispatch.md](./slash-dispatch.md) for the dispatch table.

## When the library is missing

`core/DebugLogSetup.lua` degrades rather than errors. The stub answers **every** member the addon
calls, and the **flag still works**: `NS.State.debug` is this addon's, so `/wg debug on` still moves it
and still prints the color-coded ack. What is lost is the window, and the stub says so once per entry
point: enabling, asking for the window, and asking for the copy box each spend their own announce
token, phrased as `NS.LIBKA0S_MISSING` plus the consequence. `ConsoleCheckbox()` still answers a
well-formed spec whose tooltip carries the same sentence.

The stub's `RunDiagnostics` prints `/wg diagnostics is unavailable: the LibKa0s library did not
load.` on the collection's library-absent line, writes nothing and returns 0.

The stub copies **no** formatter. Nothing in the addon calls them outside the library's own `Add`,
and hand-transcribing them is the duplicate debug-logging-§3 and testing-§8 forbid.

## Adding a debug line

Call the sink with a tag, a format and raw values. Format args are applied only when debug is on, so
string-building stays behind the gate (debug-logging-§4, debug-logging-§9):

```lua
NS.Debug("Apply", 'id=%s captured "%s" (map=%s)', id, title, mapID)
```

No guard at the call site: `NS.Debug` self-gates on `NS.State.debug`. Cover the main flows, coalesce
repeating paths to one summary line per pass, and log each settings change once at the write seam.

## Tests

`tests/test_debuglog.lua` covers the addon's side: the `NS.FONT_MONO` constant and both branches of
the font probe (through the mock's `fontFetchFails` table), the window-vs-flag `/wg debug` semantics,
the `[Init]` summary's content and position, the zero-write-when-off contract, the `%d`-with-a-secret
path, and the one-`[Set]`-per-change and one-`[Set]`-per-bulk-reset content rules.

`tests/test_libka0s.lua` covers the seam: `NS.DebugLog` is the library's instance and `NS.Debug` is
bound bare, the frame globals and the composed window title are unchanged, the flag stays the
addon's, and `[Init]` is reached through the descriptor. `tests/test_libka0s_degraded.lua` covers the
degraded stub, which answers every member while copying no formatter.

`tests/test_debug_coverage.lua` covers the lines ruled in from `docs/debug-coverage/`.

The diagnostics report's cases are listed in [debug.md](./debug.md#where-else-this-is-pinned).

The in-game scrollbar and counter checks are [smoke-tests.md](./smoke-tests.md) DIAG-4 and DIAG-5
(the counter pinning at 3000).
