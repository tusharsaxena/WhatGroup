# WhatGroup

![WoW](https://img.shields.io/badge/WoW-Midnight_12.1.5-purple)
![CurseForge Version](https://img.shields.io/curseforge/v/1489907)
![License](https://img.shields.io/badge/License-MIT-orange)
![Standard](https://img.shields.io/badge/Ka0s-WoW_Addon_Standard-yellow)
![Tests](https://img.shields.io/badge/Tests-1181%2F1181_passing-green)

Retail only, because the Premade Group Finder it watches is a Retail feature. WhatGroup remembers the group you signed up for through the Group Finder tool. You get accepted, you shut the LFG window, and the details are still in front of you: the group's name, the instance, the type (Mythic+, Raid, Dungeon, PvP and the rest), who's leading, and the playstyle.

It tells you twice, on purpose. A moment after you join, a chat line appears with a cyan `[WG]` tag in front and a "view details" link at the end. A popup window shows the same fields, plus a teleport button for the dungeon. You can trim the chat line down to the fields you care about. The popup always shows everything.

## Screenshots

**_Popup dialog_**

![Popup dialog](https://media.forgecdn.net/attachments/1936/728/whatgroup-screenshot-01-png.png)

**_Chat message with clickable link_**

![Chat message with clickable link](https://media.forgecdn.net/attachments/1936/729/whatgroup-screenshot-02-png.png)

## Usage

WhatGroup starts working the moment it loads, and there's nothing to switch on. You won't see anything until you join a group. To preview it, type `/wg test` or tick **Test mode** on the **Master controls** tab. The popup opens with a sample group, an amber strip under its title bar so you can't mistake it for a real one, and you drag it by the title bar to wherever you want it. `/wg test sparse` swaps in a sample with the gaps a real listing can have: no role, no playstyle, no teleport and an unknown instance. **Lock frame** on the same tab stops the popup moving, and so does the padlock in its title bar or `/wg lock` (`/wg unlock` frees it again). It won't move during a fight either way. `/wg test notify`, or the **Test notification** button on the **Notifications** tab, plays the chat line and the popup once, and `/wg test notify sparse` does it with the sparse sample.

Joining a group through the Group Finder takes four steps.

- Apply. Find a group in the Premade Group Finder and click **Apply**. WhatGroup notes what the listing said at that moment, so you can have several applications out and it still knows which is which. Groups you join from a guild or party invite aren't covered, because there's no listing to read.
- Join, and read the summary. Accept the invite and a chat line with a cyan `[WG]` tag lists the instance, type, leader, the role you signed up as, and playstyle. The popup opens with the same details. The role is the one the leader assigned you if there is one, otherwise the role your application carried, otherwise the roles you offered. Both appear straight away unless you've set a pause under **Notifications → Delay after joining (seconds)**, and if you join mid-fight the popup waits until you're out of combat.
- Teleport. The popup's last row is the dungeon's teleport, and it's a real spell button, so clicking it casts. It stays gray until you've learned that teleport, and goes gray again while it recharges, with the time left beside it. A dungeon with no teleport skips the row.
- Close it, and bring it back. `ESC`, the **Close** button or the X in the title bar's corner puts the popup away, and the gear beside the X opens the settings. `/wg show` or the "Click here to view details" link on the chat line opens it again, for as long as you're in the group. WhatGroup forgets the group once you leave.

The **Notifications** tab holds the whole join flow. **Delay after joining (seconds)** sits at the top because it holds back both the chat line and the popup. Under **Chat summary**, **Print to chat** turns the chat line on or off, and the checkboxes below it pick which lines it includes; they gray out while **Print to chat** is off. Under **Popup window**, **Open on join** does the same job for the window, with **Width (px)** and **Height (px)** below it. Both sizes are multiplied by **Master scale** on **Master controls**, so if the popup comes out a different size from the numbers, that slider is why.

The minimap button opens Settings on a left-click. A right-click opens a short menu that turns the addon, the lock and test mode on and off, shows the popup, and opens the settings or the skin picker. Untick **Minimap button** on **Master controls** if you'd rather not have it.

You can also bind a key to open and close the popup. It's called **Toggle group popup**. Set it in Options → Keybindings → **Ka0s WhatGroup** or on the **Keybindings** tab of this addon's **General** page; a key set in one place shows in the other. No key is set until you pick one. The game saves the key, not WhatGroup, so Defaults and **Reset all settings** leave it alone. While WhatGroup is disabled, the key says so in chat instead of opening anything.

The popup wears a skin, Ka0s Default to start with. The first time a profile loads, a small window asks you to pick one: choosing from its list previews it on the popup, and while the popup is closed the window turns test mode on so you see the skin on the sample group. The eye turns test mode off and on, and closing the window, however you close it, puts test mode back as it was. **Apply** keeps it, while closing the window leaves the skin you had. The same window lets you swap the font and texture, set the font outline and choose what the skin leaves alone, and `/wg skin` brings it back whenever you like. The **Skin** tab of **General** has all of that too, plus EllesmereUI's look when EllesmereUI is installed and a button that gives the same skin to your other Ka0s addons. Each profile keeps its own skin.

Everything else is on the **Ka0s WhatGroup** page in Settings → AddOns, which `/wg` opens, and `/wg help` (or `/whatgroup help`) lists every command.

## How it works

The Premade Group Finder is the game's list of player-made groups. The game only describes a listing (its name, activity, leader and playstyle) while it sits in your search results, so WhatGroup reads it the moment you click **Apply** rather than waiting until you've joined.

Applications queue, so having four in flight at once doesn't confuse it. When an invite lands, WhatGroup matches it to the application it came from, and the details waiting for you belong to the group you actually joined. Then the chat message prints and the popup opens.

The group info doesn't outlive the session. WhatGroup drops it the moment you leave the group, which is why `/wg show` stops answering then. Your settings persist, and so does the spot you dragged the popup to. Changing zones or using your hearthstone while applications are still out doesn't count as leaving, so those applications are remembered until they're accepted, declined or time out.

## FAQ

| Question | Answer |
|---|---|
| Does this work for cross-realm or cross-faction groups? | Yes. WhatGroup reads whatever the group finder shows it, so realm, faction and category don't matter. |
| Is anything saved between sessions? | Your settings, plus the place you dragged the popup to. The debug console's position isn't saved. The group info itself is session-only. It clears the moment you leave the group, so `/wg show` only works while you're still in it. |
| How do I preview the popup without joining a real group? | `/wg test notify`, or the **Test notification** button in Settings, runs the chat line and popup once on a sample group and leaves your real group info alone, so `/wg show` still opens it afterwards. To keep the popup up while you move it, type `/wg test` or tick **Test mode** on the **Master controls** tab. Add `sparse` to either command to see the empty rows a real group can have. |
| Can I delay the message and popup instead of getting them instantly? | Yes. They appear instantly by default; set a pause under **Notifications → Delay after joining (seconds)** (0-10 seconds). |
| What is the **Debug console**, and how do I turn on debug logging? | `/wg debug` opens the on-screen window; `/wg debug on` starts logging into it, `off` stops it. Logging is session-only and starts off after every login. The **Debug console** checkbox only shows or hides the window; it doesn't turn logging on. |
| Why is the teleport button or teleport line grayed out or missing? | Three reasons, and the popup says which: you haven't learned the spell (`Teleport spell not learned` beside the button), you have it but it's still recharging (`On cooldown — 7h 58m 12s`, counting down, with a cooldown swipe over the icon), or that dungeon has no teleport at all, in which case the row is skipped. |
| Can I keep the chat message but hide the popup, or the reverse? | Yes. Turn **Notifications → Open on join** off to skip the popup, or **Notifications → Print to chat** off to skip the message. They work independently. |
| Can I make the popup bigger or smaller? | Yes. **Notifications → Width (px)** and **Notifications → Height (px)** move it between 320-700 and 200-520 pixels; it ships at 420 x 280. **Master scale** on **Master controls** scales the whole popup on top of that. Dragging still remembers where you left it. |
| Are there per-character settings? | Only if you want them. Every character shares one profile until you pick another on the **Profiles** page in Settings, which can also give a character its own profile, copy one, reset one or delete one. `/wg profile` lists your profiles, and `/wg profile Main` switches to one. |

## Troubleshooting

| Symptom | Fix |
|---|---|
| The popup never appears when I join a group | Check that **Enable WhatGroup** (the **Master controls** tab) and **Open on join** (the **Notifications** tab) are both on. If you joined while fighting, the popup is held ("Popup deferred until combat ends.") and opens when you drop out. |
| The chat message is missing some lines | The per-line toggles under **Chat summary** on the **Notifications** tab control what the chat message includes. The popup always shows every line. |
| The chat line checkboxes are grayed out | **Print to chat** is off, so there's no chat line for them to trim. Tick it again under **Chat summary** on the **Notifications** tab. |
| I can't drag the popup | It's locked. Untick **Lock frame** on **Master controls**, click the padlock in the popup's title bar, or type `/wg unlock`. It also won't move during a fight. |
| `/wg show` says "No group info available" | The group info clears when you leave the group, so `/wg show` only works while you're still in it. Use `/wg test` to preview the popup instead. |
| The teleport button is grayed out | You haven't learned that dungeon's teleport spell on this character, or the dungeon has no teleport. |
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

Bugs, feature requests and outstanding work are all tracked at [https://github.com/tusharsaxena/WhatGroup/issues](https://github.com/tusharsaxena/WhatGroup/issues). Please file new reports there rather than as comments. The issue tracker is the one place the project's backlog is kept.

## Version History

| Version | Date | Highlights |
|---|---|---|
| Unreleased | Unreleased | - Skins: the popup wears the same looks as the other Ka0s addons, Ka0s Default to start with. A picker asks the first time a profile loads and previews each skin on the popup, and `/wg skin`, the minimap menu or the new **Skin** tab on the General page change it any time<br>- The **Skin** tab also swaps the font and texture, sets the font outline, chooses what the skin leaves alone, takes EllesmereUI's look and copies your choice to your other Ka0s addons<br>- The popup's title bar has a padlock that locks it in place, a gear that opens the settings and an X that closes it. `/wg lock` and `/wg unlock` do what the padlock does<br>- A **Toggle group popup** key binding, in its own Ka0s WhatGroup section of the game's Keybindings and on a new **Keybindings** tab in the settings. No key is set for you<br>- Settings moved: the Chat and Popup tabs are now one **Notifications** tab, led by the delay, with the chat line's checkboxes under **Chat summary** and the popup's under **Popup window**<br>- Settings renamed: Notification Delay is **Delay after joining (seconds)**, Print to Chat is **Print to chat**, Open Automatically is **Open on join**, Width and Height are **Width (px)** and **Height (px)**, and the Test button is **Test notification**<br>- The chat line's checkboxes gray out while **Print to chat** is off<br>- Test mode marks the popup with an amber strip under its title bar, and `/wg test sparse` or `/wg test notify sparse` shows a sample with no role, playstyle or teleport<br>- The minimap button's right-click menu adds **Open settings** and **Open skin selector**<br>- The teleport button's tooltip opens beside the popup instead of over it<br>- Changing zones or hearthing while applications are out no longer makes WhatGroup forget them<br>- Scarlet Halls and Scarlet Monastery show their own teleports instead of each other's, and Brackenhide Hollow now shows its teleport<br>- The popup can't be dragged and **Reset all settings** can't be confirmed in the middle of a fight<br>- Updated for game patch 12.1.5 |
| 1.6.0 | 2026-10-09 | - The popup and the chat line show the role you signed up as, with its icon; the chat line can be turned off with the Role checkbox under Notifications > Chat summary. The popup's default height goes from 260 to 280 to fit it, and a height you saved yourself is kept, so you may want to raise it<br>- A Profiles settings page, and switching profiles applies the popup's size, scale and opacity straight away<br>- `/wg profile` lists your profiles and `/wg profile Main` switches to one<br>- Joining a group in combat no longer breaks the popup's teleport cooldown, and a cooldown the game won't reveal reads "On cooldown"<br>- Test previews no longer overwrite your real group's details, and a test run while the addon is disabled prints only the chat line |
| 1.5.0 | 2026-09-27 | - A test mode for placing the popup: `/wg test` or the Test mode checkbox shows a sample group you can drag into place, and `/wg test notify` plays the chat line and popup once<br>- A minimap button, also shown in broker displays: left-click opens settings, right-click toggles Enabled, Locked, Test mode and the popup window<br>- `/wg enable` and `/wg disable`, `/wg diagnostics` for bug reports, and a bare `/wg` that opens settings<br>- The chat "view details" link opens the popup on real group joins, and Escape closes the popup even in combat<br>- A declined, timed-out or failed application no longer leaves stale group details behind, and disabling the addon switches off all its tracking |
| 1.4.0 | 2026-09-10 | - **Show** and **Close** are now combat-safe: the popup is no longer asked to hide while protected<br>- A popup you closed stays closed instead of returning on the next update<br>- The visibility gate is re-asked when combat starts and ends<br>- Each capture is paired to its own application rather than to whichever answered first<br>- Updated for game patch 12.1.0 |
| 1.3.0 | 2026-07-12 | - The Settings page now appears in the AddOns list as soon as you log in.<br>- The chat message and popup appear instantly on join (add a delay under Notifications if you prefer).<br>- New on-screen debug window, toggled with `/wg debug`; debug output no longer goes to chat.<br>- Color-coded `/wg list`, `/wg get`, and `/wg set` output.<br>- The Defaults button now performs a full, clean reset.<br>- Updated for game patch 12.0.7. |
| 1.2.0 | 2026-05-03 | - Added the Settings panel and the `/wg` slash commands.<br>- Added a teleport button to the popup, grayed out until you learn the spell.<br>- Fixed a logout error, stale notification timers, and the wrong teleport spell and playstyle showing on real group joins. |
| 1.1.0 | 2026-04-24 | - Updated for a new game patch. |
| 1.0.0 | 2026-03-19 | - Initial release: a chat message and popup whenever you join a group through the Premade Group Finder. |

## Credits

**Open Iconic** icons, by Waybury, MIT license (<https://github.com/iconic/open-iconic>): the debug
console's copy, clear and close marks, the first-run skin picker's preview eye and settings gear,
the padlock in the popup's title bar, and the small marks LibKa0s draws beside skinned controls. Only the icons the addon draws are shipped. The icons are bundled inside the LibKa0s payload,
with their license text beside them.
