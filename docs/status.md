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
- **Next:**
  1. Debug tool (phase 2): warp to scenes without playing (find the scene/story-flag RAM; a Lua warp script in
     `tools/debug/`). Needed to reach shops, races, results, RPG floors, ending and credits for QA.
  2. Graphics survey: tour every screen with the debug tool + static sweep (decompress every block found via
     `$00:89C1`, render sheets). List in `docs/re/graphics.md`; then redraw (credits, race/result screens, menus).
  3. In-game width check of menu tables marked in `tools/windows.json`.
  4. Re-check $7F:FFF0-FFF5 (VWF RAM) is untouched during races.
  5. Release script (bps + README + qa_gate).
- **Open bugs:** none logged.
- **Waiting on the user:** nothing (D9 HUD wording can be revisited).
