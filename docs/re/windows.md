# Window and field widths (in-game checks)

## Probe
- `tools/lua/overflow.lua` (any emu.py / play.py run): logs every glyph that ends past its field end
  ($56 cells x 12 px, the VWF clip), once per text pointer. `python -X utf8 tools/overflow.py LOG..` names the
  segment (build/segs.json from build.py), the field width and the px the English needs.
- tools/windows.json `item_px` values were estimates for the lint; the probe is the in-game truth.

## Found 2026-10-29 (VS mode, title -> VS -> 1 PLAYER -> VS. COM / TIME ATTACK)
| id | English | field px | needs px |
|---|---|---|---|
| 036F37 | Game/Course Select (header) | 120 | 128 |
| 036F4B | Zero-Yon Top Speed | 96 | 129 |
| 036F5E | Zero-Sen Top Speed | 96 | 129 |
| 036E9A | Game Select (header) | 72 | 75 |
| 036EA2 | Zero-Yon/Zero-Sen | 108 | 127 |
| 036EAC | Top Speed | 36 | 66 |
| 036EB8 | Time Set | 48 | 54 |

Why: the VS menus ($08:F50E-$08:FE90) draw each item with `$00:D88F` into its own VWF buffer, with `$56` hard-coded
per item to the Japanese length (`A9 nn 85 56` at 28 sites: $08:F551, F5B1, ... FE84) and the tilemap row placed by
`$00:DD0C` from `$00-$03` set per row in `$08:F6E6` (map address = the centring for the Japanese length; $02/$03 =
first tile + attributes). Each item buffer is 0x400 bytes of VRAM ($5200, $5400, ...): 64 tiles = 32 columns
(the tilemap steps 2 tile numbers per column). Text-only fixes cannot fit "Top Speed" in 36 px, so: per item,
raise `$56` to the English width in cells and move the tilemap start left by half the extra columns.

## Fixed 2026-10-29 (tools/vsmenu.py)
All 13 clipped VS items (static check: every `$56` / `$42` pair in the VS code against the English px width)
are widened by tools/vsmenu.py at build time: Game Select, Zero-Yon/Zero-Sen, Top Speed, Time Set, Course
Select, the course names, 1/3/5 Rounds, Game/Course Select, the four Zero-Yon/Zero-Sen courses, Overhead /
Rear View. Checked in-game: Game/Course Select (1 PLAYER), Game Select, Course Select, Camera, Rounds
(2 PLAYERS). 2-4 PLAYERS need more controllers: add `"Port2": {"Type": "SnesController"}` under "Snes" in
tools/mesen/settings.json (local file), else the cursor skips to RANKING.

## Save slots (2026-10-29)
Overflow sweep over all 26 scene warps (tools/debug/sweep.sh) found one more: the slot line's day count
"日目" -> " days" (table 00936F, index 8). The label is drawn once into a template ($01:88B4, `$56`) and copied
into each slot ($01:8BBB, 3 columns), then each slot line is recoloured and uploaded as 0x34 bytes ($01:8C4F,
$01:8C80 top row, $01:8CB4 bottom row). asm/main.asm widens all four to 4 columns / 0x36 bytes. Checked on a
real save (save menu stub $01:83E8 via the warp hook, then cold boot with the .srm: "File 1  Ken  0 days").
Note: tools/fix.py strips leading spaces; a leading space has to be set in the script JSON directly.
