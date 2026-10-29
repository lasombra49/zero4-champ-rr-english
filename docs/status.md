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
  - RPG menus in English (D11; tools/rpgui.py + rpgui.json, generated into asm/gen/rpg.asm by build.py):
    status, items, equip, Use prompt checked in-game (work/play/rpg2). Arts list and six-member party screen
    not reached (same tiles, previewed with `rpgui.py sheet 2 OUT --en`). VWF list padding fix (Baton...rs).
  - RPG battle panel in English (same tool, set "battle"): Attack / Run / Items and party box checked in-game.
    Reach it: warp security_job --frames 1560 --state-out work/states/rpg_field.mss, then play.py/emu.py from
    that state: A, A to clear the floor message, then walk down/up (90 frames each) until an encounter.
- **Next:**
  1. RPG screens not reached: arts list (menu + battle), party-of-six screen, status ailments; need a party with
     Marian/Akane (story flags or RAM poke of the party table) - extend tools/debug for it.
  2. Shop price ¥ (digit entry $0B), circled 優, tank battle screen, unreached screens (results,
     ending/credits, VS mode) per the graphics.md table.
  3. In-game width check of menu tables marked in `tools/windows.json`.
  4. Re-check $7F:FFF0-FFF5 (VWF RAM) is untouched during races.
  5. Release script (bps + README + qa_gate).
- **Open bugs:** none logged.
- **Waiting on the user:** nothing (D9 HUD wording can be revisited).
