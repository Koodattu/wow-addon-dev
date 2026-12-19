# Vaarattu Unit Frames

- The installed folder and TOC share the name `VaarattuUnitFrames`. The loader
  processes Libraries, Elements and Core in that order. Element files can define
  callbacks before `Core/Globals.lua` initializes the private `UUF` namespace.
- `Core/Core.lua` initializes AceDB (`UUFDB`) and spawns oUF frames. Keep saved
  profiles usable. Inspect `Core/Defaults.lua`, `Core/Config/GUI.lua` and the
  applicable element together when changing a setting.
- Check both spawn and update paths. Group frames and test frames have separate
  lifecycle code in `Core/GroupFrames.lua` and `Core/TestEnvironment.lua`.
- `Libraries/oUF_Elements` belongs to this addon. The upstream `Libraries/oUF`
  snapshot is managed by the [library updater](../docs/library-updates.md).
- Run `python -B scripts/check_vaarattu.py` from the repository root. Add focused
  Lua regressions to `tests/vaarattu-unit-frames/test_*.lua` outside the addon.
  Use the relevant simulator scenarios and inspect the resulting images for UI
  changes. In game, `/vuf` opens settings.
