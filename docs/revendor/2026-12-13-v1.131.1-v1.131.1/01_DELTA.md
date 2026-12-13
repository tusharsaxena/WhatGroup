Delta: LibKa0s v1.131.1 -> v1.131.1 (span: v1.131.1)

Written by the v1.132.0 re-vendor (RV-WG of Ka0sAddonsCommonTasks `docs/2026-12-13-ISSUE_BATCH/`), whose 3h walk found one tag this addon vendored with no bundle:

```sh
horizon=$(ls -1 docs/revendor | sort | head -1 | cut -c1-10)   # 2026-08-25
# the audit's walk over libs/LibKa0s and tests/_kit, plus the CLAUDE.md commits that roll the line,
# minus the tags named by existing bundles (wow-revendor-libka0s 3h)
```

Output: `v1.131.1`.

- v1.131.1: vendored in `a5485ee` ("RV-1311: re-vendor LibKa0s v1.131.1"), the sim step panel's gear-over-close hotfix (SimPanelRender minor 7, LibKa0s commit `ba1af8e1`). WhatGroup builds no step panel, so nothing on screen moved here.
