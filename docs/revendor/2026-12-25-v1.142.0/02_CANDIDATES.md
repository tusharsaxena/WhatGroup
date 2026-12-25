# Candidates: LibKa0s v1.141.0 -> v1.142.0

v1.142.0 is the library's settings coverage release: new player settings on four majors
(`CHANGELOG.md` v1.142.0 block): the call-out's opacity, tag line size and fade-out duration
(Callout 9, CalloutSettings 8), the toast's opacity and sound channel (Toast 6), the feed's opacity
(Feed 6, FeedModel 10, FeedInput 4) and the waypoint arrow's opacity (WaypointArrow 6,
WaypointArrowSettings 4).

- **Class A (delivered):** none visible. WhatGroup loads none of the moved majors.
- **Class B:** none for this addon. Every new setting sits on a major WhatGroup does not consume.
- **Class C:** `LibKa0s-Callout-1.0`, `LibKa0s-Toast-1.0`, `LibKa0s-Feed-1.0`,
  `LibKa0s-WaypointArrow-1.0`, each with its new v1.142.0 settings. Whole-module, additive.
  **Deferred** to WhatGroup's next settings coverage pass (`/dev-copilot:wow-settings-coverage`),
  per the run's instruction; not declined, so no row in `docs/adoption-declines.md` and no issue.
