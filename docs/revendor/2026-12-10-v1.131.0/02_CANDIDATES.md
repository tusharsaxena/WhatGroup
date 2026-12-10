# 02 Candidates

Sources, per Step 5: `git -C ../LibKa0s log --oneline v1.130.1..v1.131.0` (7 commits, 01_DELTA.md 3a), the tag's `CHANGELOG.md` block v1.131.0 (its three items PF-LK-01, PF-LK-02 and PF-LK-04, each with *What a consumer owes*), and the API documents of the three majors whose minor moved: `docs/api/Options/version-41.5.48.4.7.2.9.18.3.2.4.22.2.13.7.5.8.8.13.3.1.2.5.2-docs.md`, `docs/api/Perf/version-18.1.1.14-docs.md` and `docs/api/TooltipBlock/version-3-docs.md`, each against its v1.130.1 predecessor. The v1.131.0 block names no member that moves and no new `Since` surface on Options or Perf; TooltipBlock gains one optional `NewBlock` field.

## Class A: delivered on the copy, not offered

- **A skin picker closed with no choice settles the client's default skin** (PF-LK-04; OptionsSkinPicker 13, OptionsSkinPickerQueue 3). The CHANGELOG names no adopter: "nothing in code ... Every picker host takes it at the v1.131.0 re-vendor". For this addon it changes nothing a player sees: `NS.SkinChoice` (`core/SkinSetup.lua:153-157`) always answers a skin (the stored one, else `NS.DEFAULT_SKIN`), so the settle's trigger, a `get` answering no skin, never occurs (01_DELTA.md 3g). No suite asserts a close writes nothing for an empty store, and none pins either minor.
- **Perf's empty bucket table prints `(no bucket fired)`** (PF-LK-01; Perf 18). Delivered with the vendored folder; this addon wires no Perf host (declined, `docs/adoption-declines.md` first row), so no report of its own ever renders it. No suite pins an empty capture's line count.

## Class B: host change required

- **TooltipBlock `spec.perfParent`** (PF-LK-02; TooltipBlock 3; `docs/api/TooltipBlock/version-3-docs.md`, the `perfParent` row and *What changed at this version*). The CHANGELOG names its adopters: "Item Search, Loot History and Trade Craft (the three blocks with `perf`)". This addon is not named, builds no tooltip block (no `LibKa0s-TooltipBlock-1.0` lookup, 01_DELTA.md 3e), and has no perf bucket to name. Blast radius if adopted: a whole-module port, replacing the host-owned tooltip code in `modules/Frame.lua`. Recommendation: decline. Not a MUST and not an obligation the changelog places on this addon.

## Class C: whole-module

No major is new in this range. TooltipBlock is the one unconsumed major that moved; it is the class B item above, since its only change is the new field. The other unconsumed majors are unchanged and keep their recorded reasons (`docs/adoption-declines.md`).

## Owed by every consumer at this re-vendor

The v1.131.0 block's *What a consumer owes* lists, for every host: re-pin `MODULES.TooltipBlock` 2, `MODULES.OptionsSkinPicker` 12, `MODULES.OptionsSkinPickerQueue` 2 or Perf 17 where a suite pins them, and count one more line where a suite pins an empty capture's report. This addon's suite pins none of them (01_DELTA.md 3f), so nothing is owed. OptionsFlow did not move in this range (minor 4 at both tags); a headless walk of every settings tab under a recording `geterrorhandler` (05_SUMMARY.md, *OptionsFlow report check*) records no report, so no row needs fixing.
