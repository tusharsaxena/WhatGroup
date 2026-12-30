Delta: LibKa0s v1.149.0 -> v1.150.0

Taken from the tag (`a3048753`) by the `libka0s` step of `/dev-copilot:wow-pre-release`.

## Base

`CLAUDE.md`'s provenance line named v1.149.0 (`grep -n '[Bb]undles' CLAUDE.md`), and so did it at `7e66db4`, the last commit
that touched either payload (`git log -1 -- libs/LibKa0s tests/_kit`). The newest bundle, `2026-12-29-v1.149.0/`, states
base v1.148.0, and the line at `7e66db4^` named v1.148.0, so it needs no correction. Every tag this addon vendored since
its first bundle has a record (99 vendored, 99 recorded), so no span bundle is owed.

## Payload before the copy

`diff -rq` of the v1.149.0 tag against `libs/LibKa0s/` and `tests/_kit/`: only the undeclared icons, the voice pack and the ten
Forever files are missing here. Nothing had forked.

## Per-file minors

Read from every file in the tag's `LibKa0s.xml` and `LibKa0sForever.xml`. One moved; it is pruned here under `forever: no`.

| File | Old | New |
|---|---|---|
| `ForeverDBCreatures.lua` | 5 | 6 |

So no library file that this addon ships changed.

## Test kit

Revision 83 to 84, taken in the same commit. `degradation.lua` holds a ForeverDB stand-in's `RecipeTaught` to nil; the rest is the
revision number. No suite here calls `Kit.assertDegradation`.

## Contract changes under the majors this addon looks up

None. The one major that moved is `LibKa0s-ForeverDB-1.0`, and this addon ships no ForeverDB file. There is no `__Attach` call
outside `libs/` and `tests/_kit/`.

## Blockers

None. The icon suites (`tests/test_mediasetup.lua`) read the declared names, not the whole catalog. No suite pins
`ForeverDBCreatures` 5 or kit revision 83.

## Declarations

- **Icons:** kept. Each name is drawn by this addon (`modules/FrameLayout.lua:59-60` and `:348`: `lock`, `unlock`, `close`) or
  by the library for it (`docs/releasing.md` at the tag, *Library-drawn icons are the host's to declare*).
- **Forever:** `no.` kept. No addon file reads ForeverDB, Recipes or GatherNodes; the hits are comments and guards in
  `tests/`. The TOC loads `libs\LibKa0s\LibKa0s.xml` (line 41) and does not name `LibKa0sForever.xml`.
