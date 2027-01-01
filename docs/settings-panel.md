# Settings system

A single flat array `WhatGroup.Settings.Schema` declares every option. One row drives six surfaces simultaneously, so adding a setting is a single-row diff.

The **Master controls** block is the exception, and it is the library's: `Helpers.MasterControls` composes options-ui-§15's canonical ten-control tab from one declaration in `settings/Panel.lua`, which splices the rows it returns at the head of the array. Everything else — the schema rows and the data seams that read and write them — lives in `settings/Schema.lua` and that half is genuinely this addon's. The panel *machinery* is not: the canvas factory, the header and breadcrumb, the lazy Defaults button, the AceGUI ScrollFrame, the widget makers, the two-column flow engine, the tab strip and its chrome band, the page registry and the refresh fan-out are `LibKa0s-Options-1.0`'s, wired up in `settings/OptionsSetup.lua`. `settings/Panel.lua` keeps only the landing page's body, the one action button the library's makers cannot express, and the General page's registration.

## Six surfaces, one row

| Surface | Mechanism |
|---|---|
| Settings panel widget | `Helpers.RenderTabbedSchema(ctx, "general", AFTER_GROUP)` → `Helpers.RenderRows` → `Helpers.RenderField` → the library's CheckBox / Slider makers; each maker appends a refresher closure to **`ctx.refreshers`** (per panel, not a global registry) |
| `/wg list` | `Sl:CliList()` (`LibKa0s-Slash-1.0`) groups the schema by `section` — this addon's `groupKey`, because these rows carry no `page` — and prints `path = formattedValue` per row |
| `/wg get <path>` | `Sl:CliGet` → `Helpers.FindSchema(path)` → `lib.FormatValue`, which honors `def.fmt` for numbers |
| `/wg set <path> <value>` | `Sl:CliSet` → type-aware parse → `Helpers.Set(path, value)` (orchestrated: writes value, logs one `[Set]` line, fires `onChange`, runs `RefreshAll` in one call) |
| AceDB defaults | `Settings.BuildDefaults()` walks the schema, threads each row's `default` into the right slot under `profile.*` |
| `/wg reset <path>`, `/wg resetall` + Defaults button | **One row:** `Sl:CliReset` → `Helpers.ApplyDefault(row)` — the ordinary `Set` path, no confirmation. **Everything:** `/wg resetall` and the Defaults button both open `WHATGROUP_RESET_ALL` (the button through `Settings.ConfirmResetAll`, which refuses in combat first) → on confirm, refused in combat through `O.RefuseInCombat` → `Helpers.RestoreAllDefaults()` (one `db:ResetProfile()`, which empties the active profile in place, merges the defaults back and fires `OnProfileReset`; then the `sessionOnly` rows are restored by hand, because a profile reset cannot reach storage that is not the db) |

`/wg reset` taking a path is a **breaking change** — it used to be the confirmation-gated global wipe, which is now `/wg resetall`. A bare `/wg reset` prints a deprecation naming both replacements rather than a usage error, because the old form still parses as something. See [slash-dispatch.md](./slash-dispatch.md).

The schema is settings-only — the action buttons (Reset position / Reset all settings, and the "Test notification" button) render through the `AFTER_GROUP` hook table in `settings/Panel.lua`, not as schema rows. See [Action buttons](#action-buttons-aftergroup).

## Row format

```lua
{
    section,            -- groups in /wg list output (general, frame, notify)
    group,              -- TAB in the Settings panel ("Master controls", "Notifications")
    subgroup,           -- optional SUBSECTION heading inside a tab that mixes control kinds
                        --   (options-ui-§7) — drawn whenever it changes, never suppressed
    path,               -- dotted path into db.profile (e.g. "notify.delay")
    type,               -- "bool" | "number" | "string" (an enum, with `values` + `sorting`)
    label, tooltip,
    default,
    min, max, step, fmt,    -- numbers only (fmt is %s-style for /wg get formatting)
    values, sorting,        -- strings only: the enum's key→label map and its display order
    onChange,               -- optional fn(value) called by panel widget + /wg set (NOT by RestoreAllDefaults — reset skips onChange)
    solo,                   -- if true, render alone in the left half of its own row (right half empty)
    startsLine,             -- flush the pending line BEFORE this row, so a declared pair cannot split
    sessionOnly,            -- storage is the row's own get/set, never db.profile — see below
}
```

**`sessionOnly`** is what keeps the debug console and the popup's test mode off SavedVariables, though both are schema rows. `settings/Schema.lua` holds a `SESSION` table keyed by path, and `Settings.StampClosureRows` gives each composed session row its own `get` / `set` from it before `settings/Panel.lua` adds the block to the schema. The schema runtime reads and writes a row that carries both through them, never through `db.profile`, so a session path never reaches the db from any caller — the panel checkbox, `/wg set`, `ApplyDefault` and the reset sweep all funnel through that one seam. `BuildDefaults` skips such a row outright, and `RestoreAllDefaults` restores it row by row because `db:ResetProfile()` cannot reach it (options-ui-§12). The console's pair is `NS.DebugLog:ConsoleCheckbox()`'s, unchanged from when the checkbox was drawn by hand; test mode's is `WhatGroup:TestModeCheckbox()`, in `modules/Frame.lua`, which owns the popup.

Number rows render as a slider that **commits on release** — the library's maker writes from `OnMouseUp`, snapping to `step` relative to `min`. Its opt-in live-commit path (`row.commitOn = "change"`, throttled through the descriptor's `scheduleTimer`) is not used here: nothing in this addon previews a delay while you drag it, and no `scheduleTimer` is passed.

### Action buttons (afterGroup)

Non-setting affordances live outside the schema. `Helpers.RenderTabbedSchema(ctx, pageKey, afterGroup, pairWith)` takes the same two hook tables `RenderSchema` does; this page passes only the first, `afterGroup`, with two entries:

- **`afterGroup`** — `{ [groupName] = function(ctx) ... end }`. Fires once per render, after the named group's last schema row is flushed, so the widget starts on a fresh line *below* the grid. Two entries now:
  - **`[Helpers.MASTER_GROUP]`** — the composer's own tail, drawing options-ui-§15's closing **button pair**: *Reset position* (this addon is not frameless) and *Reset all settings*. The group name **is** the hook key, so a hand-typed copy of it detaches the hook the moment the library renames the group — silently, because `afterGroup` fires per group and a hook that matches nothing simply never runs. The key is therefore `Helpers.MASTER_GROUP`, the constant `OptionsCompose.lua` publishes and stamps onto the rows themselves. It is added after the constructor, under an `if`, because the library-less stub carries the composer functions and none of their published data (`options-ui-§1`) — and on that path there are no Master controls rows to hook, so no entry is the right answer rather than a fallback spelling.
  - **`["Notifications"]`** — the **Test notification** button (`Helpers.InlineButton` → `WhatGroup:RunTest()`). It followed the tab its group ended up on: "General" became the Master controls tab, then Chat and Popup merged into Notifications (item 020), the one tab that holds every row the run previews: the delay, the chat summary's lines and the popup's auto-open and size. It is named for what it runs, never a bare *Test*, so it cannot be mistaken for *Test mode* (options-ui-§21). It is painted for this owner's skin (`NS.SkinPaintAce`) when the Scope lets the panel take the skin ([The Skin tab](#the-skin-tab)). It is deliberately **not** folded into the reset pair or the composer's `leadButton` — a 160-px left-aligned action is not one of options-ui-§15's two resets, and a chat preview on Master controls would sit away from every row it previews.

There is **no `pairWith` table any more.** It carried exactly one entry — a bespoke `SessionCheckbox` drawing the Debug console beside **Enable** — and options-ui-§15 makes that console a canonical row of the Master controls block instead. The console itself is untouched: same window, same `NS.DebugLog:ConsoleCheckbox()` `get`/`set`, reached now through `settings/Schema.lua`'s `SESSION` table rather than through a hook.

`AFTER_GROUP` is a file-scope constant. That is safe because the library's one-shot bookkeeping is *call-local* — it never consumes the caller's entries — so a re-render draws both buttons again instead of silently dropping them.

