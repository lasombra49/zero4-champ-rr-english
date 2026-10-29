"""Security-job RPG interface (BG3): Japanese words drawn as tiles -> English (docs/re/graphics.md, RPG section).

    python tools/rpgui.py sheet MAP OUT.png [--rect x0,y0,x1,y1] [--en] [--zoom 3]   gridded render (cells labelled)
    python tools/rpgui.py words                                                       list word rects, tile use
    python tools/rpgui.py build                                                       -> asm/gen/rpg.asm

Data: file $1C:EFEF (0x0E6FEF: u8 ?, u8 palette count (1), 32 B palette, then tile block 0x0E7011 = 408 BG3 2bpp
tiles, tile n = bytes 16n..16n+15) and block 0x0E5224 = three 64x32 BG3 maps (4096 B each; map 0 status x3 +
item window, map 1 = item/equip screens + the word atlas in its right half, map 2 = party of six). The maps upload
to VRAM $2800 (word) and game code copies word rectangles out of the atlas, so English is redrawn into the same
cells; words in tools/rpgui.json give each rectangle (map, x, y, w, h in 8 px cells) and its English.
"""
import argparse
import json
import sys
from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
import z4gfx  # noqa: E402

ROM = ROOT / "rom" / "Zero 4 Champ RR (Japan) (Rev 1).sfc"
TILE_FILE = 0x0E6FEF      # $1C:EFEF in the load lists
TILE_BLOCK = 0x0E7011
MAP_BLOCK = 0x0E5224      # $1C:D224
WORDS = ROOT / "tools" / "rpgui.json"


def cpu(o):
    return ((o >> 15) << 16) | 0x8000 | (o & 0x7FFF)


