"""VS mode car setup panel: the TUNE and PARTS label buttons in English (D21).
    python -X utf8 tools/vsparts.py [--png OUT]   -> asm/gen/vsparts.asm (run by build.py)

After a car is picked in VS mode (2-4 players; 1 player goes to the YOUR POINT screen instead) each player's
column shows TUNE or PARTS and a stack of 48x16 label buttons. They are BG2 graphics in block 0x182D29 (file
0x182D27, load list entry 0x036DB6 -> VRAM word $2000): bytes 0-0x7FF are a 32x32 label sheet the game copies
labels from, tiles follow from $40. Sheet columns (8 cells apart, labels 6x2 cells, rows 2 apart):
  col 0 rows 0-9: tune items, dimmed (ground 9, ink E, shade D)     CPUチューン ポート研磨 ボアアップ 軽量化 エアロチューン
  col 1 rows 0-9: the same, lit (ground A, ink F, shade E)
  col 2 rows 0-15: parts (ground A, ink F)  スモールターボ ミドルターボ ビッグターボ スーパーチャージャー
                                            ハイパーチャージャー インタークーラー (blank) ノーマルタイヤ
  col 3 rows 0-15: parts                    4MT 6MT オートクラッチ スリックタイヤ レインタイヤ スタッドレスタイヤ 5MT
                                            マニュアルクラッチ
Each label: frame colour 7 in pixel columns 0 and 47 and pixel row 15 (row 0 is ground: the label above draws
the line). English goes in 4x5 capitals, two lines in pixel rows 2-6 and 8-12 (one line: rows 5-9), centred in
columns 1-46. 4MT / 5MT / 6MT are already English and stay. Names follow the VS points screen (tools/vspoints.py)
and the glossary: ECU Tune, Port Polishing, Bore-Up, Weight Cut, Aero Tune; Slick Tires... The sheet's tiles are
re-cut with dedupe into the tiles only the labels use; $040 (also the sheet's fill) and $046 (padding) keep
their contents."""
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))
import z4gfx  # noqa: E402
from setupicons import block_asm  # noqa: E402

BLOCK, FILE, PTR = 0x182D29, 0x182D27, 0x036DB8
RELOC = 0x2FE800                       # $5F:E800-$5F:FFFF, used only if the block outgrows its slot
STYLE = {0: (9, 0xE), 1: (0xA, 0xF), 2: (0xA, 0xF), 3: (0xA, 0xF)}   # sheet column -> (ground, ink)
LABELS = {   # (sheet column, label row) -> lines; None = keep the original pixels
    (0, 0): ["ECU", "TUNE"], (0, 1): ["PORT", "POLISH"], (0, 2): ["BORE-UP"], (0, 3): ["WEIGHT", "CUT"],
    (0, 4): ["AERO", "TUNE"],
    (2, 0): ["SMALL", "TURBO"], (2, 1): ["MEDIUM", "TURBO"], (2, 2): ["BIG", "TURBO"],
    (2, 3): ["SUPER-", "CHARGER"], (2, 4): ["HYPER-", "CHARGER"], (2, 5): ["INTER-", "COOLER"],
    (2, 7): ["STOCK", "TIRES"],
    (3, 2): ["AUTO", "CLUTCH"], (3, 3): ["SLICK", "TIRES"], (3, 4): ["RAIN", "TIRES"], (3, 5): ["SNOW", "TIRES"],
    (3, 7): ["MANUAL", "CLUTCH"],
}
for r in range(5):                     # the lit tune labels say the same as the dimmed ones
    LABELS[(1, r)] = LABELS[(0, r)]
SLOTS = [(0, r) for r in range(5)] + [(1, r) for r in range(5)] + [(2, r) for r in range(8)] + \
    [(3, r) for r in range(8)]
F45 = {
    "A": [".##.", "#..#", "####", "#..#", "#..#"], "B": ["###.", "#..#", "###.", "#..#", "###."],
    "C": [".###", "#...", "#...", "#...", ".###"], "D": ["###.", "#..#", "#..#", "#..#", "###."],
    "E": ["####", "#...", "###.", "#...", "####"], "G": [".###", "#...", "#.##", "#..#", ".###"],
    "H": ["#..#", "#..#", "####", "#..#", "#..#"], "I": ["###", ".#.", ".#.", ".#.", "###"],
    "K": ["#..#", "#.#.", "##..", "#.#.", "#..#"], "L": ["#...", "#...", "#...", "#...", "####"],
    "M": ["#...#", "##.##", "#.#.#", "#...#", "#...#"], "N": ["#..#", "##.#", "#.##", "#..#", "#..#"],
    "O": [".##.", "#..#", "#..#", "#..#", ".##."], "P": ["###.", "#..#", "###.", "#...", "#..."],
    "R": ["###.", "#..#", "###.", "#.#.", "#..#"], "S": [".###", "#...", ".##.", "...#", "###."],
    "T": ["###", ".#.", ".#.", ".#.", ".#."], "U": ["#..#", "#..#", "#..#", "#..#", ".##."],
    "W": ["#...#", "#...#", "#.#.#", "##.##", "#...#"], "Y": ["#.#", "#.#", ".#.", ".#.", ".#."],
    "-": ["...", "...", "###", "...", "..."],
}


