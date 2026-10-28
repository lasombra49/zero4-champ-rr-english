# Status

Updated at the end of every session. Keep it to what the next session needs; history is in git.

- **Phase:** 6 (translate), with engine done enough for text. Last build: see `git log`.
- **Done:**
  - Recon: encoding, font, kanji table (`tbl/kanji.txt`), message engine, all text sources (`docs/re/text.md`).
  - Identity build byte-exact (`python3 build.py --identity`), roundtrip test, relocation of every table to the
    3 MB expansion (banks $40-$5E), marker build (`--marker`).
  - VWF engine (`asm/main.asm`) + English font from the game's own Latin glyphs (`tools/mkfont.py`), checked in
    the opening scene and the file menu.
  - Fit tooling: `tools/textfit.py` (wrap per box, orphan-page check), `tools/batches.py export/check/merge`,
    per-table overrides in `tools/windows.json` (menu widths marked there still need an in-game check).
  - Translated tables (script/*.json en): 00A2D5 00AAA5 00BE0A 00D1A9 00DDB6 00DE68 00E07A 00F7DD 00FC11 00FC2A
    010788 011ABE 012151 012472 01331F 014560 0156B5 0169F8 017116 01730B 0174CE 018374 018A2D 018F96.
  - Source research (D8): `docs/style-reference.md` now carries sourced series canon, Yokohama setting, era
    notes, voices for every recurring character, racing/RPG terms; `tools/terms.json` + lint gate period terms.
- **Next:**
  - DONE 2026-10-28: tone review of all translated tables (20 fixes, work/review/r01-r10), RPG messages 03F87F
    translated. Script complete except the name-entry keyboard 009A9D and 4 junk kana items in 0031C7 (unused).
  - Translate the remaining tables (`python3 tools/batches.py export <TABLE>`; list: `ls script`).
  - Name-entry keyboard (009A9D) is text: redo for English letters, and the name-entry renderer DMAs 64 bytes per
    glyph, so VWF letters there get cut (seen as green junk right of ABCDE). Handle with the keyboard rework.
  - Debug tool (phase 2): reach scenes without playing. Routes: `tools/routes/to_name.txt` (cold boot to the
    keyboard; menus ignore input while their text is still printing, so keep the waits).
  - Graphics survey (HUD date/money "月日円", title, menus drawn as tiles).
  - Re-check $7F:FFF0-FFF4 (VWF RAM) is untouched during races.
- **Open bugs:** none logged yet.
- **Waiting on the user:** nothing.