def bgr555(v):
    return ((v & 31) * 255 // 31, (v >> 5 & 31) * 255 // 31, (v >> 10 & 31) * 255 // 31)


def load():
    rom = ROM.read_bytes()
    tiles = bytearray(z4gfx.decompress(rom, TILE_BLOCK)[0])
    maps = bytearray(z4gfx.decompress(rom, MAP_BLOCK)[0])
    pal = [bgr555(int.from_bytes(rom[TILE_FILE + 2 + 2 * i:TILE_FILE + 4 + 2 * i], "little")) for i in range(16)]
    return rom, tiles, maps, pal


def tile_px(tiles, n):
    t = tiles[16 * n:16 * n + 16]
    return [[((t[2 * r] >> (7 - c)) & 1) | (((t[2 * r + 1] >> (7 - c)) & 1) << 1) for c in range(8)] for r in range(8)]


def set_tile(tiles, n, px):
    b = bytearray(16)
    for r in range(8):
        for c in range(8):
            v = px[r][c]
            b[2 * r] |= (v & 1) << (7 - c)
            b[2 * r + 1] |= (v >> 1 & 1) << (7 - c)
    tiles[16 * n:16 * n + 16] = b


def entry(maps, m, x, y):
    o = m * 0x1000 + (x // 32) * 0x800 + ((y % 32) * 32 + (x % 32)) * 2
    return maps[o] | maps[o + 1] << 8


def set_entry(maps, m, x, y, v):
    o = m * 0x1000 + (x // 32) * 0x800 + ((y % 32) * 32 + (x % 32)) * 2
    maps[o], maps[o + 1] = v & 0xFF, v >> 8


def render(tiles, maps, pal, m, rect, zoom, grid=True):
    x0, y0, x1, y1 = rect
    w, h = x1 - x0 + 1, y1 - y0 + 1
    cell = 8 * zoom
    lab = 22
    img = Image.new("RGB", (lab + w * cell, lab + h * cell), (0, 0, 0))
    d = ImageDraw.Draw(img)
    for y in range(h):
        for x in range(w):
            e = entry(maps, m, x0 + x, y0 + y)
            t, p = e & 0x3FF, (e >> 10) & 7
            px = tile_px(tiles, t)
            for r in range(8):
                for c in range(8):
                    v = px[7 - r if e & 0x8000 else r][7 - c if e & 0x4000 else c]
                    if v:
                        col = pal[(p * 4 + v) % 16]
                        d.rectangle([lab + (x * 8 + c) * zoom, lab + (y * 8 + r) * zoom,
                                     lab + (x * 8 + c + 1) * zoom - 1, lab + (y * 8 + r + 1) * zoom - 1], fill=col)
    if grid:
        for x in range(w + 1):
            d.line([lab + x * cell, lab, lab + x * cell, lab + h * cell], fill=(60, 60, 0))
        for y in range(h + 1):
            d.line([lab, lab + y * cell, lab + w * cell, lab + y * cell], fill=(60, 60, 0))
        for x in range(w):
            d.text((lab + x * cell + 2, 2), f"{x0 + x}", fill=(255, 255, 0))
        for y in range(h):
            d.text((1, lab + y * cell + cell // 3), f"{y0 + y}", fill=(255, 255, 0))
    return img


def main(argv):
    ap = argparse.ArgumentParser()
    sub = ap.add_subparsers(dest="cmd", required=True)
    s = sub.add_parser("sheet")
    s.add_argument("map", type=int)
    s.add_argument("out")
    s.add_argument("--rect", default="0,0,63,31")
    s.add_argument("--zoom", type=int, default=3)
    s.add_argument("--en", action="store_true")
    s.add_argument("--nogrid", action="store_true")
    sub.add_parser("words")
    sub.add_parser("build")
    a = ap.parse_args(argv)
    if a.cmd == "build":
        return build_asm()
    rom, tiles, maps, pal = load()
    if a.cmd == "words":
        rep = []
        apply_words(tiles, maps, rep)
        for item in rep:
            if item[0] == "tiles":
                print(f"tiles: {item[1]} reassignable, {item[2]} used by the English")
            else:
                w, pl = item
                print(f"{w['jp']:8} -> {w['en']:14} {w['font']:5} at " + " ".join(f"{m}:{x},{y}" for m, x, y in pl))
        return
    if a.cmd == "sheet":
        if a.en:
            tiles, maps = apply_words(tiles, maps)
        img = render(tiles, maps, pal, a.map, [int(v) for v in a.rect.split(",")], a.zoom, not a.nogrid)
        img.save(a.out)
        print(a.out)


def load_words():
    return json.loads(WORDS.read_text(encoding="utf-8"))


def cell_px(tiles, e):
    px = tile_px(tiles, e & 0x3FF)
    if e & 0x8000:
        px = px[::-1]
    if e & 0x4000:
        px = [r[::-1] for r in px]
    return px


def placements(maps, w):
    """Every (map, x, y) where the word's master rectangle appears (same tile numbers), master first."""
    m0, x0, y0, ww, hh = w["map"], w["x"], w["y"], w["w"], w["h"]
    pat = [[entry(maps, m0, x0 + dx, y0 + dy) & 0x3FF for dx in range(ww)] for dy in range(hh)]
    out = [(m0, x0, y0)]
    if not w.get("all"):
        return out
    for m in range(3):
        for y in range(32 - hh + 1):
            for x in range(64 - ww + 1):
                if (m, x, y) == (m0, x0, y0):
                    continue
                if all(entry(maps, m, x + dx, y + dy) & 0x3FF == pat[dy][dx]
                       for dy in range(hh) for dx in range(ww)):
                    out.append((m, x, y))
    return out


def word_canvas(tiles, maps, w):
    """Original pixels of the master rectangle with the old text cleared and the English drawn in."""
    from rpgfont import text_bitmap
    m0, x0, y0, ww, hh = w["map"], w["x"], w["y"], w["w"], w["h"]
    W, H = 8 * ww, 8 * hh
    cv = [[0] * W for _ in range(H)]
    for dy in range(hh):
        for dx in range(ww):
            px = cell_px(tiles, entry(maps, m0, x0 + dx, y0 + dy))
            for r in range(8):
                cv[8 * dy + r][8 * dx:8 * dx + 8] = px[r]
    lines = {y for y in range(H) if cv[y][0] and all(v == cv[y][0] for v in cv[y])}  # frame lines: keep
    if "clear" in w:                      # only these colours (button text inside a frame of another colour)
        ink = set(w["clear"])
        pts = [(y, x) for y in range(H) for x in range(W) if cv[y][x] in ink]
    elif "circle" in w:                   # inside a circle (owner markers: ring and letter share a colour)
        ccx, ccy, rad = w["circle"]
        pts = [(y, x) for y in range(H) for x in range(W)
               if cv[y][x] and (x - ccx) ** 2 + (y - ccy) ** 2 < rad * rad]
    else:                                 # everything but full-width line rows
        pts = [(y, x) for y in range(H) for x in range(W) if cv[y][x] and y not in lines]
    color = w.get("color") or max((cv[y][x] for y, x in pts), key=lambda c: sum(cv[p][q] == c for p, q in pts),
                                  default=3)
    if pts:   # vertical centre of the old text
        cy = (min(p[0] for p in pts) + max(p[0] for p in pts)) / 2
    else:
        cy = (H - 1) / 2
    for y, x in pts:
        cv[y][x] = 0
    bm = []
    tlines = [text_bitmap(s, w["font"]) for s in w["en"].split("\n")]   # stacked lines, left-aligned, 1 px apart
    lw = max(len(b[0]) for b in tlines)
    for i, b in enumerate(tlines):
        if i:
            bm.append([0] * lw)
        bm += [r + [0] * (lw - len(r)) for r in b]
    bw, bh = len(bm[0]), len(bm)
    body = 9 if w["font"] == "mixed" else bh    # centre the cap height; descenders hang below
    top = w["top"] if "top" in w else round(cy - (body - 1) / 2)
    if "circle" in w:
        top = round(w["circle"][1] - (bh - 1) / 2)
        left = round(w["circle"][0] - (bw - 1) / 2)
    elif w.get("align", "center") == "left":
        left = w.get("left", 1)
    else:
        left = (W - bw) // 2 + w.get("dx", 0)
    if left < 0 or top < 0 or left + bw > W or top + bh > H and any(any(r) for r in bm[H - top:]):
        raise SystemExit(f"{w['jp']} -> {w['en']!r}: {bw}x{bh} px does not fit {W}x{H} at {left},{top}")
    for r in range(bh):
        for c in range(bw):
            if bm[r][c] and top + r < H:
                cv[top + r][left + c] = color
    return cv


def apply_words(tiles, maps, report=None):
    """Redraw every word and repack the tile set. Returns new (tiles, maps)."""
    words = load_words()["words"]
    tiles, maps = bytearray(tiles), bytearray(maps)
    n_tiles = len(tiles) // 16
    want = {}     # (map, x, y) -> (attr bits, 8x8 content tuple)
    for w in words:
        cv = word_canvas(tiles, maps, w)
        pl = placements(maps, w)
        if report is not None:
            report.append((w, pl))
        for (m, x, y) in pl:
            for dy in range(w["h"]):
                for dx in range(w["w"]):
                    content = tuple(tuple(cv[8 * dy + r][8 * dx:8 * dx + 8]) for r in range(8))
                    key = (m, x + dx, y + dy)
                    if key in want and want[key][1] != content:
                        raise SystemExit(f"cell {key} claimed twice with different content ({w['jp']})")
                    attr = entry(maps, m, x + dx, y + dy) & 0x3C00
                    want[key] = (attr, content)
    refs = {}     # tile -> set of cells using it
    for m in range(3):
        for y in range(32):
            for x in range(64):
                refs.setdefault(entry(maps, m, x, y) & 0x3FF, set()).add((m, x, y))
    free = {t for t, cells in refs.items() if t != 0 and cells <= set(want)}
    kept = {}
    for t in range(n_tiles):
        if t not in free:
            kept.setdefault(tuple(tuple(r) for r in tile_px(tiles, t)), t)
    new = {}
    pool = sorted(free)
    orig_of = {k: entry(maps, *k) & 0x3FF for k in want}
    taken = set()
    # first pass: give each content its cell's original tile when that tile is free (keeps churn small)
    for k, (attr, content) in sorted(want.items()):
        if content in kept or content in new:
            continue
        t = orig_of[k]
        if t in free and t not in taken:
            new[content] = t
            taken.add(t)
    for k, (attr, content) in sorted(want.items()):
        if content in kept or content in new:
            continue
        rest = [t for t in pool if t not in taken]
        if not rest:
            need = len({c for _, c in want.values() if c not in kept})
            raise SystemExit(f"out of tiles: the English needs {need} distinct new tiles, {len(free)} are free; "
                             "shorten a word or free more cells")
        new[content] = rest[0]
        taken.add(rest[0])
    for content, t in new.items():
        set_tile(tiles, t, [list(r) for r in content])
    for t in free - taken:
        set_tile(tiles, t, [[0] * 8 for _ in range(8)])
    for k, (attr, content) in want.items():
        t = kept.get(content, new.get(content))
        set_entry(maps, *k, attr | t)
    if report is not None:
        report.append(("tiles", len(free), len(taken)))
    return tiles, maps


def build_asm():
    rom, tiles, maps, pal = load()
    t2, m2 = apply_words(tiles, maps)
    tblock = z4gfx.compress(bytes(t2), rom[TILE_BLOCK:TILE_BLOCK + 2])
    mblock = z4gfx.compress(bytes(m2), rom[MAP_BLOCK:MAP_BLOCK + 2])
    assert z4gfx.decompress(tblock)[0] == bytes(t2) and z4gfx.decompress(mblock)[0] == bytes(m2)
    t_room = z4gfx.decompress(rom, TILE_BLOCK)[2] - TILE_BLOCK
    m_room = z4gfx.decompress(rom, MAP_BLOCK)[2] - MAP_BLOCK

    def db(data):
        return "".join("db " + ",".join(f"${b:02X}" for b in data[i:i + 32]) + "\n" for i in range(0, len(data), 32))

    out = ["; generated by tools/rpgui.py - security-job RPG interface in English (tools/rpgui.json)"]
    if len(tblock) <= t_room and len(mblock) <= m_room:   # in place: no load list changes
        out.append(f"; both blocks fit in place: tiles {len(tblock)}/{t_room} B, maps {len(mblock)}/{m_room} B")
        out.append(f"org ${cpu(TILE_BLOCK):06X}\nRpgTiles:\n" + db(tblock))
        out.append(f"org ${cpu(MAP_BLOCK):06X}\nRpgMaps:\n" + db(mblock))
        where = "in place"
    else:   # relocate to the end of bank $5F and repoint the load lists
        tfile = rom[TILE_FILE:TILE_BLOCK] + tblock
        tile_at, map_at = 0x5FC000, 0x5FC000 + len(tfile)
        assert map_at + len(mblock) <= 0x600000, "RPG UI data overflows bank $5F"
        out.append(f"; tile file $1CEFEF -> ${tile_at:06X} ({len(tfile)} B); map block $1CD224 -> ${map_at:06X}")
        for site in TILE_PTRS:
            out.append(f"org ${cpu(site):06X} : dl ${tile_at:06X}")
        for site in MAP_PTRS:
            out.append(f"org ${cpu(site):06X} : dl ${map_at:06X}")
        out.append(f"org ${tile_at:06X}\nRpgTileFile:\n" + db(tfile))
        out.append(f"org ${map_at:06X}\nRpgMaps:\n" + db(mblock))
        where = f"relocated to ${tile_at:06X}"
    (ROOT / "asm" / "gen" / "rpg.asm").write_text("\n".join(out), encoding="utf-8")
    print(f"asm/gen/rpg.asm: tiles {len(tblock)} B, maps {len(mblock)} B, {where}")


TILE_PTRS = [0x045B7E, 0x045BB9, 0x045BF4, 0x045C34]   # load lists {u16 VRAM $4000, 24-bit $1CEFEF}
MAP_PTRS = [0x045C67]                                  # {u16 $0000, u8 $7F, 24-bit $1CD224}: WRAM $7F:0000


if __name__ == "__main__":
    main(sys.argv[1:])
