# WhatGroup: version, 2027-01-02

- Base: 2.2.0
- Released as: **2.3.0** (minor), in bc593da9. The owner confirmed it on 2027-01-02.
- Set by:
  - 6465b1f Settings D-1: a checkbox for the chat summary's Group line
  - e4703d6 RV-WG: re-vendor LibKa0s v1.148.0 and add Tool window scale
  - 2765128 Test mode: a raid sample, a missing leader and the server's playstyle text

The whole proposal is in the ready record: `git show bc593da9^:docs/pre-release-checklist/2027-01-02/03_VERSION.md`.

## Release notes, as they stand in the README

- Added a Group checkbox under Notifications > Chat summary, so the line with the listing's title can be turned off like the others. It starts on
- Added a Tool window scale slider to the General page's Window tab. It sizes the debug console, its copy window and the skin picker, from half to double size
- Added `/wg test raid`, which shows the popup with a sample raid that has no teleport. `/wg test notify raid` plays the chat line and popup once for the same group
- Setting tooltips on the Master controls, Notifications and Window tabs now state the default, and "Delay after joining (seconds)" is now called "Notification delay (seconds)"
