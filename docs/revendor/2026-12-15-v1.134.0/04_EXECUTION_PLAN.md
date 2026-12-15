# Execution plan: LibKa0s v1.133.0 -> v1.134.0

- **FF-1** (this re-vendor): both payloads whole from the tag; the `CLAUDE.md` provenance line rolled (icon declaration unchanged); the tag's `tools/prune-icons.lua` run; the two blockers (`tests/loader.lua` gains `WidgetsFade.lua`, the Options stub gains `FadeRows`); the standard refreshed to v2.133.0 (quirks block restamped); this bundle.
- **FF-2**: the Window tab, `W.RegisterFade`, the popup through the fader; characterization tests first; smoke rows; docs.
- **FF-3**: the folded marker; nothing to replace, recorded in the commit.

Gate each commit: `lua tests/run.lua`, `ka0s-bounded luacheck .` 0/0, the seed tests, the 1500-line cap.
