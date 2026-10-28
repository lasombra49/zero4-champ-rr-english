# Status

Updated at the end of every session. Keep it to what the next session needs; history is in git.

- **Phase:** script done (6-7); graphics survey and debug tool next (2 + 8). Last build: see `git log`.
- **Done:**
  - Recon: encoding, font, kanji table (`tbl/kanji.txt`), message engine, all text sources (`docs/re/text.md`).
  - Identity build byte-exact (`python3 build.py --identity`), roundtrip test, relocation of every table to the
    3 MB expansion (banks $40-$5E), marker build (`--marker`). Relocated addresses -> `asm/gen/reloc.asm`.
  - VWF engine (`asm/main.asm`) + English font from the game's own Latin glyphs (`tools/mkfont.py`).
  - All script tables translated and tone-reviewed against `docs/style-reference.md` (D8; review fixes in
    work/review/r01-r11). Only 4 junk kana items in 0031C7 (unused slot) stay untranslated.
  - Name entry in English (`docs/re/name-entry.md`): routes `tools/routes/name_ken.txt` (types "Ken"),
    `name_del.txt` (DEL + END). Opening checked in-game with the name spliced.
  - HUD labels in English (D9): tile codec `tools/z4gfx.py`, `tools/hudfont.py` (`docs/re/graphics.md`).
  - HUD revised (D10, user): "APR 10 | 18 YRS | RANK/NO. 319 | 2500000 YEN" (tools/hudfont.py, MonthDraw).
  - Debug tool: scene warp (docs/re/debug.md, `tools/debug/warp.py`); tour of all 26 scenes in work/qa/tour/.
  - Graphics survey started (docs/re/graphics.md table); static sweep tools/re/blocks.py.
- **Next:**
  1. RPG interface (block 0E7011): list every word with its tile footprint (render work/re/rpg/ui.png, BG3 map
     dumps per RPG screen), design English to fit, redraw in the game's style, recompress/relocate, check each
     RPG screen (status, items, equip, battle, shop) with warps.
  2. Shop price ¥ (digit entry $0B), circled 優, tank battle screen, unreached screens (battle, results,
     ending/credits, VS mode) per the graphics.md table.
  3. In-game width check of menu tables marked in `tools/windows.json`.
  4. Re-check $7F:FFF0-FFF5 (VWF RAM) is untouched during races.
  5. Release script (bps + README + qa_gate).
- **Open bugs:** none logged.
- **Waiting on the user:** nothing (D9 HUD wording can be revisited).