**Kept tabs** (LibKa0s#160, OptionsTabbed minor 5). General's `GENERAL_OPTS` carries `keep = true`: a tab the player leaves is kept, and the click back re-shows the same widgets at the top of the scroll with each row's refresher run once, instead of building the tab again. A skin change is a view switch in the library, and a profile change here only re-reads values (`Helpers.RefreshAll` is `RefreshScalars`), so neither lets a kept body go; a structural refresh does. Every row has a refresher and neither `AFTER_GROUP` hook holds state, so no tab takes an `O.KeepProbe`.

Re-sync is push, not poll: the console can be closed with its own × or ESC (or opened by `/wg debug`) while the panel is open, so `core/DebugLogSetup.lua` passes an `onVisibilityChanged` hook that calls `Helpers.RefreshAll()`. If the panel is on screen the checkbox moves immediately; if it is hidden the page is flagged dirty and re-renders on its next `OnShow`. The window is hidden at every login, so the checkbox always starts unchecked (WG-12 / debug-logging-§5).

```lua
local MASTER_ROWS, MASTER_TAIL = Helpers.MasterControls{ ... }

local AFTER_GROUP = {
    ["Notifications"] = function(ctx)
        Helpers.InlineButton(ctx, {
            text    = "Test notification",
            tooltip = "...",
            onClick = function() WhatGroup:RunTest() end,
        })
    end,
}

-- Reset position | Reset all settings. Library-owned name, and nil on a library-less load.
if Helpers.MASTER_GROUP then
    AFTER_GROUP[Helpers.MASTER_GROUP] = MASTER_TAIL
end
```

`Helpers.InlineButton` is host-owned and the only widget maker that is: the library's `InlineButtonPair` lays *two* buttons across one Flow row at `BUTTON_PAIR_REL` each, and passing it a single spec renders this button at half the panel width. A fixed 160-px left-aligned control is not expressible there, so declining was the smaller change ([`LIBKA0S-09`](https://github.com/tusharsaxena/WhatGroup/issues/9)). It still reads `Helpers.AceGUI`, `Helpers.EnsureScroll`, `Helpers.AttachTooltip`, `Helpers.AddSpacer` and `Helpers.ROW_VSPACER` off the instance rather than restating any of them — a host copy of a library constant is the copy that goes stale.

`WhatGroup:RunTest()` is the same code path `/wg test notify` invokes, so the two affordances stay in lockstep.

## Helpers

**`Settings.Helpers` *is* the `LibKa0s-Options-1.0` instance.** `settings/Schema.lua` runs first and hangs its data seams (`Get` / `Set` / `FindSchema` / `ValidateSchema` / `ApplyDefault` / `RestoreAllDefaults` / `RefreshAll`) on a plain table; `settings/OptionsSetup.lua` then calls `lib:New(...)`, copies those members **onto the instance**, and publishes the instance as `Settings.Helpers`. So one table answers both halves, and `Helpers.X` resolves to the library's `X` unless this addon supplied one.

The direction matters. Copying the library's members onto the host's table would look equivalent and is not: `RenderRows` resolves `RenderField` from the instance at call time, so a test that swapped a member on a copy-across table would be spying on a function nobody calls. `settings/Schema.lua`'s file-local `Helpers` upvalue still points at the pre-move table — harmless, because the members are the same function objects and no state lives on either table.

The copy is unconditional, and the one collision is deliberate: **`Helpers.RestoreAllDefaults` overrides the library's member of the same name** ([`LIBKA0S-08`](https://github.com/tusharsaxena/WhatGroup/issues/10)). Copying only where the instance was nil silently handed every caller the library's row-by-row form, and the suite said so. The library's per-page `RestoreDefaults(pageKey, ctx)` is a different verb with a different arity and is untouched — nothing calls it today, because this addon's Defaults button is confirmation-gated and goes through the popup instead.

**The schema runtime.** All schema reads and writes go through ONE `LibKa0s-Schema-1.0` instance, `NS.SchemaRuntime`, built at file scope in `settings/Schema.lua` over the live `Schema` array (held by reference) with `resolveRoot` = `db.profile`, `announce` = `RefreshAll`, the `NS.Debug` sink gated on `NS.State.debug`, and `resetExempt = { ['global.minimap.shown'] = true }`. `Helpers.Get` / `Set` / `FindSchema` / `ApplyDefault` **are** its `Get` / `Set` / `FindRow` / `ApplyDefault`, and the Options and Slash descriptors bind the same members as values. `settings/SchemaSetup.lua` loads directly above and decides which library that `:New` runs on: `LibKa0s-Schema-1.0`, or on an install without it `HostSchemaStub`, the write-completing and log-silent degradation stub the library's Schema version-2 doc describes (a deliberate, documented duplication). **A read does not write** (savedvariables-§2): `Get` on a path whose parents do not exist answers nil without creating anything, while a write materializes the intermediate tables it walks through. **No `writeThrough` list** is passed to either (WhatGroup#22): on a library-absent load the composed `enabled` and `state.testMode` have no row, and the verbs that write them print the library-absent line instead (`options-ui-§1` route (b), a documented deviation).

| Helper | Purpose |
|---|---|
| `Helpers.Get(path)` | The runtime's `Get`. A row that carries a `get` (the stamped session and global rows) answers through it; everything else is read from `db.profile`. `db.profile` not built yet, an empty path, or an intermediate segment that does not exist reads nil **without creating anything**. A *typo'd* path reads as a silent nil; `ValidateSchema` is the seam that catches a bad `path`. |
| `Helpers.Set(path, value)` | **The single write-path**, the runtime's `Set`, in the library's contract order: refuse a path no row declares (`false, "Setting not found: <path>"`, nothing stored), store (a copy, or through the row's own `set`), log one `[Set] <path> = <value>` console line (the canonical settings-change trace, debug-logging-§10), run the row's `onChange` (a raising `onChange` propagates, after the value landed), then `announce` → `RefreshAll`. Answers `true` on success. Every caller — the CLI (`/wg set`), the library's widget makers via the descriptor's `set`, `ApplyDefault`, `RestoreAllDefaults`' session sweep, the host verbs — routes through here so the side effects can't drift out of sync. There is no raw writer and no skip option. The seam's per-row line is muted inside the bulk bracket (the runtime's `BulkBegin` / `BulkEnd`, and the descriptor's `bulkBegin` / `bulkEnd` around the library's `RestoreDefaults` / `RestoreAllDefaults`), wired defensively because neither of those is on a live path here. While bracketed, the runtime tallies only the writes whose read-back moved, and the outermost close logs one `[Set] reset <scope>: N rows` line. It logs nothing when the act reset the profile, or when a profile reset fired inside the bracket, because the `OnProfileReset` handler's line stands for the act. A write that raises is not counted. An act that ends in an error still logs its one line, with ` (stopped by an error)` appended. |
| `Helpers.FindSchema(path)` | The runtime's `FindRow`: the indexed row for `path` (first registered wins on a duplicate), or nil. |
| `Helpers.ValidateSchema()` | The runtime's `Validate` (a non-table row, a missing `path`, an unknown `type` of bool/number/string, a missing `group`, a duplicate path) plus this addon's own check of `section` and `label`, the counts summed. Chat-prints each error; non-fatal. Runs once, as the descriptor's `validate`, before the page builders. |
| `Helpers.ApplyDefault(row)` | The runtime's `ApplyDefault`: `Set(row.path, copy of row.default)`, so the single-row reset takes the same write path a `/wg set` does — same `[Set]` line, same `onChange`, same refresh. A row with no default is not restored, and the minimap row is vetoed while a bracket is open (`resetExempt`). Reached from `/wg reset <path>`, as the slash descriptor's `applyDefault`. It is also the options descriptor's `applyDefault` — the seam the library's `RestoreDefaults` / `RestoreAllDefaults` would call — but neither of those verbs is on a live path here (see below). |
| `Helpers.RestoreAllDefaults()` | **A profile reset** (`options-ui-§12`), and the same act as AceDBOptions' own Reset Profile. **1.** `db:ResetProfile()` — AceDB empties the active profile **in place** (so anything holding `db.profile` keeps the live table), merges the defaults back, and fires `OnProfileReset`, which `core/WhatGroup.lua` answers by re-running the migrations and refreshing every open panel. That is what drops an orphaned key a key-by-key overwrite would leave behind — a value from a removed or renamed row, or one hand-edited into SavedVariables — and it is the one mechanism that can restore a stored **array**, which a row walk can never address. **2.** Each row the reset veto lets through — `Settings.VetoedFromResetAll`, named once and also the Options descriptor's `skipRestoreAll`, which passes the `sessionOnly` rows and nothing on the Profiles page (`options-ui-§3`) — is then restored through the runtime's `ApplyDefault`, inside one `BulkRun('reset', 'profile', …)` bracket marked as a profile reset (so no per-row `[Set]` line and no bracket line), because a profile reset cannot reach storage that is not the db; for the debug console that means the window closes. Each of those writes refreshes once through `announce`. The reset logs **one** line, `[Set] reset profile '<name>' to defaults (N rows)` (debug-logging-§10), and it comes from the `OnProfileReset` handler rather than from here: the profile-event handler logs a wholesale replacement, and no per-row onChange runs for it. What this function adds is N, through the runtime's `ResetCounted`: before `db:ResetProfile()` runs it counts the stored rows (the global minimap row excluded) whose value differs from the default, which are the rows the reset actually changes, and the handler takes that count through `Settings.ConsumeResetCount`. The count is cleared on both exits. If `db:ResetProfile()` raises before the handler runs, this function logs the one line itself, without a count and with ` (stopped by an error)` appended, then re-raises. **No `RefreshAll` of its own** — `OnProfileReset`'s handler is the single post-reset reconcile for the profile rows; the only other refreshes are the session sweep's, one per session row. `db.global` (`schemaVersion` and the popup's saved position) is left untouched: a profile reset is not a downgrade. Caller (`StaticPopup` OnAccept, `/wg resetall`) handles confirmation. Overrides the library member of the same name. |
| `Helpers.RefreshAll()` | The host's refresh *name*, kept because the write seam above calls it on every `Set` and the seam file loads first. `settings/OptionsSetup.lua` redefines it as a one-liner onto `RefreshScalars` — writing a value does not change which rows exist, so a rebuild per checkbox click would be waste. What survives in `settings/Schema.lua` is the degraded path: with no panels, a reset must still not raise. |

### Two refresh tiers

There is no `Settings._refreshers`, no `_refresherOrder` and no `_panels`. The registry is the library's and it is **per-ctx**: every widget maker appends its updater closure to the `ctx.refreshers` array of the panel it rendered into, and `ClearScroll` *reassigns* that array on a re-render, so a released widget's closure cannot survive it. Tests reach a live ctx through `Helpers.__panelFor("general")`.

| Tier | What it does |
|---|---|
| `Helpers.RefreshScalars()` | **In place.** Runs each panel's refreshers, so widgets re-read their values without a rebuild. What a plain value write needs — and what `Helpers.RefreshAll` now is. |
| `Helpers.RefreshAllPanels()` | **Structural.** Re-runs each page's declared renderer, so rows that appeared or disappeared are drawn. This addon's schema is fixed, so nothing calls it directly; the library's own `RestoreAllDefaults` would, and that one is overridden. |

Either tier skips a page that is **not on screen** — it flags the ctx dirty and the page re-renders on its next `OnShow`. That is what keeps the Debug console checkbox honest across a panel that was closed while the console was toggled.

### Panel infrastructure helpers

All library members except the last two, which are this addon's (see `settings/Panel.lua`).

| Helper | Purpose |
|---|---|
| `Helpers.CreatePanel(name, title, opts)` | Build a Frame with the unified header (breadcrumb-prefixed `GameFontNormalHuge` title + `Options_HorizontalDivider`-tinted divider + optional Defaults button at top-right) and the three Blizzard canvas callbacks. Returns a `ctx = { panel, body, scroll, refreshers, lastGroup, pageKey }`. `opts.isMain` skips the `"Ka0s WhatGroup <atlas-chevron> "` breadcrumb prefix; `opts.defaultsButton` *records* that the page wants the top-right button (`panel.wantsDefaultsButton`) — the widget itself is built later, on the panel's first show, by `EnsureDefaultsButton`. `panel.OnDefault` **forwards** to `panel.defaultsOnClick` at call time rather than aliasing it, so the Settings window's own footer Defaults control and the header button are one implementation; the page parks its handler after `CreatePanel` returns, so an alias would capture nil forever. |
| `Helpers.EnsureScroll(ctx)` / `Helpers.ClearScroll(ctx)` | Create the page's lazy AceGUI `ScrollFrame` (once), or release its children and reset `ctx.lastGroup` + `ctx.refreshers` for a re-render. The same ScrollFrame is reused. |
| `Helpers.PatchAlwaysShowScrollbar(scroll)` | Rebind an AceGUI ScrollFrame's `FixScroll` so the scrollbar (and its 20-px gutter) stays visible even when content fits — keeps left/right margins symmetric across short and long pages. Restores stock `FixScroll` / `OnRelease` on widget release so the shared AceGUI pool returns clean. |
| `Helpers.Section(ctx, label)` | AceGUI `Heading` widget at `GameFontNormalLarge`, with `SECTION_TOP_SPACER` above (skipped for the first group, where a leading gap reads as a broken top margin) and `SECTION_BOTTOM_SPACER` below. |
| `Helpers.RenderField(ctx, def, parent, relativeWidth)` | Dispatch a single schema row to the right widget maker (`bool` → CheckBox, `number` → Slider, `string` → Dropdown over the row's `values` / `sorting`). |
| `Helpers.SessionCheckbox(ctx, parent, relativeWidth, spec)` | A checkbox wired to `spec.get` / `spec.set` instead of a settings path, for runtime-only state that must never become a saved setting. Registers a refresher like any other widget. |
| `Helpers.RenderSchema(ctx, pageKey, afterGroup?, pairWith?)` | Thin wrapper over `RenderRows` for the rows of one page: emit Section headings on group transitions, pair widgets into 50/50 Flow rows, fire the two hook tables. Each row renders under its own `pcall`, so one corrupt saved value costs that row rather than the rest of the page. **Not what this addon calls** — it is `RenderTabbedSchema`'s own fallback for a page with fewer than two groups. |
| `Helpers.RenderTabbedSchema(ctx, pageKey, afterGroup?, pairWith?)` | **What the General page calls** (`options-ui-§13`). Partitions the page's rows by `group` in declaration order, draws one `TabStrip` tab per group in the page's chrome band, then renders the active group's rows through `RenderRows` with headings suppressed. A tab click is a `ClearScroll` plus a re-render of the same page — no combat gate, because redrawing widgets inside an already-open panel was never a protected action. Falls back to `RenderSchema` when the page has fewer than two groups: one tab is chrome for its own sake. |
| `Helpers.InlineButton(ctx, spec)` | **Host.** One fixed-width (160 px default) action button left-aligned in a full-width Flow row. `spec = { text, tooltip, onClick, width? }`. |
| `Helpers.BuildMainContent(ctx)` | **Host.** Hand the addon-landing-page spec (logo + TOC notes + Slash Commands heading + per-command Labels) to the library's `Helpers.BuildLandingPage`, which renders it as AceGUI widgets in `ctx.scroll`. Handed to the library as the descriptor's `buildMain`, so the library still owns *when* it draws. |

## `BuildDefaults`

Default *values* live in `defaults/Profile.lua` as the nested `NS.C` table (the single place a profile default is hardcoded, savedvariables-§2 / WG-24); each schema row references its value via `default = C.<path>`, and the Master controls block gets the same values through the composer's `defaults` spec. `BuildDefaults` **seeds from `NS.C`**, then walks `Schema` and threads each row's `default` into the right slot under `profile.*` (deep-copying table defaults):

```lua
function Settings.BuildDefaults()
    -- global declares schemaVersion 0 (pre-versioning, so the stamp survives AceDB's
    -- logout strip; see schema.md) and the windows table (WG-26)
    local out = { profile = deepcopy(C),
                  global = { schemaVersion = 0, windows = {}, minimap = { hide = false } } }
    for _, def in ipairs(Schema) do
        if def.path and not def.sessionOnly then
            -- split def.path on "." into segments
            -- create empty tables along the way as needed
            -- assign def.default to the leaf
        end
    end
    return out
end
```

**The seed is not redundant.** On a full load the two halves agree key for key and the walk writes back what the seed already put there. What it buys is the *degraded* load: the Master controls block is composed by LibKa0s, so with the library absent those rows are not in the schema at all — and a schema-only sweep would hand AceDB a profile with no `enabled` key, which reads as false and silently turns the addon off for exactly the install that is already missing a library. `tests/test_libka0s_degraded.lua` compares the two `BuildDefaults` outputs shape for shape.

A `sessionOnly` row is skipped outright: its storage is its own `set()`, and threading a default for it would materialize the very `db.profile` branch WG-12 keeps empty.

Called once in `OnInitialize` and passed to `AceDB:New("WhatGroupDB", defaults, true)`. AceDB's third arg (`true`) puts every character on one shared `Default` profile until the player picks another on the Profiles page ([profiles.md](./profiles.md)).

Because `BuildDefaults` runs at every login, **a new schema row appears with its `default` value the first time the user logs in after the upgrade.** Existing keys are preserved untouched — AceDB merges saved values over the defaults rather than replacing.

## Panel renderer

The General sub-page renders the schema as a two-column AceGUI Flow layout (50/50 per row) inside an always-visible AceGUI `ScrollFrame`. The flow engine is the library's `RenderRows`; the page declares its renderer as

```lua
Helpers.SetRenderer(ctx, function(c)
    Helpers.ClearScroll(c)
    Helpers.RenderTabbedSchema(c, "general", AFTER_GROUP)
end)
```

Only the **active tab's** rows are rendered, so the pairing rules below apply within one group at a time.

Pairing rules:

- **Default**: widgets pair into rows, two per row. The engine maintains a `pendingRow` and `pendingCount`; when `pendingCount` hits 2, it flushes.
- **`solo = true`**: flushes the in-progress row first, then forces the widget onto its own row (left half occupied at 0.5 relative width, right half empty), then flushes again.
- **`group` transition**: on a tabbed page there is none to see — the strip switches groups and each render draws exactly one. (`RenderRows` still flushes and would call `Helpers.Section`; `RenderTabbedSchema` passes `noHeadings`, because the tab already names the group.)
- **`subgroup` transition**: a `Heading` **is** drawn, and is **not** suppressed (options-ui-§7). It names a kind of control inside the tab, so it says something the strip does not. Cleared at every group boundary, so the same name under two groups draws twice.
- **`startsLine = true`**: flushes the pending line *before* the row, so a declared pair cannot be split across two lines. The composer sets it on the first row of each block.
- **`afterGroup[def.group]`**: at the final row of a group (last one in source order, or the next row's group differs), flushes the in-progress row and invokes the callback.

The hook fires **once per render**, and the library tracks that in a call-local set rather than by consuming the caller's table — which is why `AFTER_GROUP` can be a file-scope constant and still survive a re-render.

Layout constants are the library's (`lib.LAYOUT`: `PADDING_X`, `HEADER_TOP`, `HEADER_HEIGHT`, `DEFAULTS_W`, `ROW_VSPACER`, `SECTION_TOP_SPACER`, `SECTION_BOTTOM_SPACER`, `SECTION_HEADING_H`, `BUTTON_PAIR_REL`), and three of them are re-published on the instance for host use (`Helpers.ROW_VSPACER`, `Helpers.SECTION_HEADING_H`, `Helpers.BUTTON_PAIR_REL`). There is deliberately **no host copy of any of them** — options-ui-§8, because a host copy is the copy that goes stale. The only constant in `settings/Panel.lua` is the landing page's own logo path, `MAIN_LOGO_TEXTURE`; the logo's size and the gaps are the library's (`LANDING_LOGO`, `LANDING_GAP_*`), so `BuildMainContent` passes no `logoSize` (options-ui-§5).

### Landing page body

`Helpers.BuildMainContent` hands `Helpers.BuildLandingPage` (LibKa0s-Options) a spec, and the library draws the logo (WG-21 — the one non-Blizzard-default texture in the addon), the TOC `Notes` one-liner, a `Slash Commands` heading via the library's own `Section`, and one Label per command. Those rows come from `NS.SlashCommands:LandingRows()` — `LibKa0s-Slash-1.0`'s single command-row formatter, walking the same `WhatGroup.COMMANDS` table `/wg help` walks. `Sl:HelpRows()` is the identical rows with a two-space indent, so the panel and the chat help cannot drift. The builder re-`ClearScroll`s first, because the library re-runs a renderer when a dirty hidden page is shown again, and it hides the logo texture in the logo group's `OnRelease`: the private body this replaced created the texture straight on a pooled AceGUI SimpleGroup frame and never took it off, so after a re-render the recycled frame (the spacer under the heading) showed the logo a second time.

## Lazy panel build

AceGUI widgets must render against a non-zero panel width. `Settings.RegisterCanvasLayoutSubcategory` parents the panel into the Settings UI, but the panel doesn't get a width until Blizzard sizes it on first show.

**The library owns *when* a page draws.** `Helpers.SetRenderer(ctx, fn)` records the renderer and installs the page's `OnShow`, which builds the Defaults button, is locked under `InCombatLockdown` (LibKa0s v1.46.1, options-ui-§2: the Settings window is left open, a cover goes over the page saying *Settings are locked during combat.*, nothing renders, one gray `COMBAT_LOCKED_NOTICE` chat line prints per combat, and every write, *Defaults*, tab switch, button and checkbox on the page is refused until `PLAYER_REGEN_ENABLED`), and otherwise renders — on first show, and again when a refresh marked the page dirty while it was hidden. Those are the two moments only the page registry can see. The main page goes through the same seam, with `BuildMainContent` as its renderer.

**This addon adds one more frame hop**, and `settings/OptionsSetup.lua` is where. The library calls the renderer and `EnsureDefaultsButton` *synchronously* inside that `OnShow`; WhatGroup wraps both **on the instance** so the actual work runs on the next frame:

```lua
function O.EnsureDefaultsButton(panel)
    if not panel or panel.defaultsBtn or not panel.wantsDefaultsButton then return end
    if panel.__wgDefaultsScheduled then return end
    panel.__wgDefaultsScheduled = true
    C_Timer.After(0, function() baseEnsureDefaultsBtn(panel) end)
end

function O.SetRenderer(ctx, fn)
    baseSetRenderer(ctx, function(c)
        C_Timer.After(0, function()
            local ok, err = pcall(fn, c)
            ...
        end)
    end)
end
```

The `C_Timer.After(0, …)` deferral matters because Blizzard's GameMenu / Logout flows can dispatch our OnShow inside a secure-execute chain (e.g. when the Logout button's callback iterates registered Settings categories). Creating AceGUI frames synchronously inside that protected chain trips `ADDON_ACTION_FORBIDDEN ... 'callback()'`. Returning from OnShow immediately and running the build one frame later moves the frame creation out of the protected context. `tests/test_panel.lua` has pinned that contract since the fix landed.

Two details are load-bearing. Both members are wrapped **on the instance**, because the library resolves them from `O` at call time — a host-side helper sitting beside them would be bypassed by every page the shell draws. And the render is `pcall`'d **in the wrapper**: the library flipped `_rendered` / `_dirty` and returned from its own `pcall` before this hop runs, so without it a raising builder would surface as a bare Lua error with no page named.

This stayed host-local (`LIBKA0S-07`): options-ui-§9 explicitly sanctions the library's synchronous form, so the extra hop is this addon keeping a belt it had already fastened, not a standards requirement. If a second host wants it, it becomes an additive descriptor field upstream.

The **header's Defaults button is built in that same hop**, for two reasons at once. It is an AceGUI frame, so it is subject to the taint rule above. And it must not be built at registration time either: AceGUI is a *shared* library, UI skins restyle its widgets by hooking `RegisterAsWidget`, and a widget created during load — before those hooks exist — keeps Blizzard's stock red `UI-Panel-Button-Up` art for the session. `Settings.Register` runs at `PLAYER_LOGIN`, so building it there is a race against every other addon's load order that WhatGroup only wins by loading late (options-ui-§5). Its click handler is therefore parked at page-build time as `panel.defaultsOnClick` and wired by the builder.

`Helpers.EnsureScroll` (called by every render path) hooks the AceGUI ScrollFrame's `OnSizeChanged` and forwards the size into AceGUI:

```lua
scroll.frame:SetScript("OnSizeChanged", function(_, w, h)
    if scroll.OnWidthSet  then scroll:OnWidthSet(w)  end
    if scroll.OnHeightSet then scroll:OnHeightSet(h) end
    if scroll.DoLayout    then scroll:DoLayout()     end
    if scroll.FixScroll   then scroll:FixScroll()    end
end)
```

Without this forwarder, AceGUI containers parented to a Blizzard frame stay at width 0 even after Blizzard sets a width on the outer panel. The forwarder pushes Blizzard's `SetSize` events into AceGUI's layout pipeline.

See [midnight-quirks.md](./midnight-quirks.md#lazy-acegui-panel-build) for the broader rule.

## `Settings.Register()`

Idempotent (`WhatGroup._settingsRegistered` guard), and thin: it delegates to `Helpers.CreateOptionsPanel()`, which resolves AceGUI, runs the descriptor's `validate` (this addon's `ValidateSchema` — chat-prints typos, non-fatal), registers the main canvas with its landing-page renderer, then drains the page-builder queue. The General page put itself in that queue at file load with `Helpers.RegisterOptionsPage("general", "General", buildGeneralPage)`, and `settings/Profiles.lua`, last in the TOC, queues the Profiles page behind it, so Profiles is the last subcategory (options-ui-§3). Each builder is `pcall`'d separately, so one raising page can't leave a half-registered tree with nothing naming the culprit. `CreateOptionsPanel` is idempotent in its own right — a second call would otherwise register a second Blizzard category and permanently double the refresh fan-out.

**Not combat-guarded** (`options-ui-§9`). Registering a canvas Settings category never taints, and eager registration at load is a MUST — so `Settings.Register()` runs whether or not the player is in combat. The category still registers at login with no user action; in combat the library parks it and lands it at combat end (`LibKa0s-Options-1.0` minor 24 replays the parked registration on `PLAYER_REGEN_ENABLED` and then lets go of the event), so `_settingsRegistered` is set either way and nothing has to call `Register()` a second time. It carried an `InCombatLockdown()` early-return until 2026-08-05, and the cost was real: a `/reload` taken mid-pull left WhatGroup out of the Settings → AddOns list for the rest of that session, since `runConfig`'s fallback call only fires if the player thinks to run `/wg config`. Opening is a different question and is refused separately, inside `Helpers.OpenOptionsPanel` — the *open* path drives Blizzard's protected category switch; the registration path does not.

**Called at login** — from `OnEnable` (PLAYER_LOGIN), so the panel is in the Settings → AddOns list from the moment the player logs in, and again as an idempotent no-op from `runConfig`. This matches every other Ka0s addon: registering a canvas Settings category at login is taint-safe. (An earlier revision deferred this to first `/wg config`, believing the registration tainted GameMenu — a misdiagnosis confounded with the since-removed AceHook closures; see [midnight-quirks.md](./midnight-quirks.md).) WhatGroup's genuine boot-taint sources — the secure teleport button and `UISpecialFrames` insert — stay deferred in `modules/Frame.lua`.



```
Ka0s WhatGroup        ← parent canvas-layout category — landing page (logo, notes, slash list)
├── General            ← subcategory — every schema widget, plus the two afterGroup blocks:
│                         the Master controls reset pair and the Notifications tab's Test notification button
└── Profiles           ← subcategory — AceDBOptions' table, drawn by AceConfigDialog; no Defaults
                          button, absent without AceDBOptions / AceConfig / AceConfigDialog
```

All three pages share the same header layout (gold title + tinted divider) and the same always-visible AceGUI scrollbar; that is the stock look, kept while the Skin tab's **Ignore settings panel** is on (the default), and with it off the chrome takes the addon's skin ([The Skin tab](#the-skin-tab)). The parent's title reads `Ka0s WhatGroup` (no breadcrumb because `opts.isMain = true`); the General sub-page reads `Ka0s WhatGroup <atlas-chevron> General` (separator is the inline atlas `|A:common-icon-forwardarrow:16:16|a` — a real texture, not a font glyph, so it renders identically across font / locale fallback) and carries a Defaults button at top-right. The Profiles sub-page reads `Ka0s WhatGroup <atlas-chevron> Profiles` and has no Defaults button: restoring a default there would mean deleting profiles ([profiles.md](./profiles.md)).

Defaults button → `panel.defaultsOnClick` → `Settings.ConfirmResetAll()` → `StaticPopup_Show("WHATGROUP_RESET_ALL")` → on confirm → `Helpers.RestoreAllDefaults()`. The Master controls *Reset all settings* button runs the same `Settings.ConfirmResetAll()`. `/wg resetall` shows the same popup, and the Settings window's own footer Defaults control forwards through `panel.OnDefault` to the same handler, so all three share one OnAccept body.

**Refused in combat on both halves** (options-ui-§2, *A host confirmation is refused in combat too*; LibKa0s v1.130.0, Options minor 41). The popup sits at `DIALOG`, above the page's combat cover, so it can be opened before a pull and accepted during one, where the write seam never sees it. `Settings.ConfirmResetAll()` asks the options instance's `O.RefuseInCombat("reset", "all settings")` before it opens the popup, and `OnAccept` asks the same before it writes, returning with nothing reset and no acknowledgment. The library prints its gray `COMBAT_LOCKED_NOTICE` at most once per combat and writes one `[Cfg] reset all settings refused (in combat)` line. The two panel buttons are library controls the lock already refuses before they reach the press, so the press check is the rule's second line, kept for any caller that is not one. `/wg resetall` opens the popup itself (a slash verb keeps the slash surface's rule) and still meets the accept check. Without the library the stub's `RefuseInCombat` answers false: there is no lock to refuse with.

`/wg config` calls `Helpers.OpenOptionsPanel()`, which holds the main category's own ID, refuses under `InCombatLockdown()` — the gate lives *there* so every caller is refused, not just this verb — opens the parent, and then unfolds the sidebar tree by reaching into the same path the expand-arrow click handler uses:

```lua
Settings.OpenToCategory(mainCategoryID)

pcall(function()
    local list = SettingsPanel.GetCategoryList
        and SettingsPanel:GetCategoryList()
        or SettingsPanel.CategoryList
    if not (list and list.GetCategoryEntry) then return end
    local entry = list:GetCategoryEntry(mainCategory)
    if entry and entry.SetExpanded then
        entry:SetExpanded(true)
    end
end)
```

The integer `GetID()` is auto-assigned by the API. Don't overwrite `category.ID` with a string — it breaks the lookup. The expansion traversal targets the **CategoryEntry widget** (the visible row), not the category model — that's the object whose `SetExpanded` actually drives the tree redraw. The whole call is `pcall`-wrapped because `CategoryList` / `GetCategoryEntry` / `CategoryEntry:SetExpanded` are private Blizzard internals; if a future patch refactors any of them, the panel still opens, just without the auto-unfold.

The combat refusal is not deferred-and-replayed: Blizzard's category switch is protected, so calling it under lockdown taints the panel for the session, and a panel that opens itself the instant combat drops would steal focus during recovery. The user re-runs the command. The page's own `OnShow` carries the same guard, because the Blizzard AddOns sidebar reaches a panel without going through `OpenOptionsPanel` at all.

### When `LibKa0s-Options-1.0` is absent

`settings/OptionsSetup.lua` installs a stub and returns. It is **the one seam in this addon whose stub no-ops instead of printing an honest line per member**, and the reason is timing: this addon's load-time use of the options surface is empty — `settings/Schema.lua` builds the whole schema from `defaults/Profile.lua`, and `settings/Panel.lua` reaches the instance only inside `Settings.Register` and its page builder, both of which run at `PLAYER_LOGIN`. `tests/test_libka0s_degraded.lua` pins that by loading with the library absent and comparing every hand-written row against a full load — and, separately, comparing the two `BuildDefaults` outputs, which must be identical because the *stored* shape may not depend on whether the library is installed.

**What is genuinely lost on that path is the settings panel itself.** The Master controls rows are the composer's, and the stub answers `MasterControls` with `{}, function() end` — no rows and a hook that draws nothing — so nothing raises. `RegisterOptionsPage`, `RenderTabbedSchema`, `AppearanceTab`'s render and `KeybindingsTab` are stub no-ops too, so no tab renders at all: not Master controls, Notifications, Window, Skin or Keybindings (`FadeRows` answers `{}`, so the Window rows are not in the schema either; `NS.C.window` still seeds the profile). The profile still arrives with every key.

Two entry points do announce, once each: `CreateOptionsPanel` (reached automatically from `OnEnable`) and `OpenOptionsPanel` (reached by `/wg config`) — separate tokens, because a single shared one would always be spent at login and leave the command a silent no-op for the rest of the session. Nothing in the stub copies a widget maker, the flow engine, the header or a layout constant.

## Persisted shape — `WhatGroupDB`

Single SavedVariables (declared in `WhatGroup.toc`). Holds an AceDB instance with the shared `Default` profile plus an account-wide `global` block. The current shape, derived from the schema (`Settings.BuildDefaults`):

```
profile = {
  -- Master controls (options-ui-§15), stored at the profile ROOT
  enabled    = true,
  visibility = "always",   -- always | inCombat | outOfCombat | never
  scale      = 1,          -- 0.5 .. 2
  alpha      = 1,          -- 0 .. 1
  locked     = false,
  frame   = { autoShow = true, width = 420, height = 280 },
  notify  = {
    enabled       = true,
    delay         = 0,
    showGroup     = true,
    showInstance  = true,
    showType      = true,
    showLeader    = true,
    showPlaystyle = true,
    showClickLink = true,
    showTeleport  = true,
    showRole      = true,
  },
  window  = { fade = true, fadeIn = 0.2, fadeOut = 0.2, toolScale = 1 },   -- the Window tab (LibKa0s#98, #167)
  skin    = {          -- the skin this addon wears (skinning-§2); the Skin tab's eight rows
    source = "ka0s", skin = "ka0s", ignorePanel = true, ignoreFonts = false,
    font = "", texture = "", outline = "hud", pickerSeen = false,
  },
}
global = {
  schemaVersion = 0,   -- declared 0 here; NS:RunMigrations (Database.lua) stamps 2
  windows = {          -- persisted standalone-window geometry (WG-26); each entry
    -- [name] = { point, relPoint, x, y }   written on drag-stop, restored on show
  },
  minimap = {          -- LibDBIcon's OWN table (launcher-§3), handed to it at Register
    hide = false,      -- the Minimap button row, INVERTED: the row says shown
    -- minimapPos = 0  -- written by LibDBIcon when the player drags the button
  },
}
```

There is **no `debug` key and no `state` table** — debug is session-only runtime state (`NS.State.debug`), off on every login, never persisted (WG-12). The Master controls tab's "Debug console" checkbox is a schema row on the path `state.debugConsole`, but it is `sessionOnly`: `settings/Schema.lua`'s `SESSION` table gives that row its own `get` / `set`, `BuildDefaults` skips it, and the toggle drives the console *window's* visibility only — neither a profile key nor the debug logging flag. The **Test mode** checkbox (`state.testMode`) takes the same route to `modules/Frame.lua`'s session flag, `NS.State.testMode`. Capture / pending state (`capturesByResult`, `pendingApplications`, `pendingInfo`, `wasInGroup`) is likewise **session-only** and never touches SavedVariables. See [data-flow.md](./data-flow.md#state) for why.

## Pages

One row per settings subcategory page (documentation-§3, options-ui-§5). WhatGroup registers two; the landing page above them is the parent category, not a subcategory, and its body is described under [Landing page body](#landing-page-body). The tabs belong to the page → tab → row tree below, starting at [The tab strip](#the-tab-strip).

| Page | Covers |
|---|---|
| **General** | Every setting WhatGroup has, on three schema tabs, the library's **Skin** tab ([The Skin tab](#the-skin-tab)) and **Keybindings**, last ([The Keybindings tab](#the-keybindings-tab)): **Master controls** (enable, visibility, scale, opacity, lock, debug console, minimap button, test mode, and the reset buttons), **Notifications** (the join flow: when it fires, which lines the chat summary prints, whether the group info popup opens by itself and its size, plus the Test notification button) and **Window** (the window fade, LibKa0s#98, and Tool window scale, LibKa0s#167), then **Skin** (the skin this addon wears, its Scope, its font and texture overrides, and the copy to other Ka0s addons). |
| **Profiles** | AceDBOptions' profile controls: choose, create, copy, reset and delete a profile, and pick a per-character, per-class, per-realm or per-faction one. No schema rows and no tabs ([profiles.md](./profiles.md)) |

## The tab strip

The page is **tabbed** (`options-ui-§13`). `LibKa0s-Options-1.0`'s `RenderTabbedSchema` partitions the page's rows by `group`, **in declaration order**, and draws one tab per distinct group — so the order of the `add{}` calls in `settings/Schema.lua` *is* the strip, and a group's rows must stay contiguous. There is no second field naming a tab; the group heading and the tab are the same string, which is why the tabbed renderer suppresses the headings the scrolling one drew.

| # | Tab | Rows | Subgroups | What it is for |
|---|---|---|---|---|
| 1 | **Master controls** | 8 | — | options-ui-§15's canonical block, composed rather than written: enable, general visibility, master scale, master alpha, lock frame, debug console, minimap button, test mode — closed by the **Reset position | Reset all settings** button pair (`afterGroup`). It is the **first** tab, and the name is the literal options-ui-§15 mandates. |
| 2 | **Notifications** | 13 | `Chat summary`, `Popup window` | The whole join flow on one tab (item 020): when it fires (*Notification delay (seconds)*, which holds back both the chat summary and the popup, and so leads the tab unheaded as its one governing row, options-ui-§7 U-05b(c)), what the chat summary says (the **Print to chat** master and the eight lines it can contain, in print order), and whether and how big the group info popup opens. Closed by the **Test notification** button (`afterGroup`). |
| 3 | **Window** | 4 | — | The window fade (LibKa0s#98, standard v2.133.0): the library's rows (`Helpers.FadeRows{ base = "window", toolScale = { windows, masterScale } }`, OptionsWindowTab minor 2), spliced by `settings/Panel.lua` before the first `Appearance` row, so the tab sits after the addon's own tabs and before Skin. *Fade windows and displays* (on), *Fade-in duration (s)* and *Fade-out duration (s)* (0.2 s each, 0 to 1 in 0.05 steps, 0 = no fade), the two sliders disabled while the fade is off, then *Tool window scale* (1, 0.5 to 2 in 0.05 steps, LibKa0s#167), the size of the library's own windows. The library reads them live through `W.RegisterFade` (`core/WhatGroup.lua`'s `OnInitialize`). The rows keep the library's words as `desc`, never restamped (XC-04). The group info popup parents the secure teleport button, so it fades in only and closes at once; the fade-out applies to the library's windows (the debug console and its copy window). |
| 4 | **Skin** (key `Appearance`) | 8 (`skipRender`) | — | The library's skin tab (skinning-§3), a host tab keyed by the `Appearance` group the eight `skin.*` rows carry, so it takes that group's place, after Window: see [The Skin tab](#the-skin-tab). The rows are `skipRender`, so the library's grids draw them rather than the schema renderer. |
| 5 | **Keybindings** | — | — | The library's key editor (options-ui-§20), a host tab rather than a schema group: see [The Keybindings tab](#the-keybindings-tab). Always last. |

Notifications mixes control kinds and therefore carries **subsection headings** (options-ui-§7): a slider that says *when* above the checkboxes that say *what*, then the popup window's toggle above its two size sliders. The headings are declared by the rows (`subgroup`), never drawn by the builder, and a `subgroup` never repeats its own tab's name.

There is **no page banner** (`options-ui-§14`) and there cannot be one: WhatGroup has no per-window settings and no active-window state, so there is no instance for a banner to name. `db.global.windows` stores the popup's *position*, which is geometry, not a setting. It is `architecture-§5` named non-setting state: only a drag determines it, it has one owner (`NS.Windows`), and [ARCHITECTURE.md → Settings Schema](./ARCHITECTURE.md#settings-schema) names both of its writers, so it carries no register row.

`section` is not `group`. `section` is `/wg list`'s grouping key and it did not change when the page was retabbed — `notify.delay` is edited on **Notifications** and still lists under `[notify]`, because a row's tab is where it is *edited* and its path is where it is *stored*. The composed Master controls rows are stamped `section = "general"` in `settings/Panel.lua`, because the composer has no way to know a host's `/wg list` key.

## Current schema rows

Order matches panel render order — `add{}` calls in source order, which is also tab order. Layout column shows whether a row pairs (default) or stands alone (`solo`).

Rows on the **Master controls** tab are emitted by `Helpers.MasterControls` and carry no `add{}` call anywhere in this repo; `tests/test_settings.lua` asserts that `settings/Schema.lua` declares none of their paths by hand.

| Tab | Section | Path | Type | Default | Layout | Purpose |
|---|---|---|---|---|---|---|
| Master controls | general | `enabled` | bool | true | startsLine, (paired) | **Master switch**, labeled *Enable WhatGroup*. When false, `OnApplyToGroup` short-circuits — no capture, no notification, no popup. `/wg test notify`, test mode and `/wg show` bypass this gate. Its off-flip `onChange` wipes any in-flight capture. |
| Master controls | general | `visibility` | string | `"always"` | (paired) | *General visibility* — `always` / `inCombat` / `outOfCombat` / `never`. Gates every path the popup takes to the screen, in `WhatGroup:ShowFrame()`. `never` refuses before the frame is built; the combat-dependent values gate the `Show` only, or `Only in combat` would deadlock against the taint-driven lazy build. The two combat-dependent values are also re-asked on `PLAYER_REGEN_DISABLED` / `PLAYER_REGEN_ENABLED`, so the gate follows a transition taken while the popup is already open — this row's `onChange` is not its only driver. |
| Master controls | general | `scale` | number | 1 | startsLine, (paired) | *Master scale* (0.5–2, step 0.05). `WhatGroup:ApplyFrameScale()`, **refused in combat** — scaling the parent moves the secure teleport button. |
| Master controls | general | `alpha` | number | 1 | (paired) | *Master opacity* (the stored leaf is still `alpha`; 0–1, step 0.05, rendered as a percentage). `WhatGroup:ApplyFrameAlpha()`, **not** refused in combat: opacity moves nothing. |
| Master controls | general | `locked` | bool | false | startsLine, (paired) | *Lock frame*. Read at drag time by the title bar's `OnMouseDown`, so it takes effect on the next mouse-down with nothing to apply. Its `onChange` (stamped in `settings/Panel.lua`, AF-HDR-WG) repaints the popup's header lock mark; `/wg lock` and `/wg unlock` are its verbs. |
| Master controls | general | `state.debugConsole` | bool | false | (paired) | *Debug console*, `sessionOnly`. Shows/hides the console **window**; never `db.profile`, never the logging flag (WG-12). |
| Master controls | general | `global.minimap.shown` | bool | true (the ROW's sense: *shown*) | startsLine, (paired) | *Minimap button*, composed from `minimapPath` (compose minor 7). The one **global** row, stored at `db.global.minimap.hide` — see [The minimap button row](#the-minimap-button-row) below. |
| Master controls | general | `state.testMode` | bool | false | (paired) | *Test mode*, `sessionOnly`, composed from `testModePath`; its tooltip is the composer's, followed by the host's `notes.testMode` sentence (`settings/Panel.lua`). `/wg test` drives the same row (bare toggles, `on\|off` sets). Ticked, the popup shows sample group info (`WhatGroup:SampleInfo()`) from a record of its own, never `pendingInfo`, whatever `frame.autoShow` and `visibility` say; `locked` still applies to dragging. Refused in combat: a click on the box is refused by the library's combat lock (its one gray `COMBAT_LOCKED_NOTICE` line; the row's set never runs), and `/wg test` by the host's own `startTestMode` guard (one gray line, `cannot start test mode during combat`). Ends on untick, on Close / ESC, on an explicit show (`/wg show`, `/wg test notify`, the chat link), on *Reset all settings* (the composed row's own `default = false`, OptionsComposeMaster minor 2), and at `PLAYER_REGEN_DISABLED` with `Test mode off — combat started`. The join popup does not end it: that capture waits. Never `db.profile`. |
| Notifications | notify | `notify.delay` | number | 0 | unheaded (U-05b(c)), solo | *Notification delay (seconds)*: seconds (0–10, step 0.5) between joining and notifying **and** showing the popup. Default 0 = immediately; raise it to let the zone-in settle. Not one of options-ui-§15's canonical rows, so it heads the join-flow tab, above both things it delays, with no heading of its own: a shared input that governs every subsection below it leads unheaded (options-ui-§7 U-05b(c), standard v2.129.0). Until the LibKa0s v1.130.0 re-vendor it sat under a one-row *Timing* subsection, kept against U-05c's merge SHOULD (settings rework 2026-12-09, C3) and filed as the gap (G-08) the standard closed with this shape. |
| Notifications | notify | `notify.enabled` | bool | true | subgroup `Chat summary`, solo | *Print to chat*: print the chat summary on group join. The master for the eight rows under it, and the one tooltip that states the chat-only rule. |
| Notifications | notify | `notify.showGroup` | bool | true | subgroup `Chat summary`, (paired), `disabledIf` Print to chat off | *Group*: include the Group line, the listing's title, in the chat summary. The first toggle because the summary prints it first. Until D-1 of `docs/settings/2026-12-30/` the line always printed. |
| Notifications | notify | `notify.showInstance` | bool | true | subgroup `Chat summary`, (paired), `disabledIf` Print to chat off | Include the Instance line in the chat summary. |
| Notifications | notify | `notify.showType` | bool | true | subgroup `Chat summary`, (paired), `disabledIf` Print to chat off | Include the Type line in the chat summary. |
| Notifications | notify | `notify.showLeader` | bool | true | subgroup `Chat summary`, (paired), `disabledIf` Print to chat off | Include the Leader line in the chat summary. |
| Notifications | notify | `notify.showRole` | bool | true | subgroup `Chat summary`, (paired), `disabledIf` Print to chat off | Include the Role line (WhatGroup#1): the role the leader assigned, else the application's, else the roles offered; skipped when none is known. The popup's Role row is always drawn. |
| Notifications | notify | `notify.showPlaystyle` | bool | true | subgroup `Chat summary`, (paired), `disabledIf` Print to chat off | Include the Playstyle line in the chat summary. |
| Notifications | notify | `notify.showTeleport` | bool | true | subgroup `Chat summary`, (paired), `disabledIf` Print to chat off | Include a Teleport line; skipped silently when `WhatGroup:GetTeleportSpell` returns nil. |
| Notifications | notify | `notify.showClickLink` | bool | true | subgroup `Chat summary`, (paired), `disabledIf` Print to chat off | Include the green "[Click here to view details]" chat link. Last because the summary prints it last: an affordance, not an info line. |
| Notifications | frame | `frame.autoShow` | bool | true | subgroup `Popup window`, solo | *Open on join*: auto-open the popup on group join. With this off, `/wg show` still opens it, and so does the chat summary's link when that is printed. |
| Notifications | frame | `frame.width` | number | 420 | subgroup `Popup window`, (paired) | Popup width in pixels (320–700, step 10). Was `FRAME_WIDTH`, a file-local in `modules/Frame.lua`; the default is the number it replaced. The tooltip points at Test mode to see the popup while sizing it, then ends `Multiplied by Master scale on General > Master controls.` (options-ui-§21), because the popup is drawn at width × *Master scale*. |
| Notifications | frame | `frame.height` | number | 280 | subgroup `Popup window`, (paired) | Popup height in pixels (200–520, step 10). Was `FRAME_HEIGHT` (260); 280 since the Role row added one 18px row, rounded up to the step. Its tooltip ends as *Width (px)*'s does. |
| Window | window | `window.fade` | bool | true | library row | *Fade windows and displays* (LibKa0s#98): the popup and the library's windows fade in on show (and the library's out on hide). Off, everything shows and hides at once. The library's row, words and all. |
| Window | window | `window.fadeIn` | number | 0.2 | library row, `disabledIf` the fade off | *Fade-in duration (s)*: 0–1, step 0.05; 0 shows at once. Read at every show. |
| Window | window | `window.fadeOut` | number | 0.2 | library row, `disabledIf` the fade off | *Fade-out duration (s)*: 0–1, step 0.05; 0 hides at once. The popup never fades out (protected: the fader's secure rule), so it applies to the debug console and its copy window. |
| Window | window | `window.toolScale` | number | 1 | library row | *Tool window scale* (LibKa0s#167): 0.5–2, step 0.05. The size of the debug console, its copy window and the skin picker, separate from *Master scale*, which sizes the popup. A change resizes the open ones at once, each around its own center (the library's own `onChange`). Its tooltip is the library's, composed from the windows `settings/Panel.lua`'s `TOOL_SCALE` names (LibKa0s#179): "Scales this addon's debug console, copy and skin picker windows. Separate from Master scale." |
| Skin (key `Appearance`) | skin | `skin.source` | string | `"ka0s"` | `skipRender` | *Skin source*: `ka0s` (a Ka0s skin) or `eui` (EllesmereUI). Drawn by the library's Skin tab ([The Skin tab](#the-skin-tab)); `onChange` applies the source half only. |
| Skin (key `Appearance`) | skin | `skin.skin` | string | `NS.DEFAULT_SKIN` (`"ka0s"` on Retail) | `skipRender` | *Skin*: one of the registered skins (`NS.SKIN_OPTIONS`); `ka0s` is Ka0s Default. The default is `Skin:DefaultSkin()`, read once at file load (skinning-§2). `/wg set` refuses an unknown key; `onChange` applies the skin half only, live. |
| Skin (key `Appearance`) | skin | `skin.ignorePanel` | bool | true | `skipRender` | *Ignore settings panel*: this addon's settings pages keep the client's look; the popup and the console still wear the skin. `Skin:SetIgnore`, live. |
| Skin (key `Appearance`) | skin | `skin.ignoreFonts` | bool | false | `skipRender` | *Ignore fonts*: every string keeps the game's face and size; the skin still colors it. `Skin:SetIgnore`, live. |
| Skin (key `Appearance`) | skin | `skin.font` | string | `""` | `skipRender` | *Font*: an LSM font key over the skin's own; `""` keeps the skin's. Free text, because a media pack may register keys after load. `Skin:SetOverride`, live. |
| Skin (key `Appearance`) | skin | `skin.texture` | string | `""` | `skipRender` | *Texture*: an LSM statusbar key over the skin's own; `""` keeps the skin's. The popup draws no bars. `Skin:SetOverride`, live. |
| Skin (key `Appearance`) | skin | `skin.outline` | string | `"hud"` | `skipRender` | *Font outline* (LibKa0s v1.82.0, ruling D-06): `all` text, `hud` text only, or `off`. The popup and the console are window text, so `hud` takes their outline. `/wg set` refuses another mode; `Skin:SetOutline`, live. |
| Skin (key `Appearance`) | skin | `skin.pickerSeen` | bool | false | `skipRender` | The first-run skin picker was closed on this profile (owner ruling O3). Drawn by nothing; written only by the player's close of the picker; a reset puts it back to false, so the picker shows again. |

The popup dialog always renders every field; the `notify.show*` rows gate **chat output only**. See [scope.md](./scope.md#resolved-decisions) for why.

Every tooltip on the **Notifications** tab states its row's default as `Default: <value>.` (options-ui-§32), before any closing tail. The library adds that sentence only to the rows it composes, so `settings/Schema.lua` writes it for these.

Each of the eight `notify.show*` tooltips ends `Needs Print to chat.` (options-ui-§21, dependent rows). *Print to chat* sits on the same tab, so the tail carries no location.

The eight are also **dimmed while *Print to chat* is off** (options-ui-§22): each carries `disabledIf = printToChatOff`, one shared predicate in `settings/Schema.lua` that reads `notify.enabled` through `Helpers.Get` on every refresh, because `core/WhatGroup.lua` returns before it reads any `notify.show*` value when the master is off. It is a predicate, not the bare path, which would dim the rows while the master is *on*. A dimmed row keeps its tooltip and its stored value; ticking *Print to chat* (or `/wg set notify.enabled on`) brings the eight back. *Print to chat* itself and the three *Popup window* rows carry no `disabledIf`.

`frame.width` / `frame.height` are **clamped on read**, in `modules/Frame.lua`, not on write: the slider cannot produce an illegal value but SavedVariables and `/wg set frame.width 4000` both can, and a popup wider than the monitor reads as the setting being broken rather than as the value being refused. `WhatGroup:ApplyFrameSize()` is the one seam that resizes a live popup; it **refuses in combat** (the popup parents a `SecureActionButtonTemplate` button anchored off the frame's own edges) and every `ShowFrame` re-applies, so a change taken in combat lands on the next open. `scale` reads and clamps the same way, through `WhatGroup:ApplyFrameScale()`, and refuses in combat for the same reason; `alpha` does not, because opacity moves nothing.

**Reset position** (`WhatGroup:ResetFramePosition()`) does two things, and either alone is a reset the next login undoes: it drops `db.global.windows.popup` (WG-26) *and* re-anchors the live frame to the shipped `CENTER` point. The re-anchor is combat-guarded; dropping the stored point is not. It is one of the two named writers of `db.global.windows`. The other is `NS.Windows.Save` on drag-stop. A reset puts back the shipped anchor and chooses no position, so this button does not make the position a setting.

Rendered panel layout:

```
[ Master controls ] [ Notifications ] [ Window ] [ Skin ] [ Keybindings ]   <- the tab strip, in the chrome band

--- Master controls ---                      composed; options-ui-§15's canonical order
[Enable WhatGroup]    | [General visibility]
[Master scale]        | [Master opacity]
[Lock frame]          | [Debug console]
[Minimap button]      | [Test mode]          the minimap row opens the line; test mode pairs beside it
  <Reset position | Reset all settings>      afterGroup["Master controls"] = the composer's tail

--- Notifications ---
[Notification delay (seconds)]               unheaded: the governing row (options-ui-§7 U-05b(c))
-- Chat summary --
[Print to chat]                              the master: the eight below gray out while it is off
[Group]               | [Instance]
[Type]                | [Leader]
[Role]                | [Playstyle]
[Teleport spell]      | [Details link]
-- Popup window --
[Open on join]
[Width (px)]          | [Height (px)]
  <Test notification button (160 px, left-aligned, afterGroup["Notifications"])>

--- Window ---                               the library's rows (Helpers.FadeRows), spliced before Skin
[Fade windows and displays]
[Fade-in duration (s)]                       grayed while the fade is off
[Fade-out duration (s)]                      grayed while the fade is off
[Tool window scale]

--- Skin ---                                 the library's host tab (skinning-§3), key Appearance
-- Skin source --  -- Look --  -- Font and texture --  -- Scope --  <Copy to every Ka0s addon…>

--- Keybindings ---                          the library's host tab (options-ui-§20), last
```

The `Show ` prefix the six chat rows carried is gone: under a heading called **Chat summary**, six labels beginning "Show" spend their first word saying what the heading already said. The **paths** are untouched — `notify.showInstance` is still `notify.showInstance` for `/wg set` and for every saved profile.

## The minimap button row

The launcher's visibility (`launcher-§3`) is a Master controls row like the other seven, and is the
only row in this addon whose storage is neither `db.profile` nor a session flag. Four things about
it are deliberate and none is local taste:

**It is stored at `db.global.minimap.hide` — LibDBIcon's OWN table, in the GLOBAL store.** The
library is handed that same table at `Register` (`core/LauncherSetup.lua`), reads `hide` from it
whenever it places the button, and writes `minimapPos` itself when the player drags it. `hide` is
written only through this row's seam (it writes the key, then `NS.Launcher:SetShown` writes the same
value); the button's right-click options menu (Launcher minor 4) never touches it. A second key beside it — `minimap.show`, `showMinimapIcon` — would be a copy of the one
state the library reads, and the day the two disagree the button and the checkbox disagree (anti-pattern #81). The
scope is global because a minimap button belongs to the **installation**, not to a profile: a
profile switch must not move the player's buttons, and profile-scoped the row would ride every
profile copy besides.

**A button the player hid survives every reset, and that is a property of the row rather than of
where it is stored.** `launcher-§3` used to derive it — *Reset all settings* is a profile reset, the
table is global, therefore it is safe — and the standard dropped that argument in **v2.54.0**. The
premise is not universal (an addon with no `profile` section resets its global store wholesale), and
it only ever spoke about that one control, leaving a page-scoped **Defaults** button that walks every
Master-controls row carrying a `default` free to un-hide the button. The rule now says what kind of
setting this is: a per-installation display preference, the same class of thing as the **angle**
LibDBIcon keeps beside it in this very table, which must survive both resets.

**This addon needs no exemption, and that is a claim about this code rather than a restatement of the
rule.** Neither reached shape is WhatGroup's:

- *Reset all settings* is `Helpers.RestoreAllDefaults` (`settings/Schema.lua`) — `db:ResetProfile()`,
  which AceDB confines to the active profile, plus a sweep **narrowed to `sessionOnly` rows**. This
  row is neither a profile row nor `sessionOnly`, so neither half addresses it, and WhatGroup has a
  real profile, so the no-profile shape does not arise.
- General's **Defaults** button is *not* the library's row-walking `RestoreDefaults`:
  `settings/Panel.lua` parks `ctx.panel.defaultsOnClick` on the `WHATGROUP_RESET_ALL` popup, and both
  the library's header button and Blizzard's own footer control resolve through that one field. The
  button therefore **is** *Reset all settings*. So are the composed *Reset all settings* button and
  `/wg resetall`: one body, three surfaces.

`tests/test_launcher.lua` runs all three surfaces for real and asserts both that a profile row came
back **and** that the stored `hide` did not move. The latent hazard worth naming rather than
discovering: the library's `O.RestoreDefaults(pageKey, ctx)` walks `rowsForPage`, which here returns
the **whole** schema, and it has **no veto seam** at all — wiring the page button to it would un-hide
the button, and one of those cases is what would say so.

**The row's sense is SHOWN and the stored key says HIDDEN, so its get/set invert.** That inversion is
the host's, not the library's, and it lives at the single write seam (`options-ui-§1`) rather than at
a call site. **The path reads in the row's sense too** (launcher-§3, standard v2.65.0): the row is
declared at `global.minimap.shown`, which is also its CLI name, so `/wg get global.minimap.shown`
answers `true` while the button is visible. Nothing is written or declared at `shown` — it names the
row, and the store stays `db.global.minimap.hide`, so an existing `hide = true` reads as
`shown = false` with no migration. The old `global.minimap.hide` path is not an alias and answers
`Setting not found` like any path no row declares. At the write seam, the row carries its own `get` / `set` from `settings/Schema.lua`'s `GLOBAL` table,
the way `SESSION` supplies `state.debugConsole`'s and `state.testMode`'s. Because every surface — the
checkbox, `/wg get`, `/wg set`, `/wg reset`, `Reset all settings` — funnels through the schema runtime's `Get` /
`Set`, a routing decision made once there is one the other surfaces cannot get wrong.

**The `set` also calls `NS.Launcher:SetShown`**, so the button follows the checkbox immediately
rather than at the next reload. The seam writes `hide` itself first and only then asks the launcher
to act, which is what keeps the player's choice stored on an install with no LibDBIcon at all.

The default — `minimap = { hide = false }` — is declared in `Settings.BuildDefaults` beside
`schemaVersion` and `windows`, not in `defaults/Profile.lua` (`NS.C` is the *profile* defaults table)
and not through the row's own `default`, which `BuildDefaults` deliberately skips for a global row:
threading it through the profile walk would write a `profile.global.minimap.shown` branch nothing
reads. That declared default is what materializes the table `architecture-§5` requires to exist
before LibDBIcon writes into it.

The **broker object has no row of its own**, deliberately (`launcher-§1`): a broker display shows
what it chooses to show and already offers the player a per-plugin toggle, so an addon hiding itself
from a display would be solving the display's problem in a second settings row the player has to
find first.

**The button's hover tooltip reads the panel, never a copy of it** (`launcher-§1`,
`LibKa0s-Launcher-1.0` minor 3). The library draws it in every state, disabled included:
`Enabled` answers from the *Enable WhatGroup* row's latch, `Locked` from the *Lock frame* row's
profile `locked`, and `Test mode` from the *Test mode* row's session `state.testMode`, each asked on
every hover, so ticking a row here changes the next hover. The two click hints are fixed since
Launcher minor 4: `Left-click: Open settings` and `Right-click: Options menu`, in either state.

**The button's right-click menu toggles through the same rows** (`launcher-§2`, standard v2.67.0,
`LibKa0s-Launcher-1.0` minor 4). Left-click opens this panel. Right-click opens the client's context
menu with four checkboxes, each ticked from the row it mirrors and each running the body its verb
runs, so the row, the verb and the menu entry write one value through one seam:

| Menu entry | Mirrors | Toggles through | Grayed while disabled |
|---|---|---|---|
| Enabled | *Enable WhatGroup* (`enabled`, via the latch) | `WhatGroup:SlashEnabled` — the `/wg enable` / `/wg disable` body | no |
| Locked | *Lock frame* (`locked`) | `WhatGroup:SlashToggleLock` — `/wg set locked toggle`, the seam `/wg lock` / `/wg unlock` and the popup's header lock mark share | yes |
| Test mode | *Test mode* (`state.testMode`) | `WhatGroup:SlashToggleTestMode` — bare `/wg test` | yes |
| Show window | the group popup, on screen | `WhatGroup:ToggleFrame` — the Close button's and ESC's seam | yes |

A grayed entry reads `<entry> (enable the addon first)` and calls nothing. Below the four
checkboxes the library adds two plain entries: **Open settings** (`WhatGroup:OpenSettings`, never
grayed) and **Open skin selector** (the descriptor's `openSkinPicker`, `NS.RunSkinVerb`, the
`/wg skin` body; grayed while disabled).

**The Show window key binding sits beside the Show window entry** (`launcher-§6`). `Bindings.xml`
carries one `CLICK WhatGroupTogglePopup:LeftButton` line in the addon's own category,
`BINDING_HEADER_WHATGROUP`, with no `header` and no default key, so it is listed in Options →
Keybindings → **Ka0s WhatGroup** as **Toggle group popup**, and on General → **Keybindings** in
this addon's settings ([The Keybindings tab](#the-keybindings-tab)). It clicks a plain hidden button
`modules/FrameBinding.lua` creates at load, whose `OnClick` runs the same `WhatGroup:ToggleFrame`. A key
cannot be grayed, so while the addon is stood down the press asks `NS.StandDownRefusal` first and
prints one line instead: the disabled line (naming `/wg enable`) under the `disabled` hold, or
`Not available during a performance capture.` under the `perf` hold alone. It toggles nothing and
writes nothing.

## The Skin tab

The General page's fourth tab, after Window and before Keybindings (skinning-§3). It is the
library's: `settings/Panel.lua` passes
`Helpers.AppearanceTab({ owner = addonName, get = NS.SkinChoice, set = NS.WriteSkinChoice })` in
`RenderTabbedSchema`'s `opts.tabs`, and `LibKa0s-Options-1.0` (`OptionsAppearance.lua`, LibKa0s
v1.83.0) draws it. Its key is `Appearance`, the group the eight `skin.*` rows carry, so it takes that
group's place in the strip; its label is **Skin**. Nothing in it is this addon's own code:

- **Skin source**: *Ka0s skins* or *EllesmereUI*, the second disabled with the failing condition
  listed unless EllesmereUI is loaded and can skin this addon. Ka0s to EllesmereUI applies live;
  EllesmereUI back to Ka0s asks for a reload.
- **Look**: the nine Ka0s skins, three to a line, each with its swatches; Ka0s Default first.
- **Font and texture**: two LibSharedMedia pickers over the skin's own, the library's `Ka0sMedia_*`
  rows, each entry drawn in its own face or with its bar (*Skin's default (…)* in a new profile, the
  skin's face or texture in the brackets). WhatGroup draws no bars, so a texture override changes
  nothing visible here. Under them, **Reset font** and **Reset texture**, and the **Font outline**
  (*All text*, *HUD text only* in a new profile, *Off*; `skin.outline`). A skin pick that changes the look resets both overrides
  (LibKa0s v1.82.0).
- **Scope**: **Ignore settings panel** (on in a new profile: these settings pages stay the client's,
  while the popup and the debug console still wear the skin) and **Ignore fonts** (every string keeps
  the game's face and size, the popup's strings and the debug console's title-bar labels included; the skin
  still colors it).
- **Copy to every Ka0s addon…** (under its own heading, *Other Ka0s addons*): gives every other
  loaded skin owner this addon's source, skin, Scope, font, texture and font outline after a confirmation; disabled, with a line saying so, while WhatGroup is
  the only one loaded.

Every pick goes through `NS.WriteSkinChoice`, which writes each half through `Helpers.Set`, so it
logs, validates and fires its row's `onChange` like any other setting; each row's `onChange` applies
only its own half (`core/SkinSetup.lua` says why). The same rows answer `/wg get|set skin.*`
(`/wg set skin.skin obsidian` repaints live) and *Reset all settings* returns them to Ka0s Default.
The first-run skin picker's gear opens this tab (`page = "general"`, `tab = "Appearance"`), and the
picker carries the tab's Font, Texture, Font outline and Scope rows itself (LibKa0s v1.83.0), which
preview until Apply ([skins.md](./skins.md)).

**What the tab skins when the Scope lets it.** With **Ignore settings panel** off, the library paints
the settings chrome for this owner, and the addon paints the two AceGUI acquisitions the library
does not make itself: the **Test notification** button (`Helpers.InlineButton`, through
`NS.SkinPaintAce` right after `AceGUI:Create`) and the Profiles page's AceConfigDialog tree
(`settings/Profiles.lua`, through `NS.SkinPaintAceTree` after every `Open`, because each `Open`
releases and re-acquires the widgets). The library chains its restore onto each widget's release,
so the widgets go back to AceGUI's shared pool stock; the addon sets no `OnRelease` of its own.

**Degraded install.** Without the library the stub's `AppearanceTab` answers nil and the strip has no
such tab; the `skin.*` rows still exist, and the popup draws the pre-skin colors.

`tests/test_skinsetup.lua` pins the tab's place in the strip and the rows; `tests/test_skin_tools.lua`
pins the two AceGUI paints and the Scope's default leaving the button stock.

## The Keybindings tab

The General page's **last** tab, labeled exactly **Keybindings** (`options-ui-§20`). It is a host
tab, not a schema group: `settings/Panel.lua` passes
`Helpers.KeybindingsTab({ bindings = NS.BINDINGS })` in `RenderTabbedSchema`'s `opts.tabs` with no
`before`, so `LibKa0s-Options-1.0` (`OptionsKeybinds.lua`, LibKa0s v1.77.0) puts it after every
schema tab and draws it. Nothing in it is this addon's own code:

- **One row per `NS.BINDINGS` entry** (`modules/FrameBinding.lua`), which is `Bindings.xml` order. WhatGroup
  has one: **Toggle group popup**, the `GetBindingName` text, so the row and Options → Keybindings
  cannot disagree. One key button and a Clear button (`OptionsKeybinds` minor 4), with the tooltip
  *Shows or hides the group popup.* The button binds the first key and shows it; when the game's
  Options → Keybindings page holds a second key for the action, the button reads `<key> +1` and its
  tooltip names every key and says the others were set on that page. Clear removes every key.
- **The client's store, both ways.** A key set here is `SetBinding` then
  `SaveBindings(GetCurrentBindingSet())`, so it lands in the account or character set the player has
  in force and shows on Options → Keybindings; a key set there shows here after `UPDATE_BINDINGS`.
  The tab offers no account/character switch of its own: the line under the rows names where the
  client keeps it.
- **Resets never reach a key.** A key is not a setting this addon stores, so the page's Defaults,
  *Reset all settings* and `/wg reset` leave it alone, and the library's intro line says so.
- **Combat.** No key is bound, cleared or saved in combat; the outcome line reads *Key bindings can be
  changed after combat.*
- **Degraded install.** Without the library the stub's `KeybindingsTab` answers nil and the strip has
  no such tab; the binding still works from Options → Keybindings.

`tests/test_keybinds.lua` pins the host's half: `Bindings.xml` through `Kit.assertBindingsXml`,
`NS.BINDINGS` and its labels, the strip ending in Keybindings, the rows (one key button and Clear
each), a key bound through `Kit.keybindThroughTab` reaching `GetBindingKey`, a `SetBinding` showing
after `UPDATE_BINDINGS`, a second key reading `<key> +1` on the button, and the combat refusal. Capture, conflicts and the sync debounce are the library's cases (testing-§8).

## Adding a setting

One row to `Schema`. The UI, CLI, defaults, and reset surfaces all follow automatically. See [common-tasks.md](./common-tasks.md#add-a-setting) for the recipe. A row that belongs to the **Master controls** block is the exception: that block is options-ui-§15's canonical set and is not extended by hand — a new master control is a change to `LibKa0s`'s composer, not to this addon.

## Fixed by design

What the player can see, or the addon decides, that has no setting on purpose (options-ui-§27). A row whose *Re-open when* has
happened goes back to the owner in the next settings review. Typed colors the test kit already allows are not repeated here.

| Element | Where | Fixed value | Why | Re-open when | Ruled |
|---|---|---|---|---|---|
| Which rows the popup shows | `modules/Frame.lua` (PopulateFields) | all seven | The popup is the full record of what was captured. With rows hidden, a missing one could not be told from a failed capture (`docs/scope.md`) | a player asks for a shorter popup, or the popup gains a row | 2026-12-31, `settings/2026-12-30` |
| Spacing inside the popup, the teleport button's size and the *Close* button's | `modules/FrameLayout.lua` | 72 px labels, 18 px between rows, 24 px button, 90 by 24 px *Close* | Geometry inside the window. *Master scale* resizes all of it together | a translation needs a wider label column, or the popup gains a second column | 2026-12-31, `settings/2026-12-30` |
| How the teleport shows it is not ready: the grayed button, and the countdown text once a second | `modules/Frame.lua` (ConfigureTeleportButton, applyTeleportNote) | gray at 50% opacity, 1 second | It says whether a click will cast. A setting could make a dead button look live, and the text shows no finer unit than a second | the game draws its own state on spell buttons, or the text shows tenths | 2026-12-31, `settings/2026-12-30` |
| Popup layer | `core/Constants.lua` (`LAYERS`) | Dialog | The popup has to show over the settings page while it is being sized (`docs/ARCHITECTURE.md`, the frame-layering rows) | the popup is no longer previewed from Settings, or a player reports it covering a window they need | 2026-12-31, `settings/2026-12-30` |
| Popup closes at once, with no fade | `modules/Frame.lua` (the fader's `secure`) | no fade out | Client limit: it holds the secure teleport button, which would stay clickable while fading | the teleport button leaves the popup, or the client lifts the limit | 2026-12-31, `settings/2026-12-30` |
| Chat headline | `core/WhatGroup.lua` (ShowNotification) | *You have joined a group!* | It says what the lines under it are. *Print to chat* turns off the whole summary | the summary becomes a single line | 2026-12-31, `settings/2026-12-30` |
| Chat summary colors | `core/WhatGroup.lua` (`GOLD`, the link) | gold labels, green link | Chat is not a skinned surface, and the green marks the one part that can be clicked | chat lines become a skinned surface | 2026-12-31, `settings/2026-12-30` |
| How long the popup stays up | `modules/Frame.lua` (dismissPopup) | until you close it | It carries the teleport, and a timer that ran out in combat could not really hide it: the game refuses that | a player asks for the popup to close by itself | 2026-12-31, `settings/2026-12-30` |
| Which joins are reported | `core/WhatGroup.lua` (_TryFireJoinNotify) | every group joined through the Premade Group Finder | Only a listing has details to show, and each one was chosen by the player | a player asks to leave out a kind of group | 2026-12-31, `settings/2026-12-30` |
| How long the details are kept | `core/WhatGroup.lua` (WipeCapture) | until you leave the group or reload | They describe the group you are in; kept longer they would describe the wrong one (`docs/scope.md`) | the addon gains a history of groups | 2026-12-31, `settings/2026-12-30` |
| Chat window the summary prints to | `core/CoreSetup.lua` (the shared printer) | the default chat window | Every Ka0s addon prints through one shared printer, so its lines are in one place | the shared printer can target another window | 2026-12-31, `settings/2026-12-30` |
| A popup asked for in combat | `modules/Frame.lua` (ShowFrame) | opens when combat ends | Client limit: a window with a secure button cannot be shown in combat | the client lifts the limit | 2026-12-31, `settings/2026-12-30` |
| Skin picker at login | `core/SkinSetup.lua` (ScheduleSkinPicker) | 2 seconds in | It appears at most once per profile, so by the time a player could set the delay it has gone | the picker is shown again on later logins | 2026-12-31, `settings/2026-12-30` |
| Which sample test mode shows | `modules/Frame.lua` (HoldTestSample) | the full sample; `/wg test sparse`, `/wg test long` and `/wg test raid` for the others | The others are for checking the layout and mean nothing to a player's setup | a player asks to place the popup with another sample | 2026-12-31, `settings/2026-12-30` |
