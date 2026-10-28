# Graphics: compression and tile-drawn text

## Tile codec (verified: `tools/z4gfx.py test` roundtrips 8 blocks, and the encoder is byte-identical)
Decompressor `$00:89C1` (block pointer `$39-$3B`), per-tile loop `$00:89E9`, mode read `$00:8B1D`.
- Block: u16 ?, u16 tile count, u16 offset of the mode stream (from block start); tile data from byte 6.
- Mode stream: 2 bits per 32-byte tile, LSB first. 0 = zeros, 1 = 32 raw bytes, 2 = 4 mask bytes (LSB first,
  bit = literal byte follows) + literals, 3 = as 2 then a prefix XOR down the 8 rows of each 16-byte half.
- Find a block: log `$39-$3B` on exec of `$00:89C1` (work/blk39.lua) around the frame the screen loads.

## Known blocks (file offset: use)
- 09874C: HUD font (BG3 2bpp, tiles $100-$157 at VRAM $9000): digits, 月 日 才 位 円 labels. Edited by
  `tools/hudfont.py` (D9), recompressed in place (1064 -> 1024 B).
- 193648, 1A8022, 1AAA1B, 098B96, 098002, 09836E, 062BDB: seen while booting / entering the opening; not surveyed.

## HUD (date / age / ranking / money bar; verified in-game work/qa/hud2)
BG3 tilemap row 18-19 at VRAM $9000; each label is 4 tiles (t, t+1 top; t+10, t+11 bottom).

## Survey (graphics.md of the skill: every tile-drawn Japanese element)
| Screen | Element | Layer | Source | Status |
|---|---|---|---|---|
| all story screens | HUD 月 日 才 位 円 | BG3 | block 09874C | English (D9) |
| name entry | 削 終 keys | BG3 text | font glyphs 034F/0287 | English (DEL/END) |
| title | logo "ZERO4 R CHAMP", STORY / VS | ? | ? | already English in JP |
| file select | (text) | BG3 text | message 009258 | translated |
| (to do) | menus, shop screens, race screens, results, credits, RPG screens | | | survey with debug tool |
