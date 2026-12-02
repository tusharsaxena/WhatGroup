Delta: LibKa0s v1.109.0 -> v1.113.0 (span: v1.109.0 v1.112.0 v1.113.0)

# 01 Delta (consolidated span)

Written 2026-12-01 by item RV124-WG of Ka0sAddonsCommonTasks `docs/2026-12-01-REVENDOR_LIBKA0S_V1_124/`, beside that run's own bundle `docs/revendor/2026-12-01-v1.124.0/`. This addon vendored three tags that never got a bundle of their own, and this span records them (the re-vendor command's step 3h).

## The listing

This is the standards audit's re-vendor walk, plus the CLAUDE.md commits that roll the provenance line. It ran from the repo root before this run's copy, with horizon `2026-08-25` (the store's first bundle):

```
git log --since="2026-08-25 00:00" --format=%H -- libs/LibKa0s tests/_kit
git log --since="2026-08-25 00:00" --format=%H -- CLAUDE.md   (kept where the provenance tag rolled)
  -> tag at each commit, sort -uV                                     = vendored.txt
docs/revendor/*/ folder tags (span bundles: every tag on line 1)    = recorded.txt
grep -vxF -f recorded.txt vendored.txt
```

Output:

```
v1.109.0
v1.112.0
v1.113.0
```

The commits that carried them (`git log --format='%h %s' -- libs/LibKa0s tests/_kit CLAUDE.md`):

- v1.109.0: 74e6b5e (FU-RV-WG: re-vendor, kit revision 59) and 5414c6a (re-copy of the re-cut Compat.lua and Sim.lua)
- v1.112.0: 548a0f5 (FB-RV-WG: re-vendor, kit revision 60)
- v1.113.0: 33ebd4b (FB2-WG-01: re-vendor, kit revision 60) and e344076 (FB2-WG-02: re-vendor of the re-cut tag)

v1.110.0 and v1.111.0 were never vendored here, so they are not on the span line.
