# Testing — Ka0s WhatGroup

How WhatGroup is verified. Design overview + invariants: [ARCHITECTURE.md](./ARCHITECTURE.md).
Root stub: [../CLAUDE.md](../CLAUDE.md).

WhatGroup is validated on four levels — a headless harness, lint, a **vendor
gate** over the two folders it copies from `../LibKa0s`, and an in-game
smoke-test suite. The first three, with the seed tool's offline tests, are the **commit gate**; the
fourth is manual.

## The green gate

All of these MUST be green before every commit (testing-§4; the root `CLAUDE.md` gate line):

```sh
lua tests/run.lua      # headless suites: PASS/FAIL per case, non-zero exit on any failure
lua tests/run.lua --jobs auto  # sharded: every suite stands on its own (Retail)
~/.claude/dev-copilot/bin/ka0s-bounded luacheck .  # must report 0 warnings / 0 errors (config in .luacheckrc)
python3 -m unittest discover -s tools/seeds -p 'test_*.py'  # the seed tool's offline cases; no network
```

The seed-validation contract ([validate-seeds.md](./validate-seeds.md) → *Gate*) lists the same
three, without the sharded run.

### The harness is the shared kit

The registry, the assertions, the runner, the `--list` renderer, the sandboxed
source loader and the universal half of the WoW mock are **not this addon's
code**. They are `../LibKa0s`'s `testkit/`, vendored whole to `tests/_kit/`
(testing-§1), and **`tests/_kit/` MUST NOT be edited here** — a kit problem is a
finding to fix upstream and re-vendor, and a local patch is a fork the next
re-vendor silently reverts.

What stays this addon's is what is genuinely per-addon:

| File | Holds |
|------|-------|
| `tests/run.lua` | the three lifecycle factories (`newAddon` / `bootAddon` / `enableAddon`), the `Kit.expose` table, and the ordered suite list |
| `tests/loader.lua` | the **isolated-instance** factory: one fresh mock environment and one fresh `NS` per call, over the kit's `Loader.makeEnv` and `Loader.tocFiles` |
| `tests/wow_mock.lua` | a thin **extender** over `mock_base`, never a replacement |
| `tests/test_*.lua` | the suites |
| `tests/frame_fixture.lua` | the popup helpers `test_frame`, `test_frame_visibility` and `test_frame_fade` use: a pending capture, the popup and its Close button, the drag handle, the ESC proxy and a simulated Escape. Not a suite; each of the three `dofile`s it |
| `tests/panel_fixture.lua` | the settings-panel helpers `test_panel` and `test_panel_rows` use: opening a panel, finding a widget or a tab button, and clicking a tab. Not a suite; each of the two `dofile`s it |
| `tests/skin_surfaces.lua` | this addon's painted surfaces for the kit's skin-switch test: `tests/run.lua` sets `Kit.skinSwitch` from it; not a suite |
| `tests/prose_waivers.lua` | the kit prose gate's per-file, per-word waivers: tokens this repo does not own (Blizzard's LFG status, AceTimer's field name) |

`tests/loader.lua` derives the addon's own load list **from the TOC**
(`Loader.tocFiles`, testing-§9) rather than restating it, and spells out every
file of `libs/LibKa0s/LibKa0s.xml` explicitly, in XML order, because a vendored
library comes in through its own XML which `tocFiles` cannot see. Both failure
modes that rule exists for are silent: a suite named in the list but missing
from disk is *skipped*, and a library file omitted from the list makes its
module refuse to register — so every seam falls back to its stub and the suite
happily measures the stub, green. `tests/test_harness.lua` pins the derivation
against a fresh read of the TOC and the XML.

The factory takes four options. `skip` omits files, which is how the degraded
cases load with LibKa0s genuinely absent rather than by hand-stubbing the member
under test; `mock` runs against the fresh environment before any source loads;
and `addonName` changes the **first vararg** the addon's own files are handed —
the folder the addon was installed into, `"WhatGroup"` unless a case says
otherwise. That last one exists because a file reading its own `addonName` upvalue (the first
vararg, as `settings/Panel.lua` passes it to `Helpers.MasterControls`) and a
file that typed the same string out are indistinguishable while the folder is
called what the literal says, and telling them apart is the only way to keep a
label like **Enable WhatGroup** honest about which addon it is turning off.
`skin = "<key>"` makes that skin the instance's client default (`Skin:DefaultSkin()`,
replaced after the library loads and before the addon's first file), for the same
reason: on Retail the library answers `"ka0s"`, the same string a literal would
write, so only a case naming another skin proves `NS.DEFAULT_SKIN` and
`skin.skin`'s default read the library (skinning-§2, AD-DS-WG).

