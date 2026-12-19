"""Exercise a disposable copy of Vaarattu with the Windows Retail simulator."""

import argparse
import json
import os
import re
import shutil
import subprocess
import tempfile
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
LOCAL = ROOT / ".wow"
SIM = LOCAL / "sim/wow-sim.exe"
SCENARIOS = {
    "frames": "",
    "settings": 'SlashCmdList.UUF(); assert(Container and Container.frame:IsShown())',
    "party": 'addon.PARTY_TEST_MODE = true; addon:EnableTestGroupFrames("party"); assert(UUF_Party1:IsShown())',
    "raid": 'addon.RAID_TEST_MODE = true; addon:EnableTestGroupFrames("raid"); assert(UUF_RaidTest1:IsShown())',
}


def check_geometry(log):
    for frame in ("UUF_Player", "UUF_Target"):
        row = re.search(rf"^{frame} \[Button\] \((\d+)x(\d+)\).*@VaarattuUnitFrames x=(-?\d+), y=(-?\d+)",
                        log, re.MULTILINE)
        if not row:
            raise SystemExit(f"No geometry for {frame}")
        w, h, x, y = map(int, row.groups())
        if not (w and h and 0 <= x <= 1920 - w and 0 <= y <= 1080 - h):
            raise SystemExit(f"{frame} outside the viewport: {row.group()}")


def simulate(scenario):
    if not SIM.exists():
        raise SystemExit("Install wow-ui-sim with python scripts/setup_wow.py --sim")
    output = LOCAL / "screenshots"
    output.mkdir(exist_ok=True)
    with tempfile.TemporaryDirectory(dir=LOCAL) as tmp:
        session = Path(tmp)
        addons = session / "AddOns"
        stage = addons / "VaarattuUnitFrames"
        shutil.copytree(ROOT / "vaarattu-unit-frames", stage)
        # Expose the private namespace only in the simulator's temporary addon.
        with (stage / "VaarattuUnitFrames.toc").open("a", encoding="utf-8") as toc:
            toc.write("\nSimulation.lua\n")
        (stage / "Simulation.lua").write_text("local _, addon = ...; VaarattuSim = addon\n", encoding="utf-8")
        command = [SIM, "--no-saved-vars", "--addons-path", addons, "--session-wtf-path", session / "WTF"]

        def run(*args):
            result = subprocess.run([*command, *args], cwd=SIM.parent, timeout=180, capture_output=True,
                                    env={**os.environ, "WOW_SIM_NO_SOUND": "1"})
            log = result.stdout + b"\n" + result.stderr
            path = output / f"{scenario}-{args[0].strip('-')}.log"
            path.write_bytes(log)
            if result.returncode or b"[exec-lua] error" in log:
                raise SystemExit(f"Simulator failed. See {path}")
            return result

        errors = json.loads(run("lua-errors").stdout)
        if errors:
            raise SystemExit(f"Startup errors. See {output / (scenario + '-lua-errors.log')}")
        probe = f"""
            local addon = assert(VaarattuSim)
            assert(UUF_Player and UUF_Player.Health and UUF_Target and SlashCmdList.UUF)
            assert(UUF_Player:GetWidth() > 0 and UUF_Player:GetHeight() > 0)
            {SCENARIOS[scenario]}
            CreateFrame("Frame", "UUF_ScenarioPassed", UIParent)
        """
        image = session / "result.png"
        result = run("--exec-lua", probe, "screenshot", "--png", "--width", "1920",
                     "--height", "1080", "--dump-tree", "UUF_", "-o", image)
        if b"UUF_ScenarioPassed [Frame]" not in result.stdout + result.stderr or not image.is_file():
            raise SystemExit(f"Missing scenario confirmation or image. Inspect {output}")
        target = output / f"{scenario}.png"
        image.replace(target)
        check_geometry((result.stdout + result.stderr).decode(errors="replace"))
        print(f"Simulator startup and {scenario} checks passed. Inspect {target}")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("scenario", choices=SCENARIOS, nargs="?", default="frames")
    simulate(parser.parse_args().scenario)
