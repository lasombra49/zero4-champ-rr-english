# Name-entry keyboard (table 009A9D)

All verified 2026-10-28 with ROM-read logs (snes_romreads.lua), a $00:DBC0 exec log of $45-$47 and in-game runs
(type "Ken", DEL -> "Ke", END -> "Ke Akazawa" in the opening; work/qa/ken*, work/qa/del).

## How the game does it
- The keyboard is message table 009A9D: 18 row strings (rows 0-8 = page 1 hiragana, 9-17 = page 2 katakana)
  plus pointer 18 = the name field `08 EC EC EC EC EC EC` (・ placeholders).
- RAM: `$1800` cursor column (0-14), `$1801` row (0-8), `$1802` page, `$1803` name length (max 6),
  `$1788,x` name codes (current page), `$180D,x` the same cell on the other page (the katakana twin of the name).
- Pick ($01:9803): code = `row_string[col + (col>=5) + (col>=10)]` read via `LDA $019A9D,x` (pointer) and
  `LDA [$00],y`; `08` = empty cell (ignored). The twin comes from row+9 at $01:9847. $01:99BA reads pointer 18.
- Row 8 group 3 (◀ ▶ 削 終, bytes `03 4D 03 4E 03 4F 08 02 87`) is handled by cursor position, not by code.
- The name field prints from RAM `$00:1805-$180C` (copied from the table and the name buffer).

## What the patch does
- `tools/inventory.py` finds the three `LDA long,x / LDA long+1,x / LDA #bank` reads above as references of
  009A9D, so relocation patches them with the table (pointer + string bank).
- `tools/keyboard.py` writes the English rows (A-Z, a-z, digits, `.,'-!?`, space) with the same cell layout on
  both pages; every cell is a 1-byte code (asserted: a 2-byte code such as `&` = 0477 would shift later cells).
- `asm/main.asm` VwfWidth: fixed 12 px cells, glyph centred (`!off`), while the text pointer `$45-$47` is inside
  the relocated 009A9D block (`asm/gen/reloc.asm`, written by build.py) or in `$00:1805-$180C`.
  Not `$3F-$41`: scene dialogue reads through `$5B` and leaves `$3F` on the keyboard (seen: garbled opening).
- `tools/kbdglyphs.py` redraws glyphs 削 (034F) and 終 (0287) as small-caps DEL / END (only the keyboard uses them).

## Open
- Name length stays 6 (buffers `$1788`/`$180D`, SRAM `$70:0009`): longer names would need those moved.
