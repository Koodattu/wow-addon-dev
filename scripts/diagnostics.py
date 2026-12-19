"""Summarize Vaarattu errors saved by BugGrabber, without evaluating Lua."""

import argparse
import re
from datetime import datetime, timezone
from pathlib import Path


FIELD = re.compile(r'^\["(message|stack|time|session|counter)"\]\s*=\s*(.*),$')
FRAME = re.compile(r'VaarattuUnitFrames/([\w./-]+\.lua)\]?:(\d+)')


def records(lines):
    entry = None
    for line in lines:
        line = line.strip()
        if line == "{":
            entry = {}
        elif entry is not None and line.startswith("},"):
            message = entry.get("message", "")
            stack = entry.get("stack", "")
            if "VaarattuUnitFrames" in message or "VaarattuUnitFrames" in stack:
                # Never print saved locals, unrelated stack frames, or account paths.
                frames = dict.fromkeys(f"{f}:{n}" for f, n in FRAME.findall(stack))
                time = entry.get("time", "?")
                if re.fullmatch(r"[0-9]{10}", time):
                    time = datetime.fromtimestamp(int(time), timezone.utc).isoformat()
                yield (time, entry.get("session", "?"), entry.get("counter", "1"),
                       message[:300], list(frames)[:8])
            entry = None
        elif entry is not None and (match := FIELD.match(line)):
            key, value = match.groups()
            entry[key] = value.strip('"').replace(r"\\", "/")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("file", type=Path, nargs="?", help="Explicit !BugGrabber.lua file")
    parser.add_argument("--limit", type=int, default=5)
    args = parser.parse_args()
    if args.limit < 1:
        parser.error("--limit must be positive")
    if args.file:
        files = [args.file]
    else:
        try:
            import winreg
            with winreg.OpenKey(winreg.HKEY_LOCAL_MACHINE, r"SOFTWARE\WOW6432Node\Blizzard Entertainment\World of Warcraft") as key:
                retail = Path(winreg.QueryValueEx(key, "InstallPath")[0])
        except (ImportError, OSError):
            parser.error("Could not locate Retail. Supply a !BugGrabber.lua file.")
        files = sorted((retail / "WTF/Account").glob("*/SavedVariables/!BugGrabber.lua"),
                       key=lambda p: p.stat().st_mtime, reverse=True)
    if not files:
        raise SystemExit("No BugGrabber saves found. Supply the saved file explicitly.")
    for index, file in enumerate(files, 1):
        with file.open(encoding="utf-8-sig", errors="replace") as stream:
            errors = list(records(stream))
        print(f"Save {index} - {len(errors)} Vaarattu error records")
        for time, session, count, message, frames in reversed(errors[-args.limit:]):
            print(f"  {time}  session {session}  x{count}  {message}")
            if frames:
                print("    " + " <- ".join(frames))


if __name__ == "__main__":
    main()
