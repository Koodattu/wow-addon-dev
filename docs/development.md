# Developing WoW addons

Run commands from the workspace root. Only Vaarattu has an integrated check and
simulator suite. Other addons can share the tool installation and API reference.
Keep their load manifests, scenarios and test fixtures separate.

## Local checks

```powershell
python -B scripts/setup_wow.py
python -B scripts/check_vaarattu.py
```

Windows setup downloads checksum-pinned Lua sources and Luacheck, compiles the
interpreter with MinGW GCC and uses no global package installation. Rerunning
setup reuses verified downloads. Linux users can install `lua5.1` and `lua-check`
on Ubuntu and skip setup. Python scripts use the standard library.

The check verifies the oUF snapshot, walks TOC and nested XML references,
compiles referenced Lua files without running them, lints the addon's own
globals and control flow, then runs the Lua regressions and Python tests.
When introducing a new global, confirm its source before adding it to
[`luacheckrc`](../tests/vaarattu-unit-frames/luacheckrc).

## Codex and API research

Open the repository as a trusted Codex project. Its [WoW skill](../.agents/skills/koodattu-wow-addon-development/SKILL.md)
and `AGENTS.md` live in the checkout. For Windows with Node.js 20+ and npm,
add this entry to the local, ignored `.codex/config.toml` if needed.

```toml
[mcp_servers.wow-addon-api]
command = "cmd"
args = ["/c", "npx", "-y", "wow-addon-api-mcp@latest"]
enabled = true
```

On other platforms use `command = "npx"` and `args = ["-y", "wow-addon-api-mcp@latest"]`.
To test a local [MCP checkout](https://github.com/Koodattu/wow-addon-api-mcp),
use `command = "node"` and a single absolute path to its `src/cli.mjs` in
`args` after installing its dependencies. Check with `codex mcp get wow-addon-api`
and start a fresh session to load changed tools. VS Code has a separate workspace
entry for the published server. Neither editor is required for offline checks.

Use the MCP for API contracts, restrictions and patch comparisons. For function
bodies or XML inheritance, install the matching [UI source](https://github.com/Gethe/wow-ui-source).

```powershell
python -B scripts/setup_wow.py --source
git -C .wow/wow-ui-source rev-parse HEAD
rg -n 'CustomAuraButton' .wow/wow-ui-source/Interface/AddOns
```

The pin is Retail 12.1.7.71586. When updating it, resolve the exact target in
`list_versions` and `get_dataset_info`, change `BUILD` and `COMMIT` together in
`scripts/setup_wow.py`, then sync again. Treat the checkout as read-only.
Blizzard's use of a protected API does not establish access for addons.

## Visual checks on Windows

Install WoW Retail and the portable [wow-ui-sim](https://github.com/Osso/wow-ui-sim).
The simulator can find Battle.net installations automatically. If needed, set
`WOW_INSTALL_PATH` for the process to the game root containing `Data`.

```powershell
python -B scripts/setup_wow.py --sim
python -B scripts/simulate_vaarattu.py frames
python -B scripts/simulate_vaarattu.py settings
python -B scripts/simulate_vaarattu.py party
python -B scripts/simulate_vaarattu.py raid
```

Each run copies only Vaarattu into a disposable addon directory, uses a separate
WTF directory and disables loading saved profiles. The simulator maintains its
own Windows asset cache and installation-path preference. Initial startup can
require access to Blizzard's CDN. It does not install Vaarattu in your game.

Version 0.1.42 simulates Retail 12.1.5.70783. An older TOC can cause it to skip
the addon. To investigate an older addon, set
`$env:WOW_SIM_LOAD_OUT_OF_DATE_ADDONS = '1'` only for the test session.
The runner requires successful startup, a completed scenario and on-screen
player and target frame bounds. A hidden target can still have valid geometry.
Inspect the PNGs and logs in `.wow/screenshots/`. A failed run can leave an older
PNG behind, so check the log and timestamp before reviewing an image.

## In-game diagnostics

Use [BugGrabber](https://www.curseforge.com/wow/addons/bug-grabber) and optionally
[BugSack](https://www.curseforge.com/wow/addons/bugsack). Reproduce the issue,
then use `/reload` or log out to save the errors.

```powershell
python -B scripts/diagnostics.py --limit 5
python -B scripts/diagnostics.py 'path/to/SavedVariables/!BugGrabber.lua'
```

On Windows the first form searches Retail account saves and labels them by
number, newest file first. The reader recognizes the current line-based
BugGrabber format. It extracts matching error messages and Vaarattu stack
locations without evaluating Lua or printing saved locals. Review messages for
private content before sharing. Old sessions can describe an older addon.

[Mechanic](https://github.com/Falkicon/Mechanic) is optional. Its in-game hub
and desktop service add inspection and profiling, but the existing BugGrabber
saves suffice for this workflow. No additional in-game addon, service or command
queue is enabled by setup.

For actual client verification, check a clean profile and an existing profile,
target changes, cooldown viewer visibility, group changes and combat entry/exit.
Inspect protected-action errors, aura access, cast colours and raid performance
in the real client. Keep game data and diagnostic output out of source control.
