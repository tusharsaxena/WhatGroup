# 02 Candidates

Sources, per Step 5: `git -C ../LibKa0s log --oneline v1.130.0..v1.130.1` (3 commits: `67f4cb8f`, `8fbfb952`, `0fb3ee3e`), the tag's `CHANGELOG.md` block v1.130.1, and the API documents. No major's minor moved (01_DELTA.md 3c), so there is no `docs/api/<Major>/` document pair to diff for `Since` markers; the one document that moved is `docs/api/testkit/version-74-docs.md`, which states "no public member moves".

## Class A: delivered on the copy, not offered

- **Kit revision 74's perf-row predicate** (`run-automated-tests.sh`, KC-AT-1): rows wider than five columns now count and table. This addon prints five columns (`docs/automated-tests/RESULTS.md:88`), which revision 74 renders byte for byte as revision 73 did, so nothing it records changes. Delivered, not offered.

## Class B: host change required

None. The v1.130.1 block names no new descriptor field, public surface, row type or seam ("No payload file changes, no major is new, and no `NEEDS_*` floor rises"; CHANGELOG v1.130.1, *Versions in this block*). Its *What a consumer owes* is the whole-folder kit copy and, for a suite pinning `KIT_VERSION` 73, a re-pin; this addon pins no revision (`tests/test_harness.lua:23-24`).

## Class C: whole-module

No major is new in this range. The majors this addon does not consume are unchanged since the v1.130.0 bundle and keep their recorded reasons (`docs/adoption-declines.md`); v1.130.1 moves none of their premises, because it moves no library file.
