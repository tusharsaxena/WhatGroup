# Automated test records

Every run of the four out-of-game suites, recorded. The normative rules are the standard's
[`automated-tests`](https://github.com/tusharsaxena/WowAddonStandards/blob/master/standards/standards/automated-tests.md)
section; this file is the local how-to.

## Running

```sh
tests/_kit/run-automated-tests.sh                            # all four, writes a bundle
tests/_kit/run-automated-tests.sh --suite complexity          # a subset
tests/_kit/run-automated-tests.sh --suite lint --suite tests --no-bundle   # the green gate; writes nothing
```

The runner is **vendored** from `LibKa0s`'s `testkit/` and is byte-identical in every Ka0s addon.
Never edit `tests/_kit/` — a kit fix goes upstream and is re-vendored, and a local patch is reverted
silently by the next re-vendor.

## What gates, and what only records

**Two checkpoints, not one** — the commit and the tag — and a suite's answer differs between them
(`testing-§6`, `automated-tests-§4`), so each row names both.

| Suite | Command | Gates the run + the commit? | Gates the tag? |
|---|---|---|---|
| `lint` | `luacheck .` | **yes** | **yes** — must be `pass` |
| `tests` | `lua tests/run.lua` | **yes** | **yes** — must be `pass` |
| `perf` | `lua tests/perf.lua` | no — recorded only | **yes** — must be `pass`; a `skip` is *not evaluated* |
| `complexity` | `bash tests/_kit/run-automated-tests.sh --suite complexity` (lizard over the kit's sighted shadow, `-L 1500`, with function-count parity; raw `lizard` is blind in Lua) | no — recorded only | **yes** — `pass` plus zero functions above CCN 15 and `blindFiles` 0 |

`perf` and `complexity` are **measured, recorded and diffed — never used to fail a run and never
used to block a commit.** A threshold that fails a run teaches everyone to reach for `--no-verify`,
after which the gate protects nothing and the habit remains. They contribute `amber`, which is a
signal rather than a stop. The **tag** is a different question: it is gated on all four suites at
`pass` plus zero functions above CCN 15 (`automated-tests-§3`, *The release gate*), judged from the
release run's `manifest.json` by `/dev-copilot:wow-automated-tests release=X.Y.Z` and answered by
`/dev-copilot:wow-release-checklist`; `/dev-copilot:bump-version` refuses without that ready result.
The runner does not judge it, and its exit code is unchanged.

**A missing tool is a skip, not a failure**, and the skip is recorded with its reason — so a green
run that measured nothing cannot be mistaken for a green run that measured everything. At the
release gate a `skip` is **not evaluated** rather than passed.

## What is here

- **`RESULTS.md`** — one row per run across all four suites, plus the current complexity watch list.
  **One file, overwritten in place**: the git history of that single path is the trend line.
- **`<YYYYMMDD-HHMMSS>/`** — one frozen bundle per run: `manifest.json`, one file per suite, and
  `ANALYSIS.md` (the write-up). Bundles are **never edited** once written and **never pruned**.

Offline perf records live in the bundle with the run that produced them. **In-game** captures cannot
be produced by a script, and this addon wires no in-game perf harness (no `perf` verb, no
`docs/perf-analysis/`; see [`../performance.md`](../performance.md) and `docs/ARCHITECTURE.md` →
`## Documented deviations`).
