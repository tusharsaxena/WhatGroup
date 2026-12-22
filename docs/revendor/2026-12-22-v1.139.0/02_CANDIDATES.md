# Candidates: LibKa0s v1.138.0 -> v1.139.0

Sources: the v1.139.0 block of the tag's `CHANGELOG.md` and the new API pages (`docs/api/Widgets/version-35.4.9.19.3.8.9.9.8.2.3.1.1.1.1.1.2.2-docs.md`, `docs/api/Options/version-43.5.48.5.7.3.10.19.6.2.4.22.4.15.8.5.8.9.15.4.1.2.6.3-docs.md`, `docs/api/Export/version-2.4.1-docs.md`, `docs/api/TooltipBlock/version-5.2-docs.md`).

## A. Delivered on the copy
- **VirtualBand never redraws inside its own pass** (WidgetsVirtualBand 2). WhatGroup draws no band, so nothing visible changes here.
- **Role fonts survive another addon's tooltip show** (TooltipBlock 5, TooltipBlockRoles 2). WhatGroup writes no tooltip block, so nothing visible changes here.

## B. Host change required
| Candidate | Evidence | Would touch | Recommendation | Blast radius |
|---|---|---|---|---|
| Pooled reorder list: kinds, heights, headings, host widgets, stepped build; `W.RowBox` | CHANGELOG v1.139.0, FU-LK-POOL | none (WhatGroup has no reorder list) | not applicable | additive |
| `O.KeepOwn` / `O.KeepDefer` for kept tab bodies | CHANGELOG v1.139.0, FU-LK-KEEP | settings pages, if one ever owned objects | not applicable (no host-owned objects on a kept page) | additive |

## C. Whole-module adoption
| Candidate | Evidence | Recommendation |
|---|---|---|
| Export major's chat send and window rows (ExportWindow 4, ExportChat 1) | CHANGELOG v1.139.0, FU-LK-163 | WhatGroup has no table view to export; not applicable |

The run's spec (`03_SPEC.md` section 2) names none of these for WhatGroup.
