# WoW addon development

This workspace keeps addon source, development tools and tests separate. The first
supported target is [Vaarattu Unit Frames](vaarattu-unit-frames/) for WoW Retail.

## Get started on Windows

Install Python 3.11+, Git and a MinGW GCC toolchain. With `gcc`, `tar.exe` and
`curl.exe` on PATH, run these commands from the repository root.

```powershell
python -B scripts/setup_wow.py
python -B scripts/check_vaarattu.py
```

Setup builds Lua 5.1.5 and installs Luacheck under the ignored `.wow/` directory.
The checks run offline. On Linux, install Lua 5.1 and Luacheck on PATH and run
the check command directly with Python 3.11+.

For version-matched Blizzard source, simulated screenshots, saved errors and the
project-local Codex skill, see the [development guide](docs/development.md).
The [vendored library guide](docs/library-updates.md) covers oUF maintenance.
All workflows under `.github/workflows` are manual.