def get4(d, t):
    o = t * 32
    return [[sum(((d[o + (p >> 1) * 16 + 2 * y + (p & 1)] >> (7 - x)) & 1) << p for p in range(4))
             for x in range(8)] for y in range(8)]


def enc4(px):
    b = bytearray(32)
    for y in range(8):
        for x in range(8):
            for p in range(4):
                b[(p >> 1) * 16 + 2 * y + (p & 1)] |= ((px[y][x] >> p) & 1) << (7 - x)
    return bytes(b)


def entry(d, r, c):
    return d[2 * (r * 32 + c)] | d[2 * (r * 32 + c) + 1] << 8


def cell_px(d, e):
    t = get4(d, e & 0x3FF)
    if e & 0x8000:
        t = t[::-1]
    return [row[::-1] for row in t] if e & 0x4000 else t


def label_px(d, col, row):
    px = [[0] * 48 for _ in range(16)]
    for r in range(2):
        for c in range(6):
            t = cell_px(d, entry(d, row * 2 + r, col * 8 + c))
            for y in range(8):
                px[r * 8 + y][c * 8:c * 8 + 8] = t[y]
    return px


def draw(px, lines, ground, ink):
    for y in range(15):
        for x in range(1, 47):
            px[y][x] = ground
    tops = [5] if len(lines) == 1 else [2, 8]      # 2 px of ground above and below (rows 0-14, frame at 15)
    for line, top in zip(lines, tops):
        w = sum(len(F45[ch][0]) + 1 for ch in line) - 1
        assert w <= 44, f"{line}: {w} px"
        x = 1 + (46 - w) // 2
        for ch in line:
            for gy, bits in enumerate(F45[ch]):
                for gx, b in enumerate(bits):
                    if b == "#":
                        px[top + gy][x + gx] = ink
            x += len(F45[ch][0]) + 1


def build(rom):
    d = bytearray(z4gfx.decompress(rom, BLOCK)[0])
    ntiles = len(d) // 32
    cells = [(r, c) for col, row in SLOTS for r in (row * 2, row * 2 + 1) for c in range(col * 8, col * 8 + 6)]
    inside = set(cells)
    outside = {entry(d, r, c) & 0x3FF for r in range(32) for c in range(32) if (r, c) not in inside}
    pool = sorted({entry(d, r, c) & 0x3FF for r, c in cells} - outside)
    want = {}
    for col, row in SLOTS:
        px = label_px(d, col, row)
        if (col, row) in LABELS:
            draw(px, LABELS[(col, row)], *STYLE[col])
        for r in range(2):
            for c in range(6):
                want[(row * 2 + r, col * 8 + c)] = enc4([line[c * 8:c * 8 + 8] for line in px[r * 8:r * 8 + 8]])
    got = {bytes(d[t * 32:t * 32 + 32]): t for t in sorted(outside) if t}   # reuse the fixed tiles as they are
    free = list(pool)
    for cell in cells:
        data = want[cell]
        if data not in got:
            assert free, "VS setup labels: out of tiles"
            t = free.pop(0)
            got[data] = t
            d[t * 32:t * 32 + 32] = data
        r, c = cell
        t = got[data]
        e = entry(d, r, c) & 0x1C00 | 0x2000 & entry(d, r, c) | t      # keep palette and priority, no flips
        d[2 * (r * 32 + c)], d[2 * (r * 32 + c) + 1] = e & 0xFF, e >> 8
    for t in free:
        d[t * 32:t * 32 + 32] = bytes(32)
    assert len(d) // 32 == ntiles
    return bytes(d), len(free)


def main(png=None):
    rom = z4gfx.ROM.read_bytes()
    data, spare = build(rom)
    lines = ["; generated by tools/vsparts.py"] + block_asm(rom, BLOCK, data, "VS setup labels", FILE, PTR,
                                                          reloc=RELOC)
    (ROOT / "asm" / "gen" / "vsparts.asm").write_text("\n".join(lines) + "\n", encoding="utf-8")
    print(lines[1][2:] + f", {spare} spare tiles")
    if png:
        from PIL import Image
        grey = {7: (230, 200, 0), 9: (20, 30, 120), 0xA: (20, 40, 200), 0xD: (120, 120, 140),
                0xE: (180, 180, 190), 0xF: (255, 255, 255)}
        img = Image.new("RGB", (4 * 56, 8 * 16))
        for col, row in SLOTS:
            for y, line in enumerate(label_px(bytearray(data), col, row)):
                for x, v in enumerate(line):
                    img.putpixel((col * 56 + x, row * 16 + y), grey.get(v, (v * 16,) * 3))
        img.resize((img.width * 4, img.height * 4), Image.NEAREST).save(png)
        print(png)


if __name__ == "__main__":
    main(sys.argv[sys.argv.index("--png") + 1] if "--png" in sys.argv else None)
