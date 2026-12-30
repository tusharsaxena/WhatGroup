# Test Cases

The full inventory of every headless test case in this repo, grouped by the suite file it
lives in. The `## Totals` table below counts the cases that run: its **Total** is the
authoritative pass count, and the README test badge and any count quoted in the docs must equal
it. A declared skip is listed by name in its group and counted on the `Skipped` row, never in
Total.

**Generated — do not hand-edit.** Regenerate with `lua tests/run.lua --list > docs/test-cases.md`.

### test_harness.lua (17)

- harness: the runner is on the shared kit and reports its revision
- harness: the addon's load list is DERIVED from the TOC, in TOC order (testing-§9)
- harness: every derived addon path exists on disk
- harness: no libs/ path leaked into the derived addon list
- harness: the explicit LibKa0s list matches LibKa0s.xml, in XML order (anti-patterns #48)
- harness: every LibKa0s file the runner loads exists on disk
- harness: the libraries load BEFORE the addon's own files
- harness: the addon is a named AceAddon the kit can look up
- harness: the addon's event registrations reach the kit's dispatcher
- harness: UnregisterAllEvents silences what the dispatcher reaches
- harness: a registration naming a method the addon lacks is refused
- harness: the addon's AceTimer handles are the kit's, on the kit's queue
- events: one retired event name does not abort OnEnable
- events: one retired event name does not abort OnEnable on a client without C_EventUtils
- events: the [Init] summary carries no rejected clause when every name registered
- degraded: the Core stub's SafeRegisterEvent survives a bad name
- events: a stand-up after a rejection records the name once

### test_libka0s.lua (39)

- libka0s: every vendored major registers under LibStub
- libka0s: MODULES names every file of every major, at a positive integer minor
- core: the published seams ARE the library's, not a lookalike
- core: the close button is the library's, told which addon folder is asking
- core: ApplySkin stays a bare bind, so its optional override survives
- core: the printer emits <prefix><space><body> as one line
- core: the prefix is read at CALL time, not captured at load
- core: the sink is the Lua global print, so the harness can see chat output
- debuglog: the console is the library's instance, and the sink is bound bare
- debuglog: the library is told the FOLDER name, not just the frame name
- debuglog: the descriptor keeps the frame globals the old console used
- debuglog: the composed window title is the plain name, without Ka0s
- debuglog: the flag stays the addon's — the library never keeps a copy
- debuglog: the [Init] summary is the addon's, reached through the descriptor
- debuglog: the console's user-visible strings resolve to prose, not to their own keys
- debuglog: the gated sink survives a format its arguments cannot satisfy (WG-22)
- options: Settings.Helpers IS the library instance, decorated in place
- options: the library is told the FOLDER name, and the help-mark art is declared if drawn
- options: the host's data seams survived the move onto the instance
- options: the host's RestoreAllDefaults deliberately overrides the library's
- options: a panel write takes the addon's single write seam
- options: no layout constant is restated in this addon's own source
- options: the panel body still builds on the NEXT frame, not inside OnShow
- slash: the help header is the library's, with this addon's alias sentence
- slash: a help row is the one command-row formatter, indented two spaces
- slash: the landing page renders the SAME rows, un-indented (convergence #2)
- slash: the landing page draws those rows and nothing of its own
- slash: `list` renders through the shared key/value formatter
- slash: a number row still renders through its schema `fmt`
- slash: `toggle` survived the adoption, through the descriptor's parse adapter
- slash: the descriptor's L overrides exactly one string and nothing else
- slash: every user-visible CLI string resolves to prose, not to its own key
- libka0s: no seam re-spells the refusal line (slash-commands-§7)
- libka0s: the Master controls hook is keyed off the library's constant, not a copy of it
- libka0s: the L-trap matcher flags the table and the `or` spelling, not the `and` one
- libka0s: no seam file hands a descriptor this addon's locale table (the L trap)
- libka0s: Core has no STRINGS and reads no descriptor L (tripwire)
- libka0s: Options reads no descriptor L (tripwire)
- locale: every key enUS.lua defines has a reader

### test_libka0s_degraded.lua (21)

- degraded: the addon loads with LibKa0s absent
- degraded: the cause clause is published on BOTH paths
- degraded: the printer announces the absence exactly ONCE, then prints normally
- degraded: the fallback printer still degrades a secret in place
- degraded: every DebugLog member the addon calls still answers
- degraded: a report goes to chat with no pointer, line for line (LibKa0s#79, D9)
- degraded: a report body that writes nothing prints nothing (LibKa0s#79)
- degraded: Serialize answers one line (LibKa0s#79, D9)
- degraded: the console stub copies NO library formatter
- degraded: every HAND-WRITTEN schema row survives the options library's absence (options-ui-§1)
- degraded: the STORED profile is the same shape with the library absent
- degraded: `/wg disable` and `/wg enable` print the library-absent line and write nothing (options-ui-§1, WhatGroup#22)
- degraded: `/wg test on|off` print the library-absent line and move nothing
- degraded: `/wg test` with an unknown word prints its usage, not the library-absent line
- degraded: `/wg profile`, CliProfile and ProfileSwitch print the library-absent line and switch nothing (Slash 17)
- degraded: Reset all settings still resets the profile (options-ui-§1)
- degraded: the settings stub carries no widget maker and no layout constant
- degraded: the settings panel explains itself once at load and once per config
- degraded: a bare /wg runs `config`, as the library's dispatcher does
- degraded: `/wg debug on` still moves the flag and explains the missing window ONCE
- degraded: the Slash stub's DisabledLine uses the library's DISABLED_LINE_FORMAT bytes

### test_surface_parity.lua (10)

- parity: the Core seam's whole namespace surface survives the library's absence
- parity: the DebugLog stub carries the whole live surface
- parity: the Slash stub carries the whole live surface
- parity: the Options helpers stub carries the whole live surface
- parity: the Schema host stub's instance carries the whole live instance surface
- parity: the Schema host stub carries the library's own members
- parity: the Launcher stub carries the whole live surface
- parity: the Lifecycle stub carries the whole live surface
- parity: the degraded skin facade carries the whole live facade
- parity: the Compat reader arm carries every library member the addon wires

### test_mediasetup.lua (14)

- mediasetup: NS.Icon answers the vendored path, EXTENSIONLESS
- mediasetup: an icon the library does not ship answers nil
- mediasetup: NS.MediaFont answers the vendored face, and only for a face it ships
- mediasetup: the face this addon names is the face the library registers
- mediasetup: the LSM registration is the library's, made at file load
- mediasetup: every icon this addon draws is one the library ships
- mediasetup: every icon this addon draws has a file in the vendored copy
- mediasetup: every declared icon has a file in the vendored copy, and nothing undeclared ships
- mediasetup: the declaration names every icon the library draws for this addon
- mediasetup: this addon ships no private copy of the shared art (anti-patterns #63)
- mediasetup: with no library there is no art and no face, and that is not an error
- mediasetup: a degraded install still gets a REAL font, never nil and never a dead path
- mediasetup: the Options descriptor hands LSMValues LibSharedMedia
- mediasetup: a panel's show runs the font preload with LibSharedMedia

### test_envsetup.lua (10)

- envsetup: NS.Meta reads this addon's TOC
- envsetup: NS.Meta asks about this addon's FOLDER, not its title or its frame prefix
- envsetup: NS.Meta degrades to nil when the client exposes no manifest reader
- envsetup: NS.Version prefers the TOC over this addon's own constant
- envsetup: NS.Version falls back to this addon's own constant
- envsetup degraded: an install with no LibKa0s still reads its own TOC
- envsetup degraded: Meta never reads the bare GetAddOnMetadata global
- envsetup: no file inlines its own C_AddOns ladder any more
- envsetup: the library-absent ladder has two rungs, Env then C_AddOns
- envsetup: the ladder did not land in Compat either

### test_util.lua (33)

- util: SafeToString handles nil / booleans / strings / numbers
- util: SafeToString yields <secret> for a value that raises in concat
- util: IsConcatSafe true for scalars, false for a raising value
- util: NS.Print prepends the [WG] prefix and stringifies each arg
- util: NS.Print degrades a secret-like arg in place, never raising
- util: Windows.Save/Restore round-trips a frame point through db.global (WG-26)
- util: Windows.Restore is a no-op when nothing is saved (WG-26)
- util: SafeToString renders a negative and a fractional number
- util: SafeToString degrades a function and a coroutine
- util: IsConcatSafe reports a boolean as unsafe
- util: IsConcatSafe reports nil as safe (concat of an empty table)
- util: NS.Print with no arguments still prints the prefix
- util: NS.Print joins several arguments with single spaces
- util: NS.Print stringifies nil and boolean arguments in place
- util: PointOf reads a frame's primary anchor
- util: PointOf defaults relPoint to the point and offsets to zero
- util: PointOf returns nil for a frame with no anchor yet
- util: PointOf returns nil for nil or a non-frame
- util: Save is a no-op before the db is ready
- util: Save skips a frame that has no anchor
- util: Save overwrites a previously stored point
- util: windows are stored under independent names
- util: Restore returns false for a frame that cannot be anchored
- util: Restore is a no-op before the db is ready
- util: Restore clears existing anchors before applying the saved one
- util: Restore rejects a malformed saved point, clears it and never anchors (WHG-13)
- util: Restore rejects a valid anchor name with non-numeric offsets (WHG-13)
- util: a Save/Restore round trip survives through the real frame stub
- util: FormatDuration renders hours, minutes and seconds
- util: FormatDuration drops units above the largest non-zero one
- util: FormatDuration keeps trailing zero units once a larger one is present
- util: FormatDuration rounds fractional seconds up
- util: FormatDuration renders a non-positive duration as 0s

### test_compat.lua (47)

- compat: GetSpellName returns the C_Spell name
- compat: GetSpellTexture is non-nil (caller supplies default)
- compat: GetSpellLink returns a hyperlink for the spell
- compat: IsSpellKnown true when learned
- compat: the harness answers a learned spell through C_SpellBook, not the global
- compat: IsSpellKnown false when not learned
- compat: GetSpellCooldownRemaining is 0 for a spell that is ready
- compat: GetSpellCooldownRemaining counts down from start + duration
- compat: GetSpellCooldownRemaining is 0 once the cooldown has elapsed
- compat: GetSpellCooldownRemaining ignores a global-cooldown-length window
- compat: GetSpellCooldownRemaining reports 0 when the cooldown is disabled
- compat: GetSpellCooldownRemaining returns 0 when the API is missing
- compat: GetSpellCooldownRemaining answers unknown, not a raise, for a secret cooldown
- compat: a secret cooldown that is not active reads unknown and inactive, never 0
- compat: GetSpellCooldownTimes hands a secret pair through untouched
- compat: IsSecret is the library's guard, and false for a plain value
- compat: IsSecret falls back to the issecretvalue stub without the library
- compat: GetActivityInfoTable passes the table through
- compat: GetSpellName falls back to the legacy GetSpellInfo global
- compat: GetSpellName falls through when the modern API returns nil
- compat: GetSpellName returns nil when no API exists at all
- compat: GetSpellTexture falls back to the legacy global
- compat: GetSpellTexture returns nil with no API (the caller supplies a default)
- compat: GetSpellLink returns nil with no API (the caller renders plain text)
- compat: IsSpellKnown normalizes to a plain boolean
- compat: IsSpellKnown returns false when the API is missing
- compat: IsSpellKnown asks C_SpellBook first when both APIs exist
- compat: IsSpellKnown takes a false from C_SpellBook as the answer
- compat: IsSpellKnown uses the global when C_SpellBook or its member is absent
- compat: IsSpellKnown returns false when neither API exists
- compat: GetActivityInfoTable returns nil for an unknown activity
- compat: GetActivityInfoTable returns nil when C_LFGList is absent
- compat: AddOnLinkType answers Blizzard's addon link type
- compat: AddOnLinkType is nil without LinkTypes.AddOn
- compat: AddOnLinkType is nil without EventRegistry:RegisterCallback
- compat: Compat is the sole namespace the addon reads variant APIs through
- compat: GetSpellCooldownTimes hands SetCooldown exactly two values on every rung
- compat: GetSpellCooldownRemaining reads a legacy isEnabled of 0 as disabled, 1 and nil as enabled
- compat: GetSpellCooldownRemaining reads a modern table with no isEnabled as enabled
- compat: GetSpellCooldownRemaining is 0 for a cooldown table with no start or duration
- compat: GetSpellName and GetSpellTexture answer the popup's numeric teleport ids
- compat: GetSpellName and GetSpellTexture ARE LibKa0s-Compat-1.0's members
- compat: GetSpellName falls through a plain empty string from the modern rung
- compat: GetSpellName reads C_Spell.GetSpellInfo's name when GetSpellName has none
- compat: an id outside the spell domain answers the no-answer value without asking the client
- compat: GetSpellTexture hands back one value when the client answers two
- compat degraded: with LibKa0s absent the spell readers answer the library's absent values

### test_database.lua (12)

- database: fresh DB lands at schemaVersion 2
- database: RunMigrations is idempotent
- database: RunMigrations re-seeds a missing schemaVersion
- database: defaults declare global.schemaVersion 0 (savedvariables-§1)
- database: the stamp survives AceDB's logout strip, so the first real migration runs
- database: a raising step leaves the stamp at the last completed version
- database: RunMigrations before the db exists is a no-op
- database: an older saved DB is stepped up to the current version
- database: a version move is logged, a no-op migration is silent (debug-logging-§8)
- database: migrations run before any profile read (OnInitialize order)
- database: the profile is untouched by a migration pass
- database: a stored pick of Ka0s Friz Quadrata TT moves to Ka0s Ubuntu, in every profile (R3-FRIZ)

### test_settings.lua (61)

- settings: BuildDefaults threads profile + global defaults
- settings: defaults source from NS.C (defaults/Profile.lua, WG-24)
- settings: BuildDefaults seeds an empty global.windows table (WG-26)
- settings: debug is not a persisted schema row (WG-12)
- settings: ValidateSchema reports zero errors
- settings: Get/Set round-trips through db.profile
- settings: RestoreAllDefaults resets a changed value
- settings: RestoreAllDefaults prunes orphaned profile keys (F1)
- settings: RestoreAllDefaults deep-copies table defaults (F2)
- settings: RestoreAllDefaults skips per-row onChange (F3)
- settings: enabled=false onChange wipes capture
- settings: every schema row declares the fields the panel and CLI need
- settings: schema paths are unique
- settings: every schema row carries a tooltip
- settings: every number row declares min, max and step
- settings: ValidateSchema counts each defect on a broken row
- settings: ValidateSchema reports a non-table row
- settings: a broken row does not stop the panel registering
- settings: BuildDefaults nests dotted paths into real subtables
- settings: BuildDefaults covers every schema row
- settings: BuildDefaults deep-copies table defaults
- settings: BuildDefaults is a fresh table each call
- settings: Get returns nil before the db exists
- settings: Set before the db exists is a harmless no-op
- settings: a write creates the intermediate tables it walks through
- settings: Get on an unknown deep path returns nil and creates no table
- settings: Resolve replaces a non-table intermediate
- settings: there is no RawSet; a write to `enabled` always runs its onChange
- settings: Set takes no skipOnChange option
- settings: a throwing onChange propagates, after the value landed
- settings: Set on a path with no schema row is refused and stores nothing
- settings: FindSchema matches on the exact path
- settings: RestoreAllDefaults restores every schema row
- settings: RestoreAllDefaults leaves db.global untouched
- settings: RefreshAll runs every refresher on the open page, in registration order
- settings: a throwing refresher does not abort the sweep
- settings: a hidden page is not refreshed — it is flagged dirty (options-ui-§11)
- settings: every Set re-syncs the widgets once; there is no skipRefresh
- settings: RestoreAllDefaults refreshes once, plus once per session-only row
- settings: EnsureResetPopup is idempotent
- settings: the reset dialog is a blocking, escapable confirmation
- settings: accepting the reset dialog acknowledges in chat
- settings: the page's tabs are the designed ones, in order, at the designed size
- settings: no tab holds fewer than two controls
- settings: every row's group is one of the designed tabs
- settings: the popup size defaults are the literals they replaced
- settings: the size sliders cannot travel outside the frame's own clamp
- settings: the size tooltips name no number but the row's own default
- settings: the Master controls block is the FIRST group, in canonical order
- settings: the Master controls rows are the COMPOSER's, not hand-written
- settings: Enable names the addon, and visibility is a four-value dropdown
- settings: Enable names the FOLDER this addon loaded from, not a hand-typed copy of it
- settings: the master rows keep this addon's own shipped defaults
- settings: the debug console is a SESSION-ONLY row that never reaches db.profile (WG-12)
- settings: a global reset closes the console a profile reset cannot reach (options-ui-§12)
- settings: every row on every page carries a `group`
- settings: every color row is followed by its class-color companion, and none is disabled
- settings: notify.showRole is a Notifications > Chat summary bool row, default on
- settings: notify.showGroup is a Chat summary bool row, default on, and /wg set reaches it
- settings: the Role label string is in the locale
- settings: the layout pass moved no key, default, range or section (item 020)

### test_slash.lua (67)

- slash: the library-absent stub's help rows are plain `cmd  desc`, no em dash
- slash: COMMANDS has a standalone version verb (WG-29)
- slash: /wg version prints [WG] v<version> on its own line (WG-29)
- slash: help header has no trailing colon (WG-19)
- slash: a bare /wg opens the settings landing page through `config`
- slash: whitespace-only input is treated as bare /wg
- slash: nil input is tolerated
- slash: help lists one row per COMMANDS entry, plus the header
- slash: the debug help row names the `debug diagnostics` sub-word (WHG-18)
- slash: every COMMANDS row carries a verb, a description and a handler
- slash: an unknown verb says so and then prints the help index
- slash: the verb is case-insensitive
- slash: only the verb is lower-cased — the argument keeps its case
- slash: /wg version reads the version from TOC metadata
- slash: /wg version falls back to the in-code constant
- slash: /wg list prints every schema row
- slash: /wg list groups rows under their section header
- slash: /wg list shows current values, not defaults
- slash: /wg get prints key = value
- slash: /wg get with no path prints usage
- slash: /wg get reports an unknown path rather than printing nil
- slash: /wg get formats a number through the schema fmt
- slash: /wg set with no path prints usage
- slash: /wg set reports an unknown path
- slash: /wg set accepts 'true' as true
- slash: /wg set accepts '1' as true
- slash: /wg set accepts 'on' as true
- slash: /wg set accepts 'yes' as true
- slash: /wg set accepts 'false' as false
- slash: /wg set accepts '0' as false
- slash: /wg set accepts 'off' as false
- slash: /wg set accepts 'no' as false
- slash: /wg set bool words are case-insensitive
- slash: /wg set toggle flips the current value
- slash: /wg set rejects a non-boolean word and lists the accepted ones
- slash: /wg set writes a number
- slash: /wg set rejects a non-numeric value for a number row
- slash: /wg set clamps a number below the schema min
- slash: /wg set clamps a number above the schema max
- slash: /wg set echoes the STORED value back, not the typed one
- slash: /wg set with a missing value is rejected, not silently applied
- slash: /wg set enabled false runs the master-switch onChange
- slash: /wg debug with a bad subcommand prints all three usage lines
- slash: /wg debug diag is an unknown word: usage, and no report (debug-logging-§14)
- slash: /wg debug (bare) toggles the console window's visibility
- slash: /wg debug on does not open the window
- slash: /wg set writes an enum value from the row's own value set
- slash: /wg set rejects a value the enum does not offer
- slash: /wg list carries the Master controls rows under their section
- slash: /wg enable and /wg disable write the checkbox's own stored path
- slash: the verbs and the checkbox are the same row, so they cannot disagree
- slash: `disable` runs the row's onChange, exactly as the checkbox does
- slash: each verb acknowledges on one `key = value` line
- slash: the dispatcher answers while the addon is disabled
- slash: the reserved pair is in COMMANDS, so help and the landing page carry it
- slash: COMMANDS order — `skin` after `config`, `profile` with the settings verbs, eighteen rows
- slash: /wg lock and /wg unlock write the Lock frame row's own stored path
- slash: /wg lock acknowledges on the schema CLI's one `locked = true` line
- slash: `/wg show` refuses while disabled, and does not show the popup
- slash: `/wg test on` refuses while disabled, and does not enter test mode
- slash: `/wg lock` refuses while disabled, and leaves the lock as it was
- slash: every verb is either on the live list or refuses — there is no third kind
- slash: the gate lifts the moment the addon is enabled again
- slash: the refusal REPLACES the handler — not even its own empty-state hint prints
- slash: the refusal does not touch the help index or the landing page
- slash: `perf` is reserved here but not registered (LIBKA0S-15)
- slash: show, config and resetall describe the popup, the settings and the profile reset

### test_labels.lua (40)

- labels: GetGroupTypeLabel Mythic+
- labels: GetGroupTypeLabel Dungeon by categoryID
- labels: GetGroupTypeLabel Raid by player count
- labels: GetGroupTypeLabel fallback Group
- labels: GetPlaystyleLabel prefers playstyleString
- labels: GetPlaystyleLabel enum lookup when string empty
- teleport: GetTeleportSpell picks the known spell from a list
- teleport: GetTeleportSpell returns first + false when none known
- teleport: GetTeleportSpell nil when no mapping
- labels: GetGroupTypeLabel Raid (Current)
- labels: GetGroupTypeLabel Heroic Raid
- labels: GetGroupTypeLabel PvP by categoryID 2
- labels: GetGroupTypeLabel Dungeon by a small player count
- labels: GetGroupTypeLabel treats exactly 10 players as a Raid
- labels: GetGroupTypeLabel treats 9 players as a Dungeon
- labels: GetGroupTypeLabel falls back to Group at zero players
- labels: Mythic+ outranks every other signal
- labels: the raid flags outrank categoryID
- labels: categoryID outranks the player count
- labels: every playstyle enum maps to its Blizzard-localized wording
- labels: playstyle None (0) has no label
- labels: an unmapped playstyle enum yields an empty label, not nil
- labels: playstyleString wins even when the enum is also set
- labels: a nil playstyleString falls through to the enum
- teleport: a scalar mapping returns (spellID, known) directly
- teleport: a scalar mapping the player has not learned reports known=false
- teleport: mapID takes precedence over activityID
- teleport: activityID is the fallback when the mapID is unmapped
- teleport: a nil mapID and nil activityID resolve to nothing
- teleport: the FIRST known spell in a candidate list wins
- teleport: the shipped mapping table is keyed by numbers only
- teleport: the Midnight Keystone Hero rows match the spellbook-verified IDs
- teleport: the Midnight season 2 rows match the spellbook-verified IDs
- teleport: Siege of Boralus offers the spellbook-verified spell first
- labels: GetRoleLabel prefers the assigned role over the application role
- labels: GetRoleLabel falls back to the application role when none is assigned
- labels: GetRoleLabel joins the offered roles when nothing else is known
- labels: GetRoleLabel answers the empty string when nothing is known
- labels: GetRoleLabel survives a client with no UnitGroupRolesAssigned
- labels: Compat.AssignedRole answers nil for NONE and the token otherwise

### test_capture.lua (43)

- capture: inviteaccepted prefers FRESH when both have mapID
- capture: inviteaccepted falls back to QUEUED when fresh lacks mapID
- capture: enabled queues so pendingInfo survives a nil fresh fetch
- capture: master switch off means nothing is queued
- capture: master switch off blocks the inviteaccepted fresh fetch too
- capture: CaptureGroupInfo maps the search-result fields
- capture: CaptureGroupInfo maps the activity fields
- capture: CaptureGroupInfo returns nil when the search result is gone
- capture: missing search-result fields fall back to safe defaults
- capture: an unknown activity leaves the activity fields at their defaults
- capture: no activityIDs at all leaves activityID nil
- capture: fullName falls back to the activity name
- capture: the legacy `playstyle` field is used when generalPlaystyle is absent
- capture: the raid flags are carried through
- capture: applications are matched to captures in FIFO order
- capture: an 'invited' status changes nothing — it waits for the accept
- capture: an unrecognized status is ignored
- capture: accepting clears the queue so a stale apply can't resurface
- capture: 'applied' with nothing queued is a harmless no-op
- capture: accepting with no data anywhere leaves pendingInfo nil
- capture: re-enabling the master switch resumes capturing
- capture: inviteaccepted resolves the searchResultID via GetApplicationInfo
- capture: GetApplicationInfo may return a table; the id is read off it
- capture: an unmapped application falls back to treating appID as the id
- capture: a missing GetApplicationInfo degrades to the appID path
- capture: a raising GetApplicationInfo is caught and falls back
- capture: two outstanding applications pair to their own search results
- capture: a declined application drops its queued capture
- capture: a canceled application drops its unanswered capture
- capture: a timedout application drops its capture
- capture: an invitedeclined application drops its capture
- capture: a failed application drops its capture
- capture: a search field holding false takes the default, not the false
- capture: an activity field holding false takes the default, not the false
- capture: a stored zero survives the defaults, because 0 is truthy in Lua
- capture: the ApplyToGroup role flags land on the capture as appliedRoles
- capture: an apply flag that is not a boolean reads as not offered
- capture: the invited status stamps GetApplicationInfo's role onto the paired capture
- capture: inviteaccepted carries the application's role into the fresh capture
- capture: the fresh capture's role wins over the queued one only when it has one
- capture: ResolveSearchResultID answers the role from the multi-return
- capture: a table-shaped GetApplicationInfo still resolves both the id and the role
- capture: a role that is not one of the three tokens is refused

### test_notify.lua (60)

- notify: no pendingInfo schedules no timer
- notify: out of a group schedules no timer even with pendingInfo
- notify: in a group with pendingInfo schedules exactly one timer
- notify: the scheduled delay comes from notify.delay
- notify: firing the timer prints the summary and clears the handle
- notify: a second call for the SAME pendingInfo schedules nothing more
- notify: both event paths together fire the summary exactly once
- notify: a NEW pendingInfo is eligible to fire again
- notify: a re-fire cancels the in-flight timer so two can't race
- notify: a callback whose pendingInfo was replaced mid-flight prints nothing
- notify: WipeCapture cancels an in-flight notify so it never fires
- notify: WipeCapture clears pendingInfo
- notify: WipeCapture re-arms a later capture (notifiedFor is cleared)
- notify: the master-switch off-flip wipes an in-flight capture (Schema onChange)
- notify: autoShow on opens the popup when the timer fires
- notify: autoShow off prints the summary but never builds the popup
- notify: autoShow is read when the timer FIRES, not when it is scheduled
- notify: notify.enabled off prints nothing at all
- notify: no pendingInfo prints nothing
- notify: the default summary carries every row
- notify: the default summary prints its lines in order, Group first
- notify: a listing with no title prints Unknown on the Group line
- notify: with every toggle off only the headline prints
- notify: notify.showGroup off drops the Group: row
- notify: notify.showGroup on keeps the Group: row
- notify: notify.showInstance off drops the Instance: row
- notify: notify.showInstance on keeps the Instance: row
- notify: notify.showType off drops the Type: row
- notify: notify.showType on keeps the Type: row
- notify: notify.showLeader off drops the Leader: row
- notify: notify.showLeader on keeps the Leader: row
- notify: notify.showPlaystyle off drops the Playstyle: row
- notify: notify.showPlaystyle on keeps the Playstyle: row
- notify: notify.showTeleport off drops the Teleport: row
- notify: notify.showTeleport on keeps the Teleport: row
- notify: notify.showClickLink off drops the [Click here to view details] row
- notify: notify.showClickLink on keeps the [Click here to view details] row
- notify: the Instance row falls back to Unknown when fullName is empty
- notify: the Type row prefers shortName over the derived label
- notify: the Type row derives the label when shortName is empty
- notify: the Playstyle row is skipped when the label resolves empty
- notify: the Teleport row is skipped when the map has no teleport spell
- notify: an unlearned teleport is tagged '(not learned)'
- notify: a learned teleport carries no '(not learned)' tag
- notify: a teleport on cooldown is tagged '(on cooldown)'
- notify: the cooldown tag carries no countdown to go stale
- notify: a secret active cooldown still prints the Teleport row tagged '(on cooldown)'
- notify: a secret inactive cooldown omits the tag
- notify: an unlearned teleport outranks a cooldown in chat too
- notify: a ready teleport carries neither tag
- notify: every summary line carries the shared [WG] prefix
- notify: a Kit.secret title prints <secret> and raises nothing
- notify: a secret-like title degrades in place instead of raising
- notify: the Leader row still prints when leaderName is nil
- notify: Playstyle and Teleport drop their rows while Leader keeps its own
- notify: the Role row prints the role when notify.showRole is on
- notify: notify.showRole defaults on
- notify: notify.showRole off drops the Role row
- notify: the Role row is omitted when no role is known
- notify: the Role row follows the Leader row

### test_frame.lua (64)

- frame: nothing is created at addon load
- frame: the first ShowFrame builds and shows the popup
- frame: buildFrame is one-shot — a second show reuses the same frame
- frame: ESC-to-close registers the proxy lazily, once, and never the popup itself
- frame: nothing reaches UISpecialFrames at load, not even after OnEnable (Logout taint)
- frame: the Close button hides the popup
- frame: fields render the pending capture
- frame: with no pendingInfo every field reads 'No data'
- frame: the no-data playstyle renders the dim em-dash placeholder
- frame: an empty fullName falls back to Unknown
- frame: the Type field prefers shortName
- frame: the Type field derives a label when shortName is empty
- frame: the Playstyle field prefers the server-rendered string
- frame: the Playstyle field falls back to the enum label
- frame: playstyle None (0) renders the dim em-dash, not an empty row
- frame: re-showing with a new capture re-renders the fields
- frame: the teleport button registers both click edges, because the up edge is the caster
- frame: a known teleport wires the secure /cast macro
- frame: a known teleport renders at full alpha, undesaturated
- frame: an unlearned teleport shows desaturated at half alpha and casts nothing
- frame: a teleport on cooldown arms no macro, so the click casts nothing
- frame: a teleport on cooldown renders desaturated and dimmed
- frame: a teleport on cooldown says how long is left
- frame: a teleport on cooldown arms the swipe with the real start and duration
- frame: a ready teleport clears the note and the swipe
- frame: an open popup ticks the cooldown note down each second
- frame: closing the popup cancels the ticker
- frame: re-opening the popup arms exactly one ticker, not a second
- frame: a ready teleport arms no ticker at all
- frame: a popup the gate keeps off screen arms no ticker
- frame: a popup that reaches the screen later still gets its ticker
- frame: the ticker rearms the cast the moment the cooldown expires
- frame: a secret tick keeps the note and leaves the ticker armed
- frame: a secret active cooldown renders the cooldown state with no figure
- frame: a secret cooldown that is not active reads as ready
- frame: an unlearned teleport says so beside the button
- frame: an unlearned teleport is never labeled as on cooldown
- frame: a map with no teleport hides the button entirely
- frame: the button clears a stale macro when re-shown for a teleport-less map
- frame: the teleport icon uses the spell's texture
- frame: no pendingInfo hides the teleport button
- frame: a first show in combat defers the build and says so
- frame: leaving combat builds the deferred popup
- frame: the deferred show restores a pendingInfo cleared during the wait
- frame: size, scale and reset position are refused in combat, never blocked
- frame: repeated in-combat shows queue exactly one deferred show
- frame: a show requested in combat is deferred, not forced
- frame: a popup held at alpha 0 comes back in combat without a Show
- frame: reconfiguring the teleport button in combat stashes and replays it
- frame: a fresh profile leaves the popup at its default center anchor
- frame: dragging the title bar persists the popup position
- frame: a title-bar drag in combat is refused, never blocked, and the release still saves
- frame: a saved position is restored on the next build
- frame: the popup is built at the profile's width and height
- frame: every value ends at the content frame's right edge on one line, at width 320 (TS-SF-1)
- frame: a stored size is honored on build
- frame: a size change re-sizes a popup that is already open
- frame: a size hand-edited past the clamp is drawn at the nearest legal value
- frame: a non-numeric stored size falls back to the shipped default
- frame: a size change taken in combat is refused, and lands on the next open
- frame: the Role field renders the role with its icon
- frame: the Role field shows even with notify.showRole off
- frame: an unknown role renders the dim em-dash
- frame: with no pendingInfo the Role field renders the dim em-dash

### test_frame_visibility.lua (36)

- frame: the popup opens at the profile's master scale
- frame: a scale change re-scales a popup that is already open
- frame: a scale hand-edited past the clamp is drawn at the nearest legal value
- frame: a scale change taken in combat is refused, and lands on the next open
- frame: the popup opens at the profile's master alpha
- frame: an alpha change lands DURING combat, unlike a size or scale change
- frame: locking the popup stops the title bar starting a drag
- frame: Reset position re-anchors the popup and forgets the saved point
- frame: Reset position in combat is refused, but still forgets the saved point
- frame: visibility 'never' refuses every path to the screen
- frame: visibility 'inCombat' BUILDS out of combat but only SHOWS in it
- frame: visibility 'outOfCombat' is the mirror of it
- frame: an unrecognized visibility value fails OPEN, not closed
- frame: switching visibility to 'never' hides a popup that is already open
- frame: both combat-transition events are registered, and to one handler
- frame: entering combat does NOT attempt a hide the client would refuse
- frame: 'never' set during combat is honored the moment the lockdown lifts
- frame: Close pressed in combat is remembered, not fired into a refusal
- frame: a deferred Close outranks a gate that would still permit the popup
- frame: a combat edge brings back a popup the gate had hidden
- frame: Close in combat takes the popup off screen at once
- frame: the real Hide lands when the lockdown lifts, and the alpha comes back with it
- frame: the alpha restored is the player's own, not a hardcoded 1
- frame: 'out of combat' takes the popup off screen the moment combat starts
- frame: and it opens again by itself when combat ends
- frame: a popup the PLAYER closed does not come back when combat starts
- frame: a popup closed with ESC does not come back either
- frame: Escape in combat never calls the popup's protected Hide, and soft-hides it
- frame: Escape out of combat really hides the popup, and the next Escape opens the menu
- frame: Escape in combat is a player dismissal -- regen lands the real Hide, and nothing reopens it
- frame: Escape in combat clears a gate flag left over from a re-show
- frame: the proxy is shown exactly while the popup is on screen
- frame: leaving combat does not reopen a popup the player closed mid-fight either
- frame: a combat transition never opens a popup with nothing to show
- frame: PLAYER_REGEN_DISABLED is answered from the event, not from a lockdown flag that has not flipped
- frame: a combat transition with no popup built is a no-op, not an error

### test_frame_fade.lua (15)

- fade: General carries a Window tab with the library's rows and their defaults
- window tab: Tool window scale is the fourth row, 0.5 to 2, default 1
- window tab: a new Tool window scale reaches the open debug console at once
- window tab: Tool window scale's tooltip names this addon's own tool windows and Master scale
- window tab: a composed row's tooltip says its default once
- fade: the Window tab sits after Notifications and before the Skin tab
- fade: the Window settings are what the library reads for this addon
- fade: the popup fades in on show and rests at the master opacity
- fade: the popup hides at once, never fading out (a protected frame fades in only)
- fade: a double toggle reverses: closed mid-fade-in, then opened again with a fresh fade
- fade: a 0 s fade-in shows the popup at once
- fade: with the fade off the popup shows at once
- fade: an opacity change during the fade-in is where the fade ends
- fade: closed in combat mid-fade-in, the popup stays invisible when the fade ends
- fade: a show in combat is still deferred, never a fade on a protected frame

### test_frame_secure.lua (7)

- frame: reopening a soft-hidden popup in combat with no capture never Hides the secure button
- frame: a deferred no-capture configure is replayed, not dropped
- frame: a gate-declined reopen in combat leaves a soft-hidden popup at alpha 0, and the launcher still closes it
- frame: an alpha write while soft-hidden does not reveal the popup
- frame: a real show after the soft hide restores the master alpha
- frame: a stand-down in combat drops a queued first show and a queued teleport configure
- frame: reconfiguring the teleport button reuses the same three script handlers

### test_frame_layers.lua (9)

- layers: one table, the modal strata the popup reads (frame-layering-§5)
- layers: the popup is DIALOG, not toplevel, clamped, and Raise()d on an explicit show
- layers: the popup's children inherit its strata at parent + 1, no explicit level
- layers: the ESC proxy and the binding button set no strata and are never raised
- layers: the popup body stays mouse-live at build; the title bar is the drag handle (WHA-Z01)
- layers: a combat soft hide leaves no plain control mouse-live, and a reopen restores them
- layers: the soft hide takes the title-bar marks' mouse too, and a reopen gives it back (AD-86-WG)
- layers: the owed Hide at combat end leaves the controls ready for the next show
- layers: no SetFrameStrata literal and no absolute SetFrameLevel in core, modules or settings

### test_frame_skin.lua (27)

- popup skin: the title's brand span reads wg.brand, FFD700 byte for byte on Ka0s Default
- popup skin: without the library the title carries the same bytes
- popup skin: every field label is painted in wg.label, with no inline color
- popup skin: values read text.highlight, and every placeholder wg.placeholder
- popup skin: the teleport note is painted in wg.placeholder, its text plain
- popup skin: the Close button is the skin's button, painted after its click script
- popup skin: the window is the owner's Shell, so a switch repaints its edge and title
- popup skin: a skin switch repaints the labels, values, note and brand span live
- popup skin: a repopulate paints only the values whose token moved, and the look survives
- popup skin: the title bar is the skin's TitleBar, and the header is placed on the band
- popup skin: in every skin the header sits on the band, and a switch lays it again
- popup skin: no line under the title, and the content hangs off the bar (R4-SEP)
- popup skin: one title band: the bar paints it and the Shell's top bar stays off
- popup skin: the teleport icon wears the skin's icon border, on its Texture
- popup skin: the teleport icon is a window icon, so its edge is icon.outline, never the HUD's
- popup skin: a skin switch redraws the icon's border, 1 px in every skin, in combat too
- popup skin: a skin switch re-anchors the teleport button beside its moved label
- popup skin: in combat the re-anchor waits for combat end, then lands
- popup skin: a switch while stood down queues no anchor; the stand-up re-anchors
- popup skin: a switch before the popup exists builds nothing
- popup skin: the degraded popup keeps its 30px bar and centered title, with no edge
- popup skin: the degraded popup's edge draws the host copy's win.bg and win.border
- popup skin: the degraded S.HudFont draws: a face, a size and the From skin flags
- popup skin: the degraded S.BarBorder answers its stored three, and S.HoverArt draws nothing
- popup skin: the degraded S.HudFont clears the shadow on its off arm
- popup skin: the degraded S.MarkText answers a string a caller can concatenate
- popup skin: the degraded facade paints a token name with that token's color

### test_frame_header.lua (20)

- popup header: the title bar reads lock · settings · close through W.HeaderButtons
- popup header: the marks sit right-aligned at the strip's one pitch, close in the corner
- popup header: S.Header lays the marks on the band at the strip's offsets
- popup header: the popup is not a companion, so it keeps the gear (standalone-windows v2.119.0)
- popup header: the settings mark's click opens WhatGroup's settings through the launcher
- popup header: the settings mark in combat leaves the popup exactly as it was
- popup header: every mark carries its tooltip, settings' own words and the close's Close
- popup header: the settings mark is the owner's Mark, so it rests in icon.tint and lights text.link
- popup header: the close mark runs dismissPopup, out of combat a real hide
- popup header: the close mark in combat soft-hides and writes nothing protected
- popup header: the lock mark draws unlock and offers to lock while the popup is unlocked
- popup header: a popup first shown locked builds its lock mark locked
- popup header: the lock mark's click runs SlashToggleLock and repaints from the profile
- popup header: the lock mark's recorded art follows its face (WidgetsHeader 3 SetArt)
- popup header: a mark whose SetArt places nothing still repaints its face
- popup header: a click under the pointer re-shows the lock mark's tooltip with the new words
- popup header: the lock mark follows the row whichever surface writes it
- popup header: a profile switch repaints the lock mark from the incoming profile
- popup header: the lock mark is the owner's Mark and carries a hover tooltip
- popup header: with LibKa0s absent the popup builds with no marks and still closes

### test_frame_tooltip.lua (10)

- teleport tooltip: a body element, it opens right of the popup, top level with the button
- teleport tooltip: without room on the right it opens left of the popup
- teleport tooltip: PlaceOr's body placer is PlaceBeside, with the button and the popup as its group
- teleport tooltip: unreadable geometry attaches it centered above the button, never the cursor
- teleport tooltip: with the Tooltip major absent it is still attached above, never the cursor
- teleport tooltip: the leave hides it
- teleport tooltip: the placer is Tip.PlaceOr, a body element beside the popup
- teleport tooltip: a tooltip that grows after Show is re-placed while the button owns it
- teleport tooltip: the leave leaves a tooltip another frame owns
- teleport tooltip: no cursor or corner anchor in the addon's own placing code

### test_frame_timing.lua (6)

- timing: the first popup open writes one [TIMING] line marked (first), with its parts
- timing: a re-show writes its own line without (first), and the count grows
- timing: the counts are kept with logging off, and no line is written
- timing: the test-mode start is timed as a popup open
- timing: the diagnostics report carries the timing section
- timing: the long-frame watch is never armed, even with logging on

### test_panel.lua (43)

- panel: OnEnable registers the parent category and the General subcategory
- panel: the parent category is added to the AddOns list
- panel: Register is idempotent — a second call registers nothing more
- panel: a registration taken in combat is parked and lands at PLAYER_REGEN_ENABLED, with no second host call
- panel: a login taken in combat is parked and lands at combat end, with no second registration
- panel: registration validates the schema
- panel: both panels start hidden
- panel: registration creates no AceGUI widgets
- panel: OnShow itself builds nothing; the deferred hop does
- panel: the build is one-shot across repeated shows
- panel: two OnShows before the hop runs still build only once
- panel: the Defaults button is built lazily, on the General page only
- panel: clicking Defaults raises the confirmation popup rather than resetting
- panel: confirming the popup restores defaults
- panel: the reset dialog is not registered before it is needed (taint)
- panel: in combat the reset press opens no popup and the library says why, once
- panel: a popup opened before combat and accepted in it resets nothing
- panel: both reset presses go through the one combat-gated opener
- panel: the Debug console renders as an ordinary Master controls checkbox
- panel: ticking Debug console shows the window without touching db.profile
- panel: unticking Debug console hides the window
- panel: opening the console while General is OPEN moves the checkbox
- panel: re-opening General re-syncs the Debug console checkbox
- panel: ticking a checkbox writes through to db.profile
- panel: a checkbox coerces its value to a real boolean
- panel: releasing the slider writes through to db.profile
- panel: the slider snaps its committed value to the schema step
- panel: unticking Enable fires the master-switch onChange
- panel: rendering registers one refresher per rendered widget
- panel: a re-render REPLACES the refresher list rather than growing it
- panel: a /wg set re-syncs the open widget
- panel: RestoreAllDefaults re-syncs every open widget once
- panel: a throwing refresher does not abort the remaining ones
- panel: the scroll container is patched to always show its scrollbar
- panel: the patch is one-shot per widget
- panel: releasing the widget restores AceGUI's stock behavior
- panel: the landing page lists one row per slash command
- panel: the landing page shows the TOC Notes line
- panel: the landing page renders the Slash Commands heading and the logo
- panel: the landing logo path is built from the folder this copy loaded from
- panel: the landing page adds logo, notes, heading and command rows in that order
- panel: a dirty landing page re-renders in place instead of stacking a second copy
- panel: the landing page is drawn by the library's BuildLandingPage, logo and commands

### test_panel_rows.lua (29)

- panel: every schema row renders a widget, on its own tab
- panel: the strip draws one tab per schema group, in declaration order
- panel: bool rows render checkboxes, number rows sliders, enum rows dropdowns
- panel: widgets open showing the current profile value
- panel: the slider inherits its bounds and step from the schema row
- panel: a tabbed page draws its group names as TABS, never as headings
- panel: a mixed tab draws its SUBGROUPS as headings (options-ui-§7)
- panel: no subgroup heading repeats its own tab's name
- panel: paired rows get half width, solo rows go full width
- panel: the Notifications group renders its Test notification button
- panel: the Master controls tab closes with the reset button PAIR
- panel: Reset all settings raises the confirmation, it does not reset on the click
- panel: Reset position drops the stored point and re-anchors
- panel: the Test notification button runs the same path as /wg test notify
- panel: a throwing button onClick is caught, not propagated
- panel: the Notifications tab declares the join flow in print order (WHA-L01..L04)
- panel: the delay leads Notifications unheaded, the one governing row (U-05b)
- panel: the join-flow rows are sentence case and say what they wait on (WHA-L05..L07)
- panel: the delay and size sliders name their units (options-ui-§21, WG-OC3)
- panel: one noun per output -- chat summary, group info popup (WHA-L06, L09, L13, L15)
- panel: every Notifications tooltip states its row's own default (options-ui-§32)
- panel: the ten dependent tooltips end on their parent, exactly (options-ui-§21, SR 2026-12-09)
- panel: the eight line toggles gray out while Print to chat is off (options-ui-§22, SR 2026-12-09)
- panel: the composed rows name the popup through `notes`, never a host rewrite (WHA-L11, L17)
- panel: Master controls draws no Sim mode row, because WhatGroup has no simulation (R6-RV2)
- panel: the Test notification button names its run and its preview (WHA-L08)
- panel: the header Defaults tooltip is the library's Reset all settings wording (WHA-L12)
- panel: a General tab left and clicked back is re-shown, its widgets kept (LibKa0s#160)
- panel: a kept General tab re-reads a value written while another tab showed (LibKa0s#160)

### test_skinsetup.lua (23)

- skin seam: the owner is the folder name, registered at file load, and NS.Skin is its facade
- skin seam: the read answers Ka0s Default before the profile store exists
- skin seam: the owner tokens draw today's exact pixels under Ka0s Default
- skin seam: each owner token follows its library role token under another skin
- skin seam: the skin keys default to Ka0s Default, with the picker unseen
- skin seam: the profile default and the pre-store read are the library's DefaultSkin()
- skin seam: every skin key is a skip-render row on the Appearance tab
- skin seam: the skin row's values are every registered skin, in the library's order
- skin seam: /wg set refuses an unknown skin and applies a registered one live
- skin seam: the write seam writes every half through Helpers.Set, never the profile directly
- skin seam: OnInitialize applies the profile's skin right after the store exists
- skin seam: a profile switch, copy or reset re-applies the incoming profile's skin live
- skin seam: a profile event re-applies the stored overrides and Scope too
- skin seam: the General strip carries the library's Skin tab before Keybindings
- skin seam: the popup's window edge is painted for this owner
- skin seam: the TOC loads the seam before the schema and lists EllesmereUI as optional
- skin seam: the host copy of Ka0s Default equals the library's, token for token
- skin seam: without the library the facade answers Ka0s Default and applies nothing
- skin seam: the degraded Escape wraps text as the live facade does
- skin notice: repeated combat asks arm one AceTimer retry, which asks again
- skin notice: the retry stops once the ask no longer answers combat
- skin notice: NS.HideSkinPicker puts out the armed retry
- skin notice: stood down, the ask records only, answers standdown and arms nothing

### test_skin_outline.lua (10)

- outline: a fresh profile stores HUD text only, the library's default
- outline: the schema row offers the library's three modes, in its order
- outline: the write seam stores media.outline, and leaves it alone when it is nil
- outline: another addon's copy reaches the store through WriteChoice
- outline: the row's write applies the mode live
- outline: /wg set refuses a mode the library does not know
- outline: OnInitialize applies the stored mode
- outline: a profile event applies the incoming profile's mode
- outline: a stored mode the library does not know applies its default
- outline: without the skin engine the apply is a quiet no-op

### test_skin_picker.lua (34)

- skin picker: pickerSeen defaults to false, a skip-render row on the Appearance group
- skin picker: the spec names this owner, its seams, General's Skin tab and the eye
- skin picker: an unseen profile shows it; a seen one does not
- skin picker: it shows two seconds after login, through the addon's own AceTimer
- skin picker: a stand-down before the fuse fires cancels the login start
- skin picker: in combat a start waits for combat end, once
- skin picker: a held start is dropped by HideSkinPicker
- skin picker: never while the addon is switched off
- skin picker: a new profile and a reset profile show it again
- skin picker: the title asks for a skin and the addon's name sits above the dropdown
- skin picker: the player's close marks it seen; this addon's own hide does not
- skin picker: a profile that has seen it takes a shown picker down, unmarked
- skin picker: a pick previews, unsaved; Apply saves it and marks the picker seen
- skin picker: the close control puts the stored skin back and saves nothing
- skin picker: the gear saves the pick and opens General on its Skin tab
- skin picker: opened over a hidden popup, it turns test mode on and stays in front
- skin picker: the eye toggles test mode off and on, dimming and lighting
- skin picker: closed by apply, test mode the picker turned on goes off
- skin picker: closed by close, test mode the picker turned on goes off
- skin picker: closed by escape, test mode the picker turned on goes off
- skin picker: closed by gear, test mode the picker turned on goes off
- skin picker: closed by hide, test mode the picker turned on goes off
- skin picker: the eye turned off then closed with no change leaves test mode off
- skin picker: test mode already on at open is left on, and the eye's off is put back
- skin picker: a real popup already shown is left alone, before and after
- skin picker: the eye over a real popup, then the close, gives the real popup back
- skin picker: a profile reset shows it over the hidden popup and enters test mode
- skin picker: Reset all settings re-offers it after the session sweep, so its test mode stays on (RV130-SF-1)
- skin picker: a refused enter in combat moves nothing, and the close undoes nothing
- skin picker: a real popup the eye covered and combat ended is not shown by a later eye
- skin picker: a profile switch with a preview pending wears the new profile's skin
- skin picker: a switch to an unseen profile starts a fresh showing, the old preview dropped
- skin picker: the stand-down with a preview pending puts the old skin back, unseen
- skin picker: degraded, there is no picker and nothing raises

### test_skin_verb.lua (7)

- skin verb: the row sits right after config, with the library's help words
- skin verb: /wg skin shows the picker on a profile that has closed it
- skin verb: the real picker comes up whatever pickerSeen says
- skin verb: NS.RunSkinVerb hands O.SkinVerb this addon's first-run spec
- skin verb: in combat every call prints the library's gray line and shows nothing
- skin verb: refused while the addon is disabled, and no picker shows
- skin verb: without LibKa0s the verb prints the library-absent line

### test_skin_tools.lua (5)

- skin tools: the Test notification button is painted for this owner, past the raw handle
- skin tools: under Ka0s Default the button paints like every skin's
- skin tools: the Scope's Ignore settings panel (the default) leaves the button stock
- skin tools: the Profiles page paints the tree AceConfigDialog drew, after every Open
- skin tools: the debug console and its copy window are painted for this owner

### test_profiles.lua (20)

- profiles: the page registers this db's AceDBOptions table, as the LAST subcategory
- profiles: the page has no Defaults button
- profiles: without any one of the three libraries the page opts out
- profiles: nothing is built until the page is first shown, then the dialog fills a SHOWN container
- profiles: a switch made elsewhere re-draws an OPEN Profiles page into the same container
- profiles: a switch while the page is HIDDEN re-draws it on its next show
- profiles: a page first shown in combat draws nothing, then draws once at combat end
- profiles: a switch logs ONE [Profile] line naming the incoming profile (debug-logging-§10)
- profiles: a switch, a copy and a reset each forget unsaved settings text before the refresh
- profiles: a switch re-applies the popup's size, scale and alpha from the incoming profile
- profiles: a switch to a profile whose visibility is 'never' takes an open popup off screen
- profiles: switching to a disabled profile stands the addon down, and back brings it up
- profiles: the Reset all settings tooltip says it is Profiles -> Reset Profile
- profiles: ONE named veto keeps the Profiles page and every profile row out of the reset walk
- profiles: /wg resetall resets the active profile and leaves the list and the other profile alone
- profile verb: bare `/wg profile` lists the profiles, the current one marked
- profile verb: `/wg profile <name>` switches to an existing profile and runs the handler
- profile verb: an unknown name is refused, and no profile is created
- profile verb: surrounding quotes are stripped, case and inner spaces kept
- profile verb: a switch in combat is refused and nothing moves

### test_testmode.lua (54)

- testmode: bare /wg test toggles test mode, and the checkbox follows
- testmode: /wg test on|off sets it, and repeating either changes nothing
- testmode: /wg test in combat is refused with one line and leaves it off
- testmode: /wg test with an unknown word prints usage and changes nothing
- testmode: the COMMANDS row describes the mode and the notify sub-word
- testmode: the Test mode row is composed right after the Debug console, on its own line
- testmode: the row's tooltip is this addon's, not the composer's generic one
- testmode: it is session-only and never reaches db.profile
- testmode: ticking the box shows the popup with placeholder content, pendingInfo untouched
- testmode: with no capture at all, it still shows the placeholder and leaves pendingInfo nil
- testmode: it shows the popup whatever General visibility and Open Automatically say
- testmode: unticking hides the popup and puts the real capture back
- testmode: the popup's Close button ends test mode and unticks the box
- testmode: ESC ends test mode and unticks the box
- testmode: the lock is honored while it is up
- testmode: test mode shows the amber strip under the title bar, and every end hides it
- testmode: the strip's right-click ends test mode and unticks the box
- testmode: the strip is built on test mode's first start, not with the popup (AT-SF-1)
- testmode: a load with no Widgets library marks test mode in the title
- testmode: the one-shot preview wears the amber strip naming the preview, and every end hides it
- testmode: the preview strip comes back with an alpha re-show in combat, no protected write
- testmode: a test-mode start over a preview swaps the strips, never both
- testmode: the preview strip is built on the first preview, never by test mode or a real show
- testmode: the preview strip's right-click ends the preview
- testmode: a one-shot preview on a load with no Widgets library marks the title
- testmode: a start in combat from the checkbox is refused by the library's lock, box unticked
- testmode: combat starting ends it, says so once, and unticks the box
- testmode: combat with test mode off prints nothing about it
- testmode: Reset all settings ends it
- testmode: the reset sweep's default write while it is off leaves it off, silently
- testmode: /wg test notify is the one-shot notify + popup flow, and ends test mode
- testmode: /wg test notify previews without replacing the real capture
- testmode: the preview is one-shot under ESC and the launcher's Show window too
- testmode: a preview asked for in combat lands as the preview at combat end
- testmode: a preview the gate hides in a fight is dropped, not brought back at combat end
- testmode: a preview the gate hides with no real capture leaves nothing withheld
- testmode: /wg show ends it and shows the real capture
- testmode: the join popup does NOT end it; the capture waits for the chat link
- testmode: /wg test sparse holds the sparse sample
- testmode: /wg test sparse while test mode is on swaps the held sample
- testmode: /wg test sparse in combat is refused, and the next start holds the default
- testmode: /wg test notify sparse prints the sparse summary
- testmode: the sparse sample is deterministic and leaves the teleport keys unresolvable
- testmode: the sparse sample shows an unknown leader, on the popup and in chat (TS3-1)
- testmode: /wg test long holds the long sample, the longest title and instance path
- testmode: /wg test notify long prints the long summary
- testmode: the long sample shows the server's own playstyle text (TS3-3)
- testmode: /wg test raid holds the raid sample, its Type worked out and no teleport
- testmode: /wg test notify raid prints the raid summary
- testmode: no sample hands its synthetic activityID to the client
- testmode: the sample capture is a fresh table each time
- testmode: the sample leader is the shared set's tank, on a fictional realm (LibKa0s#87)
- testmode: without the Sim major the sample leader is Unknown, never a copied name (LibKa0s#104)
- testmode: no sample person name literal lives outside tests/ (LibKa0s#104)

### test_real_name.lua (4)

- real name: the check is live on this host, a planted line and a planted row are caught
- real name: test mode's default sample never names the player
- real name: test mode's sparse, long and raid samples never name the player
- real name: /wg test notify, the join notice and the popup, never names the player

### test_snapshot.lua (10)

- snapshot: a fresh session reports empty capture tables
- snapshot: an apply shows under byResult, and applied moves it to applications
- snapshot: the capture copy is deep, so a report cannot mutate a capture
- snapshot: notified is true only for the pendingInfo notify fired for
- snapshot: the frame accessor reports not built, and never builds the popup
- snapshot: a shown popup reports built, shown, on screen and its live point
- snapshot: a first show in combat reports the queued replay
- snapshot: a hide in combat reports soft-hidden with a Hide owed
- snapshot: the frame copy is fresh, so a report cannot edit the queue
- snapshot: every coerced frame flag is a strict boolean, built or not

### test_diagnostics.lua (20)

- diagnostics: the host identity names schema, profile, enabled, stood-down, holds, test mode
- diagnostics: always-print rows print at default, a changed row prints path = value (default)
- diagnostics: stood down, the runtime sections say so and the header shows the hold
- diagnostics: the report reads and never acts: no registration, hold, timer or save
- diagnostics: registration health names every event and the chat-link route
- diagnostics: the client's applications print beside the capture tables
- diagnostics: each client application prints the role GetApplicationInfo returns
- diagnostics: pending info prints leader, voice chat and title, and the notify timer
- diagnostics: teleport resolution names the spell, known flag, table entry and cooldown
- diagnostics: an unreadable cooldown is named, never computed on
- diagnostics: no pending group reads as such, not as an empty teleport
- diagnostics: an unbuilt popup reads `not built`, and the report never builds it
- diagnostics: a built popup prints its state, the saved point and the live point
- diagnostics: the launcher line
- diagnostics: a raising section costs exactly one line, and the report still ends
- diagnostics: an over-cap report ends `truncated`, then the end marker
- diagnostics: a secret-like pending value degrades in place instead of raising
- diagnostics: with logging off, the enable ack then one localized chat line names the count and Copy
- diagnostics: with logging already on, exactly one chat line names the count and Copy
- diagnostics: without LibKa0s-DebugLog both forms print the library-absent line, writing nothing

### test_launcher.lua (41)

- launcher: it registers at login, and the broker object IS the minimap button's
- launcher: the object is a launcher, named for the FOLDER, wearing this addon's logo
- launcher: the label is the BRAND NAME in plain text (launcher-§1)
- launcher: the label is NOT wired to the TOC Title
- launcher: the name is the FOLDER this copy loaded from, not a hand-typed literal
- launcher: Register is idempotent -- a second call builds no second button
- launcher: the icon file exists and is an uncompressed 32-bit TGA
- launcher: the TOC's IconTexture is the same file the object wears
- launcher: LEFT-click opens the settings panel, and never the popup
- launcher: LEFT-click opens the panel while disabled too, with no refusal line
- launcher: RIGHT-click opens a menu titled with the label, with all four entries in order
- launcher: the Enabled entry runs the /wg disable|enable body, ack and all
- launcher: the Locked entry runs `/wg set locked toggle`, the Lock frame row's write
- launcher: the Test mode entry runs the bare /wg test body
- launcher: the Show window entry toggles the group popup through WhatGroup:ToggleFrame
- launcher: a Show window dismissal ends test mode, as the Close button does
- launcher: Bindings.xml carries one CLICK binding on the toggle button, no default, no Lua
- launcher: the binding button is plain, named, hidden and registered for the down edge
- launcher: the binding labels are the brand and the localized action
- launcher: a key press runs the Show window handler, once per press
- launcher: a key press in combat takes ToggleFrame's combat route and makes no protected call
- launcher: while disabled only Enabled is live; the rest are grayed and call nothing
- launcher: with no MenuUtil the right click falls back to the settings panel
- launcher: the descriptor passes the four pairs to the verbs' seams, and no retired field
- launcher: the tooltip reads title, status, lock, test mode, then the two click hints
- launcher: Locked and Test mode are read on every hover, from the rows' own stores
- launcher: while disabled the tooltip still draws, with the same two click hints
- launcher: the tooltip's version is the TOC's, not the in-code constant
- launcher: there is no host tooltip hook, and the retired label's locale row is gone
- launcher: the Minimap button row is stored, global, and LibDBIcon's OWN hide key
- launcher: the row's get/set invert, and the button follows immediately
- launcher: the row's CLI path reads in its own sense
- launcher: a legacy store with hide = true reads not-shown, and nothing moves
- launcher: a button the player hid survives Reset all settings (options-ui-§12)
- launcher: a button the player hid survives the General page's Defaults button
- launcher: a button the player hid survives the Master controls reset button
- launcher: LibDBIcon's own writes into the table are not disturbed
- launcher: an install with neither broker library loads, and says so once
- launcher: with no LibDBIcon the broker plugin still registers
- launcher: the row still stores with no broker library at all
- launcher: with LibKa0s absent the seam answers honestly and the store still moves

### test_launcher_skin_entry.lua (1)

- launcher descriptor passes openSkinPicker, which runs the skin verb

### test_keybinds.lua (9)

- keybinds: Bindings.xml files every binding in the addon's own category, labeled, brand-titled
- keybinds: NS.BINDINGS is the one table, Show window first, each with a localized tooltip
- keybinds: the General strip ENDS in Keybindings, after every schema tab
- keybinds: the tab's rows are NS.BINDINGS in order, labeled with the BINDING_NAME_ text
- keybinds: a key bound through the tab is the client's key (GetBindingKey), saved to the set in force
- keybinds: a key set on the client's page shows in the tab after UPDATE_BINDINGS
- keybinds: a second key, set on the client's page, reads '<key> +1' on the one key button
- keybinds: in combat the tab refuses, and no binding is written or saved
- keybinds: the cases hand the kit their mock, never through its private field

### test_lifecycle.lua (49)

- lifecycle: the addon exposes no public global (WG-01)
- lifecycle: NS IS the addon object (AceAddon mixes into the namespace)
- lifecycle: earlier files' fields survive NewAddon
- lifecycle: the shared chat prefix is the cyan [WG] tag
- lifecycle: NS.Print, WhatGroup._print and NS.Util.print are one seam
- lifecycle: debug state is session-only and starts off
- lifecycle: OnInitialize builds the db from the schema defaults
- lifecycle: OnInitialize registers both slash verbs
- lifecycle: OnEnable registers the two capture events
- lifecycle: no events are registered before OnEnable
- lifecycle: OnEnable seeds wasInGroup from the current roster state
- lifecycle: the ApplyToGroup hook installs at file load
- lifecycle: the ApplyToGroup hook routes into the capture pipeline
- chat link: the details link is Blizzard's addon link type, addon:WhatGroup:show
- chat link: a click through SetItemRef opens the popup and never reaches the ItemRef fallthrough
- chat link: a shift-click opens the popup and never reaches HandleModifiedItemClick
- chat link: a stale link prints the hint, opens nothing and never reaches the fallthrough
- chat link: another addon's addon: link is not ours
- chat link: an item link goes to the ItemRef tooltip, not to us
- chat link: the SetItemRef callback registers at file load, exactly once
- lifecycle: disable drops the SetItemRef callback and enable restores exactly one
- chat link: degraded (no EventRegistry) falls back to the WhatGroup: link and the post-hook
- chat link: degraded (no LinkTypes.AddOn) falls back to the WhatGroup: link and the post-hook
- chat link: the degraded post-hook ignores links that aren't ours
- chat link: the degraded post-hook ignores a non-string link argument
- lifecycle: joining a group with a capture waiting fires the notify
- lifecycle: a roster tick while already grouped is not a transition
- lifecycle: leaving the group wipes the capture
- lifecycle: leaving the group cancels an in-flight notify
- lifecycle: a roster tick while solo keeps an outstanding application's capture
- lifecycle: a roster tick while solo still clears a stale accepted capture
- lifecycle: leaving the group wipes outstanding applications too
- lifecycle: rejoining after a leave fires a fresh notify
- lifecycle: the retail ordering (ROSTER before inviteaccepted) still notifies
- lifecycle: InitSummary reflects live runtime state
- lifecycle: InitSummary is safe before the db exists
- lifecycle: /wg config opens the parent settings category
- lifecycle: /wg config is refused during combat (options-ui-§2)
- lifecycle: a login taken in combat registers the panel at combat end
- lifecycle: /wg test notify previews a synthetic capture through the full flow
- lifecycle: /wg test notify refuses while the master switch is off
- lifecycle: the panel Test button previews in chat only while the addon is disabled
- lifecycle: /wg test notify fires immediately, without the notify delay
- lifecycle: /wg show opens the popup when a capture exists
- lifecycle: /wg show with no capture prints a hint and opens nothing
- lifecycle: /wg reset <path> resets one setting, with no confirmation
- lifecycle: a bare /wg reset explains the change rather than resetting or erroring
- lifecycle: /wg resetall asks for confirmation rather than resetting outright
- lifecycle: /wg resetall and the Defaults button share one OnAccept body

### test_debuglog.lua (72)

- debuglog: FONT_MONO points at the library payload's JetBrains Mono TTF
- debuglog: the console renders in the vendored TTF when the client can fetch it
- debuglog: a TTF the client cannot fetch falls back to a Blizzard font (debug-logging-§2)
- debuglog: FormatPlain wraps the tag in brackets, single-space separators
- debuglog: FormatPlain tolerates a nil tag
- debuglog: FormatColored colors timestamp + tag; pipe and content default
- debuglog: /wg debug on enables session state
- debuglog: /wg debug off disables session state
- debuglog: /wg debug (no arg) toggles the window, not the state
- debuglog: header toggle click flips debug state
- debuglog: enabling writes a '[Debug] logging enabled' console line
- debuglog: enabling debug appends the [Init] session summary after the bracket (debug-logging-§5)
- debuglog: [Init] fires only on enable, not on disable (debug-logging-§5)
- debuglog: disabling still appends a '[Debug] logging disabled' line
- debuglog: NS.Debug survives an unsafe format arg without raising (WG-22)
- debuglog: NS.Debug is a no-op (no console write) when debug is off
- debuglog: debug-logging-§11 scrollbar + line-counter sync is a safe no-op under the mock
- debuglog: settings change logs one [Set] line at the write seam (debug-logging-§10)
- debuglog: RestoreAllDefaults logs one [Set] reset profile line counting the rows it changed (debug-logging-§10)
- debuglog: RestoreAllDefaults on a pristine profile counts 0 rows (debug-logging-§10)
- debuglog: a profile reset from outside the helper is logged once, without a count (debug-logging-§10)
- debuglog: the library's page reset is one [Set] line counting the rows it changed (debug-logging-§10)
- debuglog: an all-default page reset logs 0 rows, not a line per row (debug-logging-§10)
- debuglog: the bulk bracket adds no line when the act reset the profile (debug-logging-§10)
- debuglog: a nested bracket logs once, at the outermost close, with the summed tally (debug-logging-§10)
- debuglog: a nested bracket that reset the profile silences the outer line (debug-logging-§10)
- debuglog: a bracket that closes on an error still logs its tally and unmutes (debug-logging-§10)
- debuglog: a write that raises inside a bracket is not counted (debug-logging-§10)
- debuglog: a profile reset that raises logs one marked line and re-raises (debug-logging-§10)
- debuglog: a profile reset that raises leaves no count for a later reset (debug-logging-§10)
- debuglog: a profile reset inside an open bracket silences the bracket (debug-logging-§10)
- debuglog: a profile copy logs one [Set] copied line naming the source (debug-logging-§10)
- debuglog: InitSummary leads with the debug-logging-§5 identity fields, then runtime state
- debuglog: enable ack is color-coded green/red matching the header (debug-logging-§5)
- debuglog: pin — a vanished search result logs the [Capture] nil line
- debuglog: pin — an apply logs the [Apply] captured line
- debuglog: pin — every application status logs the [LFG] appID/status line
- debuglog: pin — an accepted invite with a capture logs the [Invite] line naming it
- debuglog: pin — an accepted invite with no capture logs the [Invite] no-capture line
- debuglog: pin — a roster transition logs the [Roster] line
- debuglog: pin — the details link logs the [ChatLink] click line
- debuglog: pin — an accepted invite with nothing pending logs the [Notify] skip line
- debuglog: pin — a scheduled join notify logs the [Notify] scheduling line
- debuglog: pin — a wipe with a reason and something in flight logs the [Capture] wiped line
- debuglog: pin — /wg test notify logs the [Test] preview line
- debuglog: pin — showing a capture logs the [Frame] popup-shown and teleport lines
- debuglog: pin — showing with no capture logs the [Frame] fallback and nil teleport lines
- debuglog: pin — a show the visibility gate withholds logs the [Frame] not-shown line
- debuglog: pin — unticking test mode logs the [Test] off line with its reason
- debuglog: pin — standing down logs one [Lifecycle] line naming the holds, the library's
- debuglog: pin — standing back up logs the library's [Lifecycle] stood-up line, once
- debuglog: pin — an apply while stood down logs the [Apply] refusal naming the guard
- debuglog: pin — a join with notify.enabled off logs the [Notify] skip naming the row
- debuglog: pin — an accepted invite before the roster says grouped logs the [Notify] skip
- debuglog: pin — the second path to reach a join logs the [Notify] already-notified skip
- debuglog: pin — a fired notify with frame.autoShow off logs why no popup opened
- debuglog: pin — an 'applied' status with nothing captured logs the [LFG] no-pair line
- debuglog: pin — a raising GetApplicationInfo logs its message once, not once per event
- debuglog: a caught error logged while debug was off is still logged once it is on
- debuglog: pin — a show deferred by combat logs its hold, and the combat-end edge its flush
- debuglog: pin — a stand-down drops held work with a line, so the hold is answered
- debuglog: pin — a combat edge that moves the popup logs one [Frame] transition line
- debuglog: pin — Close pressed in combat logs the owed Hide, and combat end its settling
- debuglog: quiet — combat edges that change nothing add no line (debug-logging-§9)
- debuglog: quiet — the cooldown ticker adds no line while the cooldown only counts down
- debuglog: quiet — one open logs its teleport state once, not once per configure
- debuglog: a cooldown that runs out under an open popup logs the new teleport state
- debuglog: pin — a size or scale change refused in combat says so
- debuglog: pin — /wg show with nothing captured logs its refusal
- debuglog: pin — test mode refused in combat logs the guard
- debuglog: the [Init] line names the degraded chat-link route, and only there
- debuglog: pin — the degraded chat link clicked while stood down logs the refusal

### test_debug_coverage.lua (14)

- debug coverage: with logging off, four event lines turn no value into text (debug-logging-§4)
- debug coverage: with logging on, the same four lines read as before
- debug coverage: a secret application id reaches the dropped-capture line as <secret>
- debug coverage: deleting a profile logs one [Set] line naming it, and reloads nothing
- debug coverage: an activity the client has no data for says so; a known one does not
- debug coverage: a known teleport the client gives no name for says the button is not armed
- debug coverage: an accepted invite names the role it captured, nil when there is none
- debug coverage: the report names every source of the role, the type and the playstyle
- debug coverage: a sparse capture reports what is absent, and no capture has no role line
- debug coverage: secret values in the role line degrade in place
- debug coverage: stood down, the pending and teleport sections say the state was released
- debug coverage: the popup key refused while stood down logs the holds and opens nothing
- debug coverage: a declined open says not shown, with its reason, and never shown
- debug coverage: a normal open, a preview and test mode each say shown exactly once

### test_library_lines.lua (8)

- library lines: an unknown verb writes the library's [Cmd] refusal, once
- library lines: a feature verb refused by the disabled gate is one [Cmd] line
- library lines: a set the parser refuses writes one [Cmd] line naming the path
- library lines: a profile switch refused in combat writes one [Cmd] line
- library lines: a registration parked in combat logs the park and the flush, once each
- library lines: the launcher's registration lands the first time logging is turned on
- library lines: the login migration's [Migrate] line lands the first time logging is turned on
- library lines: a caught error logged once is logged again after a Clear

### test_docmap.lua (1)

- docmap: every Tier 2 row agrees with what docs/ holds

### test_lintconfig.lua (6)

- lintconfig: .luacheckrc sets no top-level ignore
- lintconfig: .luacheckrc switches no warning class off wholesale
- lintconfig: every files[...] ignore is narrowed to a file or a name
- lint: exclude_files carries the template's frozen stores
- lint: read_globals grants no removed or unread global
- lintconfig: no source file carries a bare inline luacheck ignore

### test_doc_structure.lua (10)

- docs/ARCHITECTURE.md carries the ten sections documentation-§3 names
- every mandated hub section that has a topic doc has spilled into it
- every anchor pointing into docs/ARCHITECTURE.md resolves to a heading
- the player-facing history has the ONE home documentation-§1 allows, and no second
- README.md's top-level sections are the ones documentation-§1 names, in its order
- README.md's Reporting a bug section is the standard's text with /wg, and links nowhere
- the README's settings table is page-granular, not per-tab
- every settings tab the README sends a player to exists in the schema
- docs/smoke-tests.md carries a non-English-client section
- DEPENDENCIES.md's runtime section declares its large data (performance-§14)

### test_register.lua (1)

- every evidence id the register cites is assigned by its bundle in docs/audits/ or docs/reviews/

### test_disabled.lua (24)

- disabled 1: enabled, the addon holds a NON-EMPTY registration set
- disabled 3: the registration set is EMPTY, by count and by name
- disabled 3: the write seam is the route — the checkbox and the verb reach the same latch
- disabled: no raw frame registration exists at any point, in combat or out
- disabled 4: no timer, ticker or OnUpdate survives, and none is armed afterwards
- disabled 4: the skin notice's combat retry is canceled by the stand-down and writes nothing
- disabled 5: every frame shown while enabled is hidden, and the show ladder answers no
- disabled 6: firing every event it used to watch writes nothing, says nothing, shows nothing
- disabled 7: every reserved verb answers normally, and the bare /wg opens the panel
- disabled 7: `profile` is live — it lists while off, and a switch to an enabled profile is a way back
- disabled 7: each FEATURE verb answers exactly one refusal line and reaches no write seam
- disabled 7: under the perf hold alone each FEATURE verb answers the perf line, never the disabled one
- disabled 8: left-click opens the panel; right-click's menu grays every feature entry
- disabled 8: the Show window key press refuses by hold: the disabled line, then the perf line
- disabled 8: with LibKa0s absent the button still exists and a press refuses on the stub's line
- disabled 9: re-enabling restores the registration set exactly
- disabled 9: a setting changed WHILE DISABLED is what the rebuild reflects
- disabled 10: releasing the perf hold does NOT resurrect an addon `disabled` still holds down
- disabled 10: the other order — disabled first, perf released last
- disabled 10: the latch persists nothing
- disabled: the chat command, the panel, the db callbacks and the launcher all survive
- disabled: a profile switch that flips `enabled` is re-evaluated, both ways
- disabled: a stand-down in combat holds the protected Hide pending, and one event with it
- disabled: the owed Hide's PLAYER_REGEN_ENABLED goes through the pcalled helper, so a client that refuses the name still finishes the stand-down

### test_vendor_sync.lua (3)

- libs/LibKa0s is the LibKa0s release CLAUDE.md says this addon bundles
- tests/_kit is the test kit that shipped with that release
- the automated-test runner is recorded executable (100755)

### test_glyphs.lua (1)

- glyphs: display strings use only characters every shipped skin face draws

### test_eol.lua (2)

- eol: every tracked file carries the terminator .gitattributes declares for it
- eol: .gitattributes is line-endings-§5's canonical body for this repo kind

### test_prose.lua (16)

- prose: no authored file carries a British spelling from localization-§5's published list
- prose: the gate carries localization-§5's two lists whole, and nothing of its own
- prose self-test: the carve-out suppresses the named generated folder, and only it
- prose self-test: a path the carve-out does not name is not covered by one that looks like it
- prose self-test: a carve-out that is not a set of path strings is a failure, not a silence
- prose self-test: a TOC's file lines are read as paths, and its directives and comments are not
- prose self-test: a .pkgmeta's ignore block is read, and the keys around it are not
- prose self-test: an ignore entry covers a path exactly, by folder, and by wildcard
- prose self-test: the carve-out admits a generated dump and refuses a file the TOC loads
- prose self-test: a waiver-file exclusion meets the same two refusals as the carve-out
- prose self-test: each list is refused on the matching rule its own scan uses
- prose self-test: the scan and the refusals read the added exclusions through one reader
- prose self-test: a narrowing is refused by what it suppresses, not by how it is written
- prose self-test: the disclosure names what each entry suppressed, and says when it is bounded
- prose self-test: the seed-research, test-sim and settings-rework bundles are skipped, docs/testing.md is not
- prose self-test: a malformed waived is a failure, not a silence

### test_layout_cap.lua (13)

- layoutcap: every authored file over the 1500-line cap is named in the census
- layoutcap: no census row outlives the breach it records
- layoutcap: every over-cap census row carries one of layout-§1's three terminal states
- layoutcap: the census and the exempt set agree about which paths were exempted
- layoutcap: an empty census is written as a result rather than left standing empty
- layoutcap self-test: the parser reads the census nested under the register, and stops there
- layoutcap self-test: a census outside its register, or at the wrong level, is not read
- layoutcap self-test: an over-cap file missing from the census is reported, and an exempt one is not
- layoutcap self-test: a census row that outlives its breach is reported
- layoutcap self-test: an over-cap row that names no terminal state is reported
- layoutcap self-test: the census and the exempt set are held to naming the same paths
- layoutcap self-test: a census that states nothing is told apart from one that states none
- layoutcap self-test: the exempt set takes folders as well as paths

### test_diagnostics_contract.lua (9)

- diagnostics contract: both forms run the report
- diagnostics contract: the debug word is matched in any case
- diagnostics contract: both markers carry the brand and the end counts the report
- diagnostics contract: the report appends after what the console already holds
- diagnostics contract: the report lands with logging off and turns it on for the session
- diagnostics contract: an addon that opts out lands the report and leaves logging off (skipped: this addon keeps the default (Kit.diagnostics.enablesLogging is not false), so its report turns logging on; the case above holds it)
- diagnostics contract: with logging already on, the report writes no second enable line
- diagnostics contract: both forms run while the addon is disabled
- diagnostics contract: no other name runs the report

### test_lizard_sighted.lua (9)

- lizard sighted: every hazard lizard loses a function over is neutralized
- lizard sighted: fields, strings, comments and look-alike names come through unchanged
- lizard sighted: a method definition is rewritten to its dot form with self
- lizard sighted: no line is added or removed, CRLF included
- lizard sighted: a multi-line loop header keeps its line count
- lizard sighted: countFunctions counts the keyword, not strings, comments or longer names
- lizard sighted: listedCounts reads the per-file table, once per file
- lizard sighted: parity names every file whose counts differ, and only those
- lizard sighted: lizard lists every function of a hazard fixture once it is sanitized

### test_skin_values.lua (3)

- skin values: every host row carries its file, substring, why and a cause id or kit row category
- skin values: no typed value outside the kit's categories and the host's rows
- skin values: the check is falsifiable, a planted value of each shape is reported

### test_skin_switch.lua (26)

- skin switch: the check is falsifiable, a surface that redraws a literal is reported
- skin switch: the check is falsifiable, a bar whose texture never moves is reported
- skin switch: the popup's window changes
- skin switch: the popup's window changes with the Scope ignored
- skin switch: the popup's title bar changes
- skin switch: the popup's title bar changes with the Scope ignored
- skin switch: the popup's title changes
- skin switch: the popup's title changes with the Scope ignored
- skin switch: the title's brand span changes
- skin switch: the title's brand span changes with the Scope ignored
- skin switch: a field label changes
- skin switch: a field label changes with the Scope ignored
- skin switch: a field value changes
- skin switch: a field value changes with the Scope ignored
- skin switch: a placeholder value changes
- skin switch: a placeholder value changes with the Scope ignored
- skin switch: the Teleport label changes
- skin switch: the Teleport label changes with the Scope ignored
- skin switch: the teleport note changes
- skin switch: the teleport note changes with the Scope ignored
- skin switch: the Close button changes
- skin switch: the Close button changes with the Scope ignored
- skin switch: the teleport icon's edge changes
- skin switch: the teleport icon's edge changes with the Scope ignored
- skin switch: the Test notification button changes
- skin switch: the Profiles page's tree changes

### test_client_globals.lua (3)

- client globals: no call of a global a client lacks
- client globals: every allowlist row has a reason and a finding to excuse
- client globals: the check is falsifiable, a planted bare call is flagged for both clients

### test_toc_paths.lua (2)

- toc paths: every core/modules/settings path a TOC comment names exists
- toc paths: the check is falsifiable, a planted stale path fails and a live one passes

### test_foreverdb_loads.lua (3)

- foreverdb loads: no addon code loads ForeverDB, ForeverDB_Full or ForeverDB_Locales itself
- foreverdb loads: every allowlist row has a path, a reason and a load to excuse
- foreverdb loads: the check is falsifiable, a planted load is flagged and a comment is not

## Totals

| Suite | Cases |
|-------|------:|
| test_harness.lua | 17 |
| test_libka0s.lua | 39 |
| test_libka0s_degraded.lua | 21 |
| test_surface_parity.lua | 10 |
| test_mediasetup.lua | 14 |
| test_envsetup.lua | 10 |
| test_util.lua | 33 |
| test_compat.lua | 47 |
| test_database.lua | 12 |
| test_settings.lua | 61 |
| test_slash.lua | 67 |
| test_labels.lua | 40 |
| test_capture.lua | 43 |
| test_notify.lua | 60 |
| test_frame.lua | 64 |
| test_frame_visibility.lua | 36 |
| test_frame_fade.lua | 15 |
| test_frame_secure.lua | 7 |
| test_frame_layers.lua | 9 |
| test_frame_skin.lua | 27 |
| test_frame_header.lua | 20 |
| test_frame_tooltip.lua | 10 |
| test_frame_timing.lua | 6 |
| test_panel.lua | 43 |
| test_panel_rows.lua | 29 |
| test_skinsetup.lua | 23 |
| test_skin_outline.lua | 10 |
| test_skin_picker.lua | 34 |
| test_skin_verb.lua | 7 |
| test_skin_tools.lua | 5 |
| test_profiles.lua | 20 |
| test_testmode.lua | 54 |
| test_real_name.lua | 4 |
| test_snapshot.lua | 10 |
| test_diagnostics.lua | 20 |
| test_launcher.lua | 41 |
| test_launcher_skin_entry.lua | 1 |
| test_keybinds.lua | 9 |
| test_lifecycle.lua | 49 |
| test_debuglog.lua | 72 |
| test_debug_coverage.lua | 14 |
| test_library_lines.lua | 8 |
| test_docmap.lua | 1 |
| test_lintconfig.lua | 6 |
| test_doc_structure.lua | 10 |
| test_register.lua | 1 |
| test_disabled.lua | 24 |
| test_vendor_sync.lua | 3 |
| test_glyphs.lua | 1 |
| test_eol.lua | 2 |
| test_prose.lua | 16 |
| test_layout_cap.lua | 13 |
| test_diagnostics_contract.lua | 8 |
| test_lizard_sighted.lua | 9 |
| test_skin_values.lua | 3 |
| test_skin_switch.lua | 26 |
| test_client_globals.lua | 3 |
| test_toc_paths.lua | 2 |
| test_foreverdb_loads.lua | 3 |
| Skipped | 1 |
| **Total** | **1252** |
