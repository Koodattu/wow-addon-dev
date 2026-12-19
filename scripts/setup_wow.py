"""Install the Windows development tools under .wow without changing PATH."""

import argparse
import hashlib
import shutil
import subprocess
import tempfile
from pathlib import Path


LOCAL = Path(__file__).resolve().parents[1] / ".wow"
BUILD = "12.1.7.71586"
COMMIT = "1b7e7107d1f403ecbffa334516e711861f8eb15e"
SIM = "wow-ui-sim-v0.1.42-windows-x86_64.zip"


def download(url, name, sha256):
    dest = LOCAL / name
    if not dest.exists():
        subprocess.run(["curl.exe", "--fail", "--location", "--silent", "--show-error",
                        "--proto", "=https", url, "--output", dest], check=True)
    if hashlib.sha256(dest.read_bytes()).hexdigest() != sha256:
        raise SystemExit(f"Unexpected checksum. Inspect {dest} before retrying.")
    return dest


def setup_tools():
    tools = LOCAL / "tools"
    tools.mkdir(exist_ok=True)
    lua = download("https://www.lua.org/ftp/lua-5.1.5.tar.gz", "lua.tar.gz",
                   "2640fc56a795f29d28ef15e13c34a47e223960b0240e8cb0a82d9b0738695333")
    with tempfile.TemporaryDirectory(dir=LOCAL) as tmp:
        subprocess.run(["tar.exe", "-xf", lua, "-C", tmp], check=True)
        sources = (Path(tmp) / "lua-5.1.5/src").glob("*.c")
        subprocess.run(["gcc", "-O2", "-o", tools / "lua.exe",
                        *(p for p in sources if p.name not in {"luac.c", "print.c"})], check=True)
    lint = download("https://github.com/lunarmodules/luacheck/releases/download/v1.2.0/luacheck.exe",
                    "luacheck.exe", "0f1c69c4d09f1ebb4d8df14c215e4553e2e639bd4cb7bf3c639b0daa6198317b")
    shutil.copyfile(lint, tools / lint.name)
    subprocess.run([tools / "lua.exe", "-v"], check=True)
    subprocess.run([tools / lint.name, "--version"], check=True)


def sync_source():
    repo = LOCAL / "wow-ui-source"
    if not repo.exists():
        subprocess.run(["git", "init", "-q", repo], check=True)
    if not (repo / ".git").is_dir():
        raise SystemExit(f"Expected a dedicated Git checkout at {repo}")
    git = ["git", "-C", repo]
    if subprocess.check_output([*git, "status", "--porcelain"]):
        raise SystemExit("Local Blizzard source has changes. Leaving it untouched.")
    head = subprocess.run([*git, "rev-parse", "--verify", "-q", "HEAD"], capture_output=True, text=True)
    if head.stdout.strip() != COMMIT:
        subprocess.run([*git, "fetch", "--no-tags", "--depth=1",
                        "https://github.com/Gethe/wow-ui-source.git", COMMIT], check=True)
        subprocess.run([*git, "switch", "--detach", COMMIT], check=True)
    if (repo / "version.txt").read_text().strip() != BUILD:
        raise SystemExit("Blizzard source build mismatch")
    print(f"Retail {BUILD} at {COMMIT}")


def setup_sim():
    archive = download(f"https://github.com/Osso/wow-ui-sim/releases/download/v0.1.42/{SIM}",
                       "sim.zip", "587324410e54d046a619ecb7c1ca7a7e29d2ae2314b899bba2b0625dc393bf29")
    sim = LOCAL / "sim"
    sim.mkdir(exist_ok=True)
    subprocess.run(["tar.exe", "-xf", archive, "--strip-components=1", "-C", sim], check=True)
    print(f"Portable Retail simulator installed in {sim}")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--source", action="store_true", help="Sync pinned Retail FrameXML")
    parser.add_argument("--sim", action="store_true", help="Install portable Retail wow-ui-sim")
    args = parser.parse_args()
    LOCAL.mkdir(exist_ok=True)
    setup_tools()
    if args.source:
        sync_source()
    if args.sim:
        setup_sim()