The suites, in run order: `test_harness`, `test_libka0s`, `test_libka0s_degraded`,
`test_surface_parity`, `test_mediasetup`, `test_envsetup`, `test_util`,
`test_compat`, `test_database`, `test_settings`, `test_slash`, `test_labels`,
`test_capture`, `test_notify`, `test_frame`, `test_frame_visibility`, `test_frame_fade`, `test_frame_secure`, `test_frame_layers`, `test_frame_skin`, `test_frame_header`, `test_frame_tooltip`, `test_frame_timing`, `test_panel`, `test_panel_rows`, `test_skinsetup`, `test_skin_outline`, `test_skin_picker`, `test_skin_verb`, `test_skin_tools`, `test_profiles`, `test_testmode`, `test_real_name`,
`test_snapshot`, `test_diagnostics`, `test_launcher`, `test_launcher_skin_entry`, `test_keybinds`, `test_lifecycle`,
`test_debuglog`, `test_debug_coverage`, `test_library_lines`, `test_docmap`, `test_lintconfig`, `test_doc_structure`,
`test_register`, `test_disabled`, `test_vendor_sync`, `test_glyphs`. Ten more run last and arrive with the
vendored kit rather than living in `tests/`, each declared by the pair form
`{ name = ..., dir = "tests/_kit/" }` (testing-§9): `test_eol` (line-endings-§7), `test_prose`
(localization-§5, reading this repo's per-file, per-word waivers from `tests/prose_waivers.lua`),
`test_layout_cap` (layout-§1, holding the census in `docs/ARCHITECTURE.md` to the tree),
`test_diagnostics_contract` (debug-logging-§14, run against this addon's own dispatcher through
`Kit.diagnostics` in `tests/run.lua`, down to the run turning logging on for the session;
`test_diagnostics` holds the report's sections), `test_lizard_sighted` (automated-tests-§3, the
cases behind the sighted complexity shadow `run-automated-tests.sh` builds), and `test_skin_values`
and `test_skin_switch` (skinning-§1, run against `Kit.skinValues` and `Kit.skinSwitch` in
`tests/run.lua`, the second over the surfaces `tests/skin_surfaces.lua` declares), `test_client_globals`
(no call of a global function the client lacks, read statically from the tracked source), and
`test_toc_paths` (kit revision 68, LibKa0s#112, toc-file-§5: every `core\`, `modules\` or `settings\`
path a comment in `WhatGroup.toc` names still exists; the TOC's load-order comments are the only
lines of it nothing else reads), and `test_foreverdb_loads` (kit revision 78, performance-§14: no
addon file outside `libs/` and `tests/` loads ForeverDB itself; WhatGroup reads no ForeverDB data).

`test_libka0s` is the integration suite for the adopted LibKa0s majors: that
each really registers, that each descriptor is well-formed, and the two halves
of the `L`-trap guard. `test_libka0s_degraded` holds the install where the library
is missing, which has to answer rather than error. `test_libka0s`
also carries the three cases that pin the ARGUMENT nothing else can see — that
`NS.MakeCloseButton` forwards the addon **folder** name as the library's third
argument, that the DebugLog descriptor passes `addonName` beside `name`, and that
the Options descriptor passes it too (LibKa0s#42, the IdList help-mark art).
All three are invisible in game except by comparison: the factory receives no name,
builds no texture path, and draws a perfectly good button.

`test_surface_parity` is the degradation gate. Each adopted seam
with a degradation arm — Core, DebugLog, Slash, Options, Schema, Launcher, Lifecycle, Skin and
Compat — carries a hand-written stub for the install where `libs/LibKa0s` is missing, and
a stub is a second implementation of somebody else's surface — so it drifts the
moment the library grows a member the addon starts calling, staying green on the
live path and raising on exactly the path the stub exists for. Its cases — one per seam, and two
for the Schema host (its instance and the library's own members) —
compare the two halves as a **set**, and both halves come from a real load: the
degraded arm loads the addon with the library's files omitted, never by
hand-stubbing the member under test.

Seven of the nine name their live half rather than rebuilding it —
`assertSurfaceParity(stub, "LibKa0s-Options-1.0")` — which compares only the
surface's public members, so the library's own `__`-prefixed internals are the
kit's business rather than a hand-kept exemption list that grows on every
re-vendor. Where that name resolves is registered in `tests/run.lua`: five of the
stubs mirror an **instance**, what `lib:New(descriptor)` returned, and not the
library table `LibStub` answers for the same major. Those are DebugLog, Slash
and the Options helpers, plus Launcher (`core/LauncherSetup.lua`) and Lifecycle
(`core/LifecycleSetup.lua`), each of which publishes the instance its descriptor
built. The sixth, Compat's reader arm, mirrors the library table itself, because `core/Compat.lua` wires the
library's members onto `NS.Compat` and builds no instance; its row is the live
load's `LibStub("LibKa0s-Compat-1.0", true)`. Core keeps the two-table form
because it is not a major's surface at all — `core/CoreSetup.lua` hangs its
members on `NS` itself, so there is no name to look one up under. Schema has
two cases (WhatGroup#22): `settings/SchemaSetup.lua`'s `HostSchemaStub` stands
in for the library table, so it is compared by name against the live
`LibStub("LibKa0s-Schema-1.0", true)` row with `STRINGS` ignored, and the
instance it builds is compared with the two-table form against a full load's
`NS.SchemaRuntime`, because the instance surface is in no member manifest. A member that
is live-only on purpose is named in the case's `ignore` list with the rule that
makes it so, because a deliberate omission and a bug otherwise read identically.

`test_mediasetup` is the `LibKa0s-Media-1.0` seam's own suite, and the case that
earns it is the catalog cross-check: every icon this addon draws is a plain
string resolved against a catalog in **another repo**, and a rename on either
side answers nil, which draws nothing and raises nothing. The library's own behavior is tested where it lives — this addon keeps
no duplicate of those cases (testing-§8).

`test_launcher` is the launcher's suite (`launcher-§1` to `launcher-§4`). Three of its cases
cannot be replaced by anything else: that the two registrations really are ONE
object (two objects with two `OnClick`s would pass a behavioral assertion and
still be anti-pattern #81), that each right-click menu entry runs the addon's
real verb body rather than a copy of it (the menu is driven through
`tests/mock_menu.lua`, a `MenuUtil` fake modeled on LibKa0s's own and installed
on every build by `tests/wow_mock.lua`), and that the icon file on disk is an
**uncompressed 32-bit TGA at 128×128** — read out of the header bytes, because a
wrong format there draws nothing and raises nothing, in the client and in every
other gate alike. `tests/wow_mock.lua` carries LibDataBroker and LibDBIcon fakes,
present by default because both are vendored and listed in the TOC; the
degradation cases clear them through the loader's `mock` option, which is how a
host with neither is shown not to raise.

`test_keybinds` is the key binding's host half (`launcher-§6`, `options-ui-§20`): `Bindings.xml`
through the kit's `Kit.assertBindingsXml` (the addon's own category, no `header`, no `default`, the
labels, the brand), `NS.BINDINGS`, the General strip ending in **Keybindings**, the tab's rows, a key
bound through `Kit.keybindThroughTab` reaching `GetBindingKey`, a `SetBinding` showing after
`UPDATE_BINDINGS`, and the combat refusal. `tests/wow_mock.lua` installs the kit's
`tests/_kit/mock_bindings.lua` on every build. Because every case builds its own instance, a case
hands its mock to the kit's driver as `Kit.keybindThroughTab`'s trailing argument (kit revision 68). Capture, conflict
and sync-debounce cases are the library's and are not repeated here (testing-§8).

`test_testmode` is the popup's test mode and its one-shot preview (preview-mode): the checkbox and the
verb on one row, every start and end, the two amber strips (test mode's, TS-1 of
`docs/test-sim/2026-12-09/`, and the one-shot preview's, TS2-1 of `docs/test-sim/2026-12-16/`), each
with every end that hides it, never both at once, and the title word a load with no Widgets library
shows instead; the held state words `sparse`, `long` and `raid`; the sample leader read from the library;
and (TS2-2) a spy over the activity lookup, every spell reader, every `NS.Compat` member and the
teleport tooltip proving no sample hands its synthetic activityID 990001 to the client.
`test_real_name` (LibKa0s#138, kit revision 75) runs test mode and the one-shot preview under the
kit's `Kit.guardRealName` and proves the player's real name never reaches the popup or the join
notice.

Coverage extends past pure logic into the UI and event layers — the popup's
field rendering and secure-teleport-button states (`test_frame`, with the master controls, the visibility gate's
combat transition and Escape in combat in `test_frame_visibility`, the window fade (the General >
Window rows, their registration with the library, and the popup's fade-in, its close at once, a
double toggle, 0 s, the setting off, the opacity it fades to and a close in combat mid-fade) in
`test_frame_fade`, and the combat reopen of a
soft-hidden popup in `test_frame_secure`; the popup's strata, levels and soft-hide mouse rules, on the
kit's `tests/_kit/mock_layers.lua` recorder, in `test_frame_layers`; the title-bar marks, the lock
mark's repaint through the strip's `SetArt` and its `SetTexture` fallback, in `test_frame_header`; the
teleport tooltip's placement through `LibKa0s-Tooltip-1.0`'s `PlaceOr`, its `FollowGrowth` re-place
and the `HideFor` leave, in `test_frame_tooltip`), the settings
panel's deferred build and widget write-back (`test_panel`), what each settings tab draws
(`test_panel_rows`), the Profiles page and the
reaction to a profile switch, copy or reset (`test_profiles`), the delayed
join-notify pipeline (`test_notify`), and the event/hook wiring
(`test_lifecycle`). What genuinely **cannot** be reproduced headlessly stays in
the manual [smoke-test checklist](./smoke-tests.md): real frame layout and
skinning, and above all taint — the **GameMenu → Logout taint check** is the
critical in-game one. The headless suites assert the *structural* half of the
taint contract (nothing protected is created at load; the popup, its
`UISpecialFrames` entry, the `StaticPopupDialogs` write and every AceGUI widget
are all built lazily) but only the client can prove the taint itself is gone.

### Suite order and `--jobs`

`lua tests/run.lua --jobs N` (or `--jobs auto`) fans the suites out to N child runs, each with
`--shard I/N`. Every shard loads every suite file, so what a suite publishes at load time is there,
but it runs only its own contiguous slice of the suite list. `auto` picks N from the machine, so the
slice boundaries move from one machine to the next, and **every suite has to stand on its own**: it
may not lean on state an earlier suite left behind, and it must not leave behind state a later one
would trip on.

WhatGroup needs no helper for this. Its suites build a fresh addon per case through the factories in
`tests/run.lua` (`newAddon`, `bootAddon`, and `enableAddon`, which runs `OnEnable` as well), so no
case depends on an earlier suite having stood the addon up. A suite that moves shared state (the
fade mode below, a skin choice) puts it back itself.

To check one suite alone, run it as its own shard: `lua tests/run.lua --shard I/N`, where N is the
number of entries in the suite list in `tests/run.lua` and I the suite's place in it. The green
gate's `--jobs auto` line is what catches a new order dependency.

### The fade runs instant headless

LibKa0s v1.134.0's fader (`WidgetsFade.lua`) reads the kit's `LIBKA0S_FADE_MODE = "instant"` (kit
revision 76, `mock_base.lua`), so every routed show and hide completes inside its call and a case
asserting an end state needs no change. `tests/test_frame_fade.lua` is the one suite that runs the
ramp: each case switches to `W.FadeMode("live")`, advances with `W.FadeStep(seconds)` or
`W.FadeFinish()`, and restores with an explicit `W.FadeMode(nil)` whatever the case did, so no other
suite sees a running fade.

### Mock fidelity

`tests/wow_mock.lua` is an **extender** over the kit's `mock_base`, not a swap
(testing-§1). The base owns everything universal — above all a `LibStub` with a
real `NewLibrary`, without which every LibKa0s seam would silently take its
degraded path while the suite stayed green — plus AceDB's merge-in-place
`copyDefaults`, AceConsole's `:Print` clobber, the AceGUI widget recorder and
the Settings registrars.

Six of this addon's overrides model real client behavior instead of
no-op'ing it, and each is the sole reason a class of bug is catchable at all —
the header comment in that file explains why. In short: frame **visibility** and
**geometry** are real state (otherwise "the window closed" and "the position was
saved" are unassertable), and `Hide` fires `OnHide` so the console's visibility
callback is reachable; **scale and the drag state** are real state too, because
`Master scale` and `Lock frame` (options-ui-§15) are otherwise only observable
through methods the PascalCase catch-all answers with the frame itself — truthy
and never a number, so "the scale reached the popup" and "SetScale was never
called" would be the same assertion; **`CreateFontString` / `CreateTexture`
return distinct objects** (the base's answer from the frame stub's metatable and hand back the
frame itself — its own README records that this addon is right to differ);
screen-space getters answer real **numbers**, because the popup derives the
secure teleport button's offsets by subtracting them. Two more are the kit's
own since WhatGroup#19 (kit revision 17), and the mock no longer replaces its
AceAddon at all: the **AceTimer queue** (`mock.__timers`, fired by
`mock.__fireTimers()`, which skips a canceled handle) is fireable, cancelable
and **separate from the `C_Timer` queue** (`mock.timers`), so the notify delay
and the panel's secure-defer hop can be fired independently; and an **addon
event registration records the handler name** it was given
(`NS.addon.__events[event]`), with `mock.__fireEvent(event, ...)` dispatching
the way AceEvent does and refusing a registration the client would refuse —
otherwise a suite can only show that a registration exists and then call the
handler by hand, which passes just as happily when the two are not wired to
each other. That gap is widest where two events share one handler and the event
*name* is what tells the handler which edge it is on.

A seventh is this file's own, added 2026-09-12: the **chat-link click path**.
`mock.SetItemRef` is Blizzard's `SetItemRef` body, transcribed from tag 12.1.0.
It runs `LinkUtil.ProcessLink` first and returns on Handled. Only an unhandled
link falls through to the ItemRef tooltip, or to `HandleModifiedItemClick` when
`mock.modifiedClick` is set, and each fallthrough is recorded in
`mock.itemRefFallthrough`. `hooksecurefunc` post-hooks run after the body
returns. The `addon` link type's handler re-raises the click through
`EventRegistry`, read at click time. That registry is the kit's (revision 26):
it keeps the client's one-callback-per-owner rule and reports each live
callback as a `callback` row in `mock.__registrations()`, which is how the
stand-down suite sees one left behind. Suites click with the link the
notification actually printed. Firing a recorded post-hook by hand skips the
body that stood between the click and the addon in the 2026-09-12 report, and
every case passed while the link did nothing in the client.

An eighth is the **combat refusal on a protected subtree**. During
`mock.combat`, a call that changes the visibility or geometry of a frame that is
protected or holds a protected descendant (`Show`, `Hide`, `SetPoint`,
`ClearAllPoints`, `SetSize`, `SetWidth`, `SetHeight`, `SetScale`,
`StartMoving`) is refused and recorded as `"<frame>:<Verb>()"` in
`mock.blocked`. Each entry is one `ADDON_ACTION_BLOCKED` the client would raise.
The popup parents the secure teleport button, so it is such a frame. Until
2026-12-08 only `Show` and `Hide` were modeled. That let a combat drag of the
title bar and the geometry guards in `ApplyFrameSize`, `ApplyFrameScale` and
`ResetFramePosition` go untested (WHG-4).

`_G` points back at the mock table itself, because `settings/Panel.lua` and the
library both read several APIs through an explicit `_G.` — without it
`Settings.Register` silently early-returns and the whole panel merely *looks*
untestable.

## Current status & the case inventory (testing-§5)

The **authoritative pass count** is not written in prose here — it lives in the
generated inventory, [docs/test-cases.md](./test-cases.md), so it can never
drift from the suite. That file is produced by a non-executing `--list` mode of
the runner and MUST NOT be hand-edited:

```sh
lua tests/run.lua --list > docs/test-cases.md
```

**No `sed` any more.** The kit's `--list` renderer writes CRLF itself, precisely
because these repos pin `*.md text eol=crlf`, a plain redirect writes LF, and a
regeneration command with a pipeline in it is one somebody eventually runs
without the pipeline.

`--list` loads every suite, stamps each registered case with its origin
`test_*.lua` file, prints the Markdown inventory (per-suite sections in
**declared suite order** + a Totals table whose **Total** counts only the cases that
run, a declared skip sitting on its own `Skipped` row since kit revision 38), and exits
**without running any test**. It is a pure filter over the registry: the kit
**collects** every case and runs nothing until `Kit.run`, so the inventory
cannot disagree with the run. Default `lua tests/run.lua` behavior is
unchanged.

The README's `tests` badge is a **static, hand-maintained** shields.io X/Y
(`img.shields.io/badge/Tests-<X>%2F<Y>_passing-green`) — no CI, no
dynamic/endpoint badge, no GitHub Action (testing-§5). Both figures are the pass
count from `docs/test-cases.md`: a skipped case counts in neither (testing-§5).

## Keeping the inventory & badge in sync

**Rule (hard rule):**
whenever the suite changes — a case added, removed, or renamed, or the pass
count moves (i.e. **whenever a failing test is resolved**) — regenerate
`docs/test-cases.md` **and** update the README `tests` badge X/Y **in the same
change**, never as a deferred follow-up (testing-§5).

Regenerate, then verify it is in lockstep:

```sh
lua tests/run.lua --list > docs/test-cases.md
diff <(lua tests/run.lua --list) docs/test-cases.md   # silent = in sync
```

> **CRLF note.** This repo's `.gitattributes` stores every text file — `.md`
> included — as **CRLF on disk** (WoW client expectation), and the kit's
> `--list` renderer emits CRLF to match, so both sides of that `diff` are CRLF
> and a clean suite is silent. The old `sed`/`tr` pair is gone with the
> hand-rolled runner.
>
> **Do not** use `git diff --exit-code -- docs/test-cases.md` as the lockstep
> check. It compares the file against **HEAD**, not against regenerated output
> — so the moment the suite legitimately changes, a correctly-regenerated
> inventory reports as drift. It only ever means "in sync" when the inventory
> is already committed, which is not when you need the check.

## The vendor gate

`libs/LibKa0s/` and `tests/_kit/` are **whole-folder copies** of `../LibKa0s`'s
two ship folders, with three carve-outs (`library-stack-§7`), each declared on a `CLAUDE.md` line
under the provenance line: `libs/LibKa0s/media/icons/` is pruned to the icons the `LibKa0s icons:`
line declares (LibKa0s v1.75.0); `libs/LibKa0s/media/sounds/` holds no file, because there is no
`LibKa0s sounds:` line and no line means none; and the Forever data files the tag's
`LibKa0sForever.xml` lists, with that XML, are pruned under `LibKa0s forever: no.`. The gate checks
declared == shipped for all three. Neither the green gate above nor `luacheck` can see a stale
one: the library's suite passes against the library, and this addon's passes
against a stale copy that still works, so **both repos stay green while the
copies diverge** (anti-patterns #45). An after-the-fact `diff` is the only thing
that catches it.

Run all four, from this repo's root, and read the pairs against each other:

```sh
diff -r --strip-trailing-cr ../LibKa0s/LibKa0s libs/LibKa0s    # content — empty vs the CLAIMED tag
diff -r ../LibKa0s/LibKa0s libs/LibKa0s                        # bytes  — SHOULD be empty
diff -r --strip-trailing-cr ../LibKa0s/testkit tests/_kit      # content — empty vs the CLAIMED tag
diff -r ../LibKa0s/testkit tests/_kit                          # bytes  — SHOULD be empty
```

### When these diffs are supposed to be non-empty

They compare against the sibling checkout's **working tree** — whatever `../LibKa0s` happens to have
checked out — which is a different question from *"is the vendored payload the release this addon
claims?"*. The two questions give the same answer only while the library has tagged nothing newer
than the tag this addon has taken.

Between a library release and the re-vendor that carries it they disagree, and that disagreement is
the normal state rather than a defect. The same goes for untagged commits the library lands after
the tag it released. When `../LibKa0s`'s checkout carries the payload of the tag on the
[`CLAUDE.md`](../CLAUDE.md) provenance line, all four commands report nothing. Read a non-empty pair here as *the library has
moved past the tag this addon took* — a newer release, or post-tag follow-ups — not as a fault.
Re-vendoring to quiet them would be the actual mistake: it would pull an untested library state for
the sake of a clean diff.

**The authoritative comparison is against the tag `CLAUDE.md` names**, and that one must be empty at
every commit:

```sh
tag=$(grep -oE 'Bundles \[LibKa0s\]\([^)]*\) v[0-9]+\.[0-9]+\.[0-9]+' CLAUDE.md \
        | grep -oE 'v[0-9]+\.[0-9]+\.[0-9]+')
rm -rf "/tmp/libka0s-$tag" && mkdir -p "/tmp/libka0s-$tag"
git -C ../LibKa0s archive "$tag" | tar -x -C "/tmp/libka0s-$tag"
diff -r --strip-trailing-cr "/tmp/libka0s-$tag/LibKa0s" libs/LibKa0s   # MUST be empty, apart from
                                                                        # the three carve-outs' `Only in` lines
diff -r --strip-trailing-cr "/tmp/libka0s-$tag/testkit" tests/_kit     # MUST be empty
```

The `Only in .../LibKa0s/media/icons` lines are the icons this addon does not declare, the
`Only in` line naming `sounds` (or its `callout` folder) is the callout voice packs, and the `Only in .../LibKa0s`
lines for `LibKa0sForever.xml` and the files it lists are the Forever data; the prune removed all
of them on purpose. A declared icon that is missing, or anything else in those places, is drift.

`tests/test_vendor_sync.lua` asks exactly this question inside the suite — it greps the tag out of
`CLAUDE.md` and reads that blob out of git — so **a green suite has already answered it**, and the
block above is only the by-eye version for when you want to see the hunks. Which leaves the
working-tree diffs above answering a real but different question: *how far behind the library is
this addon?* That is release planning, not a gate.


| Result | Means | Fix |
|---|---|---|
| both empty | in sync | — |
| **content** non-empty | a copy has genuinely **forked** — the forbidden state | re-vendor the whole folder from `../LibKa0s` |
| content empty, **bytes** non-empty | **nothing has forked.** The two checkouts merely disagree about line endings | renormalize whichever side drifted (`git add --renormalize .`; if the working tree does not flip, delete the affected paths and `git checkout -- .` to pull them back through the filter) |

Never fix either by editing `libs/` or `tests/_kit/`. Re-vendoring will not
converge a line-ending divergence either — it just moves the wrong endings
downstream, and the step people reach for after a re-vendor that did not work is
exactly the one this discipline forbids.

Which version is vendored is answerable without grepping a minor constant out
of every library file: the root `CLAUDE.md` carries a provenance line naming the
LibKa0s release, and it moves in the same commit as the bytes. Kit revision 9
moved that line out of `README.md`, and the gate has no fallback — a repo that
has not moved its line reads as carrying no provenance line at all and fails,
naming `CLAUDE.md`. The next non-blank line under it is the icon declaration,
`LibKa0s icons: …`, sixteen names today, read in `CLAUDE.md` itself rather than copied here
(the declaration since kit revision 40, LibKa0s v1.75.0): the
re-vendor prunes `libs/LibKa0s/media/icons/` to it, and the gate fails a declared
icon that is missing or an undeclared one that ships.

## Lint scope

`luacheck`'s 0/0 is **scoped by `.luacheckrc`'s `exclude_files`**, not
repo-wide: `libs/`, `tests/_kit/`, `_dev/` and the frozen audit, review and
re-vendor bundles (`docs/audits/`, `docs/reviews/`, `docs/revendor/`) are
excluded. **The rest of `tests/` is linted** — the suites, `run.lua`,
`loader.lua` and `wow_mock.lua` are this addon's code and are held to the same
gate as `core/`, and a run that reports fewer than the full file count is a run
that has stopped checking half the Lua in the repo. `tests/_kit/` is the one
carve-out inside that tree, because it is a byte copy of LibKa0s' `testkit/`
and is linted there as source. Before reading a clean run as a clean change,
confirm the files you touched are inside the checked set:

```sh
~/.claude/dev-copilot/bin/ka0s-bounded luacheck . --formatter plain | tail -1     # check the file count it reports
```

A warning inside one of the eleven LibKa0s wiring files (`core/CoreSetup.lua`,
`core/SkinSetup.lua`, `core/EnvSetup.lua`, `core/MediaSetup.lua`, `core/Compat.lua`,
`core/DebugLogSetup.lua`, `core/LauncherSetup.lua`, `core/LifecycleSetup.lua`,
`settings/SchemaSetup.lua`, `settings/OptionsSetup.lua`, `settings/Slash.lua`) is a defect in this
addon's wiring. A warning under `libs/` is not this addon's to
fix — it is a finding for `../LibKa0s`.

### The suppression gate — `tests/test_lintconfig.lua`

`exclude_files` narrows **which files** the run reads. The other half of "is 0/0
a fact about the code?" is **which findings** the config throws away, and
`tests/test_lintconfig.lua` holds it honest (lint, `M4-11`), in six cases:

| Case | Red when |
|---|---|
| `.luacheckrc` sets no top-level `ignore` | any top-level `ignore = { … }` returns |
| no warning class is switched off wholesale | `unused_args = false` and eight relatives — a blanket spelled as a switch |
| every `files[…]` ignore is narrowed | a stanza keyed on a **directory** whose entry names no variable |
| no bare inline `-- luacheck: ignore` | the directive appears in any tracked `.lua` with no code after it |
| `exclude_files` carries the frozen stores | `docs/audits/`, `docs/reviews/` or `docs/revendor/` is dropped |
| `read_globals` grants no unread global | any of `GetSpellInfo`, `GetSpellTexture`, `GetSpellCooldown`, `CastSpellByID`, `SettingsPanel`, `date` returns |

It reads `.luacheckrc` **as Lua**, under a sandbox that auto-creates tables the
way luacheck's own loader does, so it inspects the table luacheck obeys rather
than text a different spelling would slip past. Like the doc-map and EOL gates it
**fails rather than skips** when it cannot look: no config, an unreadable one, a
chunk that will not compile, no `io.popen`, no git.

Why it exists here. `.luacheckrc` carried
`ignore = { "211/addonName", "212", "542" }` until `M4c-04`. Removing those three
lines turned up **twenty-four** findings, and **fifteen were not conventions at
all** — ten files opening `local addonName, NS = ...` over a folder name they
never read, and five parameters carried into the two `hooksecurefunc` handlers
and never used. All fifteen were fixed in the source. The **nine** that remain
are receivers a calling convention forces (`212/self` on method-sugar bodies
that read upvalues, `212/event` on the AceEvent handler), and they sit in four
per-file `<code>/<variable>` stanzas. One more, the line-scoped
`-- luacheck: ignore 542` on the deliberately empty `invited` branch, went when
that branch began stamping the application's role (WhatGroup#1).

The narrowing is **measured, not asserted**: adding a dead second parameter to
`WhatGroup:RunTest` reports under the current config and reported nothing under
the blanket.

## Automated test records — the consolidated run

All four out-of-game suites go through one vendored runner, and every run is recorded
(`automated-tests`):

```sh
tests/_kit/run-automated-tests.sh                            # all four, writes a bundle
tests/_kit/run-automated-tests.sh --suite complexity          # a subset
tests/_kit/run-automated-tests.sh --suite lint --suite tests --no-bundle   # the green gate; writes nothing
```

**There are two checkpoints, and a suite answers differently at each** (`testing-§6`), so every row
names both. A bare `no — recorded only` reads as *"this suite gates nothing"*, which the release gate
contradicts.

| Suite | Command | Gates the run + the commit? | Gates the tag? |
|---|---|---|---|
| `lint` | `~/.claude/dev-copilot/bin/ka0s-bounded luacheck .` | **yes** | **yes** — must be `pass` |
| `tests` | `lua tests/run.lua` | **yes** | **yes** — must be `pass` |
| `perf` | `lua tests/perf.lua` | no — recorded only | **yes** — must be `pass`; a `skip` is *not evaluated* |
| `complexity` | `bash tests/_kit/run-automated-tests.sh --suite complexity` (lizard over the kit's sighted shadow, `-L 1500`, with function-count parity; kit revision 42) | no — recorded only | **yes** — `pass` plus zero functions above CCN 15, `blindFiles` 0 and `crashedFiles` 0 (a lizard run that crashes or hits the bound is a fail, never a measurement) |

**`perf` and `complexity` never fail a run and never block a commit.** They are measured, recorded
and diffed — a threshold that fails a run teaches everyone to reach for `--no-verify`, after which
the gate protects nothing and the habit remains. They contribute `amber`, which is a signal rather
than a stop. **A missing tool is a skip recorded with its reason**, never a pass — and at the tag a
`skip` is **not evaluated** rather than passed.

**`perf` runs here as of 2026-09-16, and used to be a skip.** `tests/perf.lua` measures eight
offline scenarios — the teleport cooldown ticker's own body, the combat gate on both its steady and
its flipping edge, a group capture arriving, and the two slider paths — asserting API calls and bytes
per iteration, never timings. Since 2026-12-20 it also runs fifteen frame-budget checks through the
kit's `perf_budget.lua` (performance-§13): the popup's first open, repaint, combat flip, tick and
test-mode starts, the General settings page's first draw and tab switches, and `/wg list` and
`/wg diagnostics`, each with deterministic ceilings and the budget's ms times the kit's factor. It is
deliberately **outside** the green gate: `lua tests/run.lua` does
not run it. The numbers and what they mean are in [`performance.md`](./performance.md); the **in-game**
capture half stays declined as a ratified deviation, so no bundle here carries a dungeon run.

The runner is **vendored** from `LibKa0s`'s `testkit/`; never edit `tests/_kit/`. A kit fix goes
upstream and is re-vendored.

**At release, not at commit.** A full bundle is produced in the pre-release run, before the version
bump, with an `ANALYSIS.md` write-up. Commits are gated on lint + tests only; the **tag** is gated on
all four suites at `pass` plus zero functions above CCN 15 (`automated-tests-§3`, *The release
gate*), judged from the release run's `manifest.json` by
`/dev-copilot:wow-automated-tests release=X.Y.Z` and answered by
`/dev-copilot:wow-release-checklist`; `/dev-copilot:bump-version` refuses without that ready result.

Results live in [`automated-tests/`](./automated-tests/): `RESULTS.md` is one row per run across all
four suites plus the current complexity watch list — **one file, overwritten in place**, so its git
history is the trend line — and each `<YYYYMMDD-HHMMSS>/` is a frozen bundle of that run's raw
output. Bundles are never edited and never pruned.

`docs/complexity.md` was this addon's standalone complexity report through standard v2.18.0; it is
**retired** — its raw output is each bundle's `complexity.txt` and its trend line is `RESULTS.md`.

## In-game smoke tests

The pieces that can't be exercised headlessly — AceGUI panel rendering, the
secure teleport button, and the **GameMenu → Logout taint check** — are covered
by the manual [smoke-test checklist](./smoke-tests.md). Run the relevant section
after any non-trivial change, after an `## Interface:` bump, after refreshing
`libs/`, and before tagging a release; the Release pass list in its Before you
start section is the minimum pre-release pass.
