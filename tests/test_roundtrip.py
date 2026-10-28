"""Roundtrip: every script segment's jp re-encodes to exactly the ROM bytes it came from."""
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
from tbl import Table  # noqa: E402

rom = (ROOT / "rom" / "Zero 4 Champ RR (Japan) (Rev 1).sfc").read_bytes()
jp = Table.load(ROOT / "tbl" / "jp.tbl")
bad = n = 0
for f in sorted((ROOT / "script").glob("*.json")):
    for s in json.loads(f.read_text(encoding="utf-8"))["segments"]:
        o = int(s["id"], 16)
        enc = jp.encode(s["jp"])
        n += 1
        if enc != rom[o:o + s["max"]] or len(enc) != s["max"]:
            bad += 1
            if bad <= 10:
                print(f"{f.name} {s['id']}: re-encode differs")
print(f"roundtrip: {n} segments, {bad} differ")
sys.exit(1 if bad or not n else 0)
