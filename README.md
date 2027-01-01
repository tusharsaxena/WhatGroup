# WhatGroup (Retail)

![Interface](https://img.shields.io/badge/Midnight-12.1.7-purple)
![CurseForge Version](https://img.shields.io/curseforge/v/1489907)
<br>
[![License](https://img.shields.io/badge/License-MIT-orange)](LICENSE)
[![Standard](https://img.shields.io/badge/Ka0s-WoW_Addon_Standard-yellow)](https://github.com/tusharsaxena/WowAddonStandards)
[![Tests](https://img.shields.io/badge/Tests-1251%2F1251_passing-green)](docs/automated-tests/RESULTS.md)

![WhatGroup: The group you just joined, remembered after the Group Finder closes](https://media.forgecdn.net/attachments/2505/653/whatgroup-showcase-webp.webp)

WhatGroup remembers the group you signed up for through the Group Finder tool. You get accepted, you shut the LFG window, and the details are still in front of you: the group's name, the instance, the type (Mythic+, Raid, Dungeon, PvP and the rest), who's leading, and the playstyle.

It tells you twice, on purpose. A moment after you join, a chat line appears with a cyan `[WG]` tag in front and a "view details" link at the end. A popup window shows the same fields, plus a teleport button for the dungeon. You can trim the chat line down to the fields you care about. The popup always shows everything.

Retail only. The Premade Group Finder it watches is a Retail feature.

## Screenshots

**_Know the group you just joined_**

![Know the group you just joined](https://media.forgecdn.net/attachments/2505/654/whatgroup-showcase-01-jpg.jpg)

**_Every detail, one window_**

![Every detail, one window](https://media.forgecdn.net/attachments/2505/655/whatgroup-showcase-02-jpg.jpg)

**_A summary in chat, too_**

![A summary in chat, too](https://media.forgecdn.net/attachments/2505/656/whatgroup-showcase-03-jpg.jpg)

**_Nine skins, one click_**

![Nine skins, one click](https://media.forgecdn.net/attachments/2505/657/whatgroup-showcase-04-jpg.jpg)

## Usage

### Getting started

WhatGroup works from the moment it loads, with nothing to switch on, but you won't see anything until you join a group. To preview it, type `/wg test` or tick **Test mode** on the **Master controls** tab: the popup opens with a sample group under an amber strip, and you drag it by the title bar to where you want it. `/wg test sparse` uses a sample with the gaps a real listing can have: no role, no playstyle, no teleport, and an unknown leader and instance. `/wg test long` has a very long title and instance path, to check how the popup cuts them off, and `/wg test raid` is a current raid with no teleport. **Lock frame** on the same tab, the padlock in the popup's title bar or `/wg lock` stops it moving (`/wg unlock` frees it), and it never moves during a fight. `/wg test notify`, or the **Test notification** button on the **Notifications** tab, plays the chat line and the popup once, with an amber preview strip on the popup; add `sparse`, `long` or `raid` for those samples.

### The join flow

Joining a group through the Group Finder goes like this.

- Apply. Find a group in the Premade Group Finder and click **Apply**. WhatGroup notes what the listing said at that moment, so it keeps several applications apart. Groups you join from a guild or party invite aren't covered, because there's no listing to read.
- Join, and read the summary. Accept the invite and a chat line with a cyan `[WG]` tag lists the group's title, instance, type, leader, your role, the playstyle and the dungeon's teleport if it has one, and the popup opens with the same details. The role is the one the leader assigned you, else the one your application carried, else the roles you offered. Both appear at once unless you set **Notifications → Notification delay (seconds)**, and if you join mid-fight the popup waits until combat ends.
- Teleport. The popup's last row is the dungeon's teleport, a real spell button that casts when clicked. It stays gray until you've learned that teleport and while it recharges, with the time left beside it. A dungeon with no teleport skips the row.
- Close it, and bring it back. `ESC`, the **Close** button or the X puts the popup away, and the gear beside the X opens the settings. `/wg show` or the chat line's "Click here to view details" link opens it again while you're in the group. WhatGroup forgets the group once you leave.

### Notifications and master controls

The **Notifications** tab holds the whole join flow. **Notification delay (seconds)** sits at the top because it holds back both the chat line and the popup. Under **Chat summary**, **Print to chat** turns the chat line on or off, and the checkboxes below it pick its lines. Under **Popup window**, **Open on join** does the same for the popup, with **Width (px)** and **Height (px)** below it. Both sizes are multiplied by **Master scale** on **Master controls**, so if the popup isn't the size you set, that slider is why. **Master controls** also holds **Master opacity**, **General visibility** (Always, Only in combat, Only out of combat or Never) and **Reset position**, which puts the popup back where it started.

### The minimap button and key binding

The minimap button opens Settings on a left-click. Its right-click menu turns the addon, the lock and test mode on and off, shows the popup, and opens the settings or the skin picker. Untick **Minimap button** on **Master controls** to hide it. You can also bind a key to **Toggle group popup** in Options → Keybindings → **Ka0s WhatGroup** or on the **Keybindings** tab of the addon's **General** page. No key is set until you pick one, and since the game saves it, Defaults and **Reset all settings** leave it alone. `/wg disable` switches the whole addon off until `/wg enable`. While WhatGroup is disabled, the key says so in chat instead.

### Skins and fading

The popup wears a skin, Ka0s Default to start with. The first time a profile loads, a small window asks you to pick one, and `/wg skin` brings it back any time. Choosing a skin previews it on the popup, with test mode on so there's a sample group to look at; the eye turns test mode off and on, and it goes back as it was when the window closes. **Apply** keeps your choice, and closing without it leaves the skin you had. The window also sets the font, texture and font outline and what the skin leaves alone. The **General** page's **Skin** tab has all of that too, plus EllesmereUI's look when EllesmereUI is installed and a button that gives the same skin to your other Ka0s addons. Each profile keeps its own skin.

The popup fades in when it opens and closes at once, because it holds the teleport button. The debug window and its copy window fade in and out, and the skin window fades in. The **General** page's **Window** tab turns the fade off or sets how long it takes, from 0 to 1 second. **Tool window scale** on the same tab makes the debug and skin windows bigger or smaller, from half to double size; the popup has **Master scale** for that.

Everything else is on the **Ka0s WhatGroup** page in Settings → AddOns, which `/wg` (or `/wg config`) opens, and `/wg help` (or `/whatgroup help`) lists every command.

## How the group capture works

The Premade Group Finder is the game's list of player-made groups. The game only describes a listing (its name, activity, leader and playstyle) while it sits in your search results, so WhatGroup reads it the moment you click **Apply** rather than waiting until you've joined.

Applications queue, so having four in flight at once doesn't confuse it. When an invite lands, WhatGroup matches it to the application it came from, and the details waiting for you belong to the group you actually joined. Then the chat message prints and the popup opens.

The group info doesn't outlive the session. WhatGroup drops it the moment you leave the group, which is why `/wg show` stops answering then. Your settings persist, and so does the spot you dragged the popup to. Changing zones or using your hearthstone while applications are still out doesn't count as leaving, so those applications are remembered until they're accepted, declined or time out.

## FAQ

| Question | Answer |
|---|---|
| Does this work for cross-realm or cross-faction groups? | Yes. WhatGroup reads whatever the group finder shows it, so realm, faction and category don't matter. |
| Is anything saved between sessions? | Your settings and the place you dragged the popup to. The debug console's position isn't saved, and the group info clears the moment you leave the group. |
| Does a test overwrite my real group's info? | No. `/wg test` and `/wg test notify` use a sample group and leave your real group info alone, so `/wg show` still opens it afterwards. |
| Can I delay the message and popup instead of getting them instantly? | Yes. They appear instantly by default; set a pause under **Notifications → Notification delay (seconds)** (0-10 seconds). |
| What is the **Debug console**, and how do I turn on debug logging? | `/wg debug` opens the on-screen window; `/wg debug on` starts logging into it, `off` stops it. Logging is session-only and starts off after every login. The **Debug console** checkbox only shows or hides the window; it doesn't turn logging on. |
| Why is the teleport button or teleport line grayed out or missing? | Three reasons, and the popup says which: you haven't learned the spell (`Teleport spell not learned` beside the button), you have it but it's still recharging (`On cooldown — 7h 58m 12s`, counting down, with a cooldown swipe over the icon), or that dungeon has no teleport at all, in which case the row is skipped. |
| Can I keep the chat message but hide the popup, or the reverse? | Yes. Turn off **Notifications → Open on join** to skip the popup, or **Print to chat** to skip the message. |
| Can I make the popup bigger or smaller? | Yes. **Notifications → Width (px)** and **Height (px)** range over 320-700 and 200-520 pixels (420 x 280 by default), and **Master scale** on **Master controls** scales the whole popup on top of that. |
| Are there per-character settings? | Only if you want them. Every character shares one profile until you pick another on the **Profiles** page in Settings, which can also give a character its own profile, copy one, reset one or delete one. `/wg profile` lists your profiles, and `/wg profile Main` switches to one. |

## Troubleshooting

| Symptom | Fix |
|---|---|
| The popup never appears when I join a group | Check that **Enable WhatGroup** (the **Master controls** tab) and **Open on join** (the **Notifications** tab) are both on, and that **General visibility** on **Master controls** isn't set to Never or to a combat state you weren't in. If you joined while fighting, the popup is held ("Popup deferred until combat ends.") and opens when you drop out. |
| The chat message is missing some lines | The per-line toggles under **Chat summary** on the **Notifications** tab control what the chat message includes. The popup always shows every line. |
| The chat line checkboxes are grayed out | **Print to chat** is off, so there's no chat line for them to trim. Tick it again under **Chat summary** on the **Notifications** tab. |
| I can't drag the popup | It's locked. Untick **Lock frame** on **Master controls**, click the padlock in the popup's title bar, or type `/wg unlock`. It also won't move during a fight. |
| `/wg show` says "No group info available" | The group info clears when you leave the group, so `/wg show` only works while you're still in it. Use `/wg test` to preview the popup instead. |
| The teleport button is grayed out | You haven't learned that dungeon's teleport on this character, or it's recharging (the time left shows beside it). A dungeon with no teleport has no button at all. |
| I opened Settings but can't find the toggles | `/wg config` lands on the landing page. Click **General** in the sidebar. |
| `/wg config` says "cannot open settings during combat" and nothing opens | The Blizzard settings panel can't be opened in combat. Leave combat and run it again. |
| **Test mode** turned itself off | It ends when a fight starts, when you close the popup, and when you ask for the real one (`/wg show`, `/wg test notify`, or the chat link). If the skin window turned it on, closing that window turns it off again. It also won't start during combat. Joining a group while it's on doesn't end it; click the chat link to see that group. |
| I ticked **Debug console** but no debug output shows up | That checkbox only shows or hides the window. Turn logging on with `/wg debug on`, or the **Debug: OFF** button inside the window itself. Logging always starts off after a login or `/reload`. |
| Something looks wrong and I want to report it | Follow [Reporting a bug](#reporting-a-bug) below. |

## Reporting a bug

- Type `/wg debug on` and reproduce the bug.
- Type `/wg diagnostics`.
- If the debug window isn't open, open it with `/wg debug`. Press **Copy**, copy the entire output, and include it with your bug report.

The report is added after the debug trace in the same window, so one copy carries both.

## Issues and feature requests

Bugs, feature requests and planned work are tracked in the [GitHub issues](https://github.com/tusharsaxena/WhatGroup/issues). Please file new reports there rather than as comments, since that list is the addon's whole backlog.

## Version History

| Version | Date | Highlights |
|---|---|---|
| 2.3.0 | 2027-01-02 | - Added a Group checkbox under Notifications > Chat summary, so the line with the listing's title can be turned off like the others. It starts on<br>- Added a Tool window scale slider to the General page's Window tab. It sizes the debug console, its copy window and the skin picker, from half to double size<br>- Added `/wg test raid`, which shows the popup with a sample raid that has no teleport. `/wg test notify raid` plays the chat line and popup once for the same group<br>- Setting tooltips on the Master controls, Notifications and Window tabs now state the default, and "Delay after joining (seconds)" is now called "Notification delay (seconds)" |
| 2.2.0 | 2026-12-26 | - The popup's title stays whole and centered on its title band, clear of the lock, settings and close marks, in every skin<br>- The General settings page keeps each tab as you left it when you switch tabs, instead of drawing it again<br>- The teleport button's spell icon is trimmed a little more at the edges, like other Ka0s icons<br>- The debug console's title reads "WhatGroup" |
| 2.1.0 | 2026-12-17 | - Added a Window tab to the General page. The popup now fades in when it opens, and the tab turns the fade off or sets its in and out times, which the debug console and the skin picker follow too<br>- A long group title or instance path now ends at the popup's right edge on one line instead of running past it, and `/wg test long` shows the longest sample so you can check it<br>- Added an amber PREVIEW strip to the popup for `/wg test notify` and the Test notification button. Right-click it to end the preview<br>- Added a minimize mark to the debug console's title bar<br>- Fixed the skin picker's preview ending at once when Reset all settings offered the picker again |
| 2.0.0 | 2026-12-13 | - Added skins, so the popup can share a look with the other Ka0s addons. A picker asks the first time a profile loads, and `/wg skin`, the minimap menu or the new Skin tab change the skin, font, texture and outline later<br>- Added a padlock, a gear and a close button to the popup's title bar, `/wg lock` and `/wg unlock`, and a Toggle group popup key binding with its own Keybindings tab<br>- Merged the Chat and Popup settings tabs into one Notifications tab and renamed several settings<br>- Added an amber strip that marks the popup in test mode, and `/wg test sparse` for a sample group with no role, playstyle or teleport<br>- Fixed WhatGroup forgetting pending applications after a zone change, fixed the Scarlet Halls, Scarlet Monastery and Brackenhide Hollow teleports, blocked dragging the popup and resetting settings in combat, and updated for patch 12.1.7 |
| 1.6.0 | 2026-10-09 | - The popup and the chat line show the role you signed up as, with its icon; the chat line can be turned off with the Role checkbox under Notifications > Chat summary. The popup's default height goes from 260 to 280 to fit it, and a height you saved yourself is kept, so you may want to raise it<br>- A Profiles settings page, and switching profiles applies the popup's size, scale and opacity straight away<br>- `/wg profile` lists your profiles and `/wg profile Main` switches to one<br>- Joining a group in combat no longer breaks the popup's teleport cooldown, and a cooldown the game won't reveal reads "On cooldown"<br>- Test previews no longer overwrite your real group's details, and a test run while the addon is disabled prints only the chat line |
| 1.5.0 | 2026-09-27 | - A test mode for placing the popup: `/wg test` or the Test mode checkbox shows a sample group you can drag into place, and `/wg test notify` plays the chat line and popup once<br>- A minimap button, also shown in broker displays: left-click opens settings, right-click toggles Enabled, Locked, Test mode and the popup window<br>- `/wg enable` and `/wg disable`, `/wg diagnostics` for bug reports, and a bare `/wg` that opens settings<br>- The chat "view details" link opens the popup on real group joins, and Escape closes the popup even in combat<br>- A declined, timed-out or failed application no longer leaves stale group details behind, and disabling the addon switches off all its tracking |
| 1.4.0 | 2026-09-10 | - **Show** and **Close** are now combat-safe: the popup is no longer asked to hide while protected<br>- A popup you closed stays closed instead of returning on the next update<br>- The visibility gate is re-asked when combat starts and ends<br>- Each capture is paired to its own application rather than to whichever answered first<br>- Updated for game patch 12.1.0 |
| 1.3.0 | 2026-07-12 | - The Settings page now appears in the AddOns list as soon as you log in.<br>- The chat message and popup appear instantly on join (add a delay under Notifications if you prefer).<br>- New on-screen debug window, toggled with `/wg debug`; debug output no longer goes to chat.<br>- Color-coded `/wg list`, `/wg get`, and `/wg set` output.<br>- The Defaults button now performs a full, clean reset.<br>- Updated for game patch 12.0.7. |
| 1.2.0 | 2026-05-03 | - Added the Settings panel and the `/wg` slash commands.<br>- Added a teleport button to the popup, grayed out until you learn the spell.<br>- Fixed a logout error, stale notification timers, and the wrong teleport spell and playstyle showing on real group joins. |
| 1.1.0 | 2026-04-24 | - Updated for a new game patch. |
| 1.0.0 | 2026-03-19 | - Initial release: a chat message and popup whenever you join a group through the Premade Group Finder. |

## Credits

The debug console's copy, clear, minimize, expand and close marks, the skin picker's preview eye and settings gear,
the padlock in the popup's title bar and the small marks beside skinned controls come from
[Open Iconic](https://github.com/iconic/open-iconic) by Waybury, under the MIT license. Only the
icons the addon draws are shipped, with their license text beside them.
