"""Offline Vaarattu load, lint and regression checks. Run with Python 3.11+."""

import os
import shutil
import subprocess
import sys
from pathlib import Path

import update_libraries


ROOT = update_libraries.ROOT
ADDON = ROOT / "vaarattu-unit-frames"


def load_files(folder):
    pending = [folder / "VaarattuUnitFrames.toc"]
    seen = set()
    while pending:
        path = pending.pop()
        if path in seen:
            continue
        seen.add(path)
        if not path.resolve().is_relative_to(folder.resolve()) or not path.is_file():
            raise ValueError(f"Missing or invalid load reference: {path}")
        if path.suffix == ".lua":
            yield path
        else:
            for name in update_libraries.load_references(path.name, path.read_bytes()):
                pending.append(path.parent / name.replace("\\", "/"))


def main():
    os.chdir(ROOT)
    tools = ROOT / ".wow/tools"
    lua = shutil.which("lua", path=str(tools)) or shutil.which("lua5.1") or shutil.which("lua")
    lint = shutil.which("luacheck", path=str(tools)) or shutil.which("luacheck")
    if not lua or not lint:
        raise SystemExit("Lua 5.1 and Luacheck required. On Windows run python scripts/setup_wow.py")
    update_libraries.run(ROOT)
    sources = sorted(p.relative_to(ROOT) for p in load_files(ADDON))
    subprocess.run([lua, "-e", 'assert(_VERSION == "Lua 5.1"); for path in io.lines() do assert(loadfile(path)) end'],
                   input="".join(f"{p}\n" for p in sources), text=True, check=True)
    print(f"Verified managed libraries, load references and {len(sources)} Lua files", flush=True)
    subprocess.run([lint, "--config", "tests/vaarattu-unit-frames/luacheckrc", "-q", "--codes",
                    *[ADDON / d for d in ("Core", "Elements", "Libraries/oUF_Elements")]], check=True)
    tests = sorted(Path("tests/vaarattu-unit-frames").glob("test_*.lua"))
    for path in [Path("tests/test_aura_button_access.lua"), *tests]:
        subprocess.run([lua, path], check=True)
    subprocess.run([sys.executable, "-B", "-m", "unittest", "discover", "-s", "tests"], check=True)


if __name__ == "__main__":
    main()
