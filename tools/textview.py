"""Show every scene-table message in game (debug build), with the clipping and coverage probes.
    python -X utf8 tools/textview.py [TABLE[,TABLE..]] [--jobs 2]

For each scene table (script/*.json kind scene) it reads the table's group pointer from the debug ROM at the site
tools/inventory.py found (so it follows relocation) and runs tools/debug/textview.lua from the hub state: `28 00`,
then `36 01 n` for every message, A mashed every 30 frames. Output: work/qa/textview/<table>/ (shots every 40 frames,
sheets, log with MSG n / OVERFLOW / TEXT lines). Then: python tools/overflow.py work/qa/textview/*/log.txt and
textcover.py work/qa/textview work/qa/strings.tsv (tools/tour.py --cover writes strings.tsv). Lines with {c05}/{c06}
show whatever value the hub state gives (the lint measures them at their widest)."""
import json
import os
import subprocess
import sys
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
from skill import SCRIPTS  # noqa: E402

ROM = ROOT / "build" / "zero4rr_debug.sfc"
HUB = ROOT / "work" / "states" / "hub.mss"
ENV = dict(os.environ, MESEN=os.environ.get("MESEN", str(ROOT / "tools" / "mesen" / "Mesen")))
SCALE = 1   # --scale N: N times the frame budget (a table whose messages wait on long animations)


def off(a):
    return ((a >> 16) & 0x7F) * 0x8000 + (a & 0x7FFF)


def tables():
    import inventory
    import textfit
    sites = inventory.scene_tables()
    rom = ROM.read_bytes()
    out = []
    for f in sorted((ROOT / "script").glob("*.json")):
        d = json.loads(f.read_text(encoding="utf-8"))
        if d["kind"] != "scene":
            continue
        a = sites[int(d["table"], 16)][0]["at"]
        group = rom[a + 1] | rom[a + 5] << 8 | rom[a + 9] << 16
        prof, _ = textfit.profile(d["table"], d["kind"], d["segments"])
        frames = 200
        for s in d["segments"]:
            text, _ = textfit.fit_segment(s, prof) if s.get("en") else (s["jp"], [])
            frames += 90 + 100 * (text.count("{end}") + 1)
        out.append((d["table"], group, len(d["segments"]), frames * SCALE))
    return out


def run(t):
    table, group, count, frames = t
    out = ROOT / "work" / "qa" / "textview" / table
    ranges = (ROOT / "work" / "qa" / "text_ranges.txt")
    args = [sys.executable, "-X", "utf8", os.path.join(SCRIPTS, "emu.py"), str(ROM), "--out", str(out),
            "--state-in", str(HUB), "--script", str(ROOT / "tools" / "debug" / "textview.lua"),
            "--var", f"GROUP=0x{group:06X}", "--var", f"COUNT={count}", "--mash", "30", "--frames", str(frames),
            "--shot-every", "40", "--sheet", "--timeout", "3000",
            "--script", str(ROOT / "tools" / "lua" / "overflow.lua")]
    if ranges.exists():
        args += ["--script", os.path.join(SCRIPTS, "lua", "probes", "textcover.lua"),
                 "--var", f"RANGES='{ranges.read_text().strip()}'"]
    r = subprocess.run(args, env=ENV, cwd=ROOT, capture_output=True, text=True)
    log = (out / "log.txt").read_text(errors="replace") if (out / "log.txt").exists() else ""
    shown = len({ln.split()[1] for ln in log.splitlines() if ln.startswith("MSG ")})
    return f"{table}: exit {r.returncode}, messages reached {shown}/{count}, overflow {log.count('OVERFLOW')}"


def main(a):
    only = a[0].split(",") if a and not a[0].startswith("--") else None
    jobs = int(a[a.index("--jobs") + 1]) if "--jobs" in a else 2
    global SCALE
    SCALE = int(a[a.index("--scale") + 1]) if "--scale" in a else 1
    todo = [t for t in tables() if not only or t[0] in only]
    print(f"{len(todo)} tables, {sum(t[3] for t in todo)} frames", flush=True)
    with ThreadPoolExecutor(jobs) as ex:
        for line in ex.map(run, todo):
            print(line, flush=True)


if __name__ == "__main__":
    main(sys.argv[1:])
