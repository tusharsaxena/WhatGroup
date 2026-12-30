# Execution plan

One commit: both payloads whole from the tag, the provenance line, the prunes by the tag's `tools/prune-icons.lua`, the profile
handler's `O.DropSaveDrafts()` call with its test, the three stub members, the two loader lines, `docs/profiles.md`, the test
inventory and badge, and this bundle.

The test (`tests/test_profiles.lua`, *a switch, a copy and a reset each forget unsaved settings text before the refresh*) drives
the three real profile events and asserts one call with no argument, before the refresh. It was run without the call first and
failed: `switch (expected drop0,refresh, got refresh)`.
