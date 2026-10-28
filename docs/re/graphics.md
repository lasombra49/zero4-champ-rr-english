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

## HUD (date / age / ranking / money bar; verified in-game work/qa/hud3-5, all months work/qa/months.png)
- Screen load lists: entries {u16 VRAM word, 24-bit file}, `FF FF` end; the HUD file $13:872A (u8 ?, u8
  palette count, 32 B palettes, then block 09874C) is listed at $00:D6E0/D6F6/D702 for VRAM $4800. Files
  decompress back to back into WRAM from $7F:E000 and each uploads from its own output, so a block can grow.
- The block holds the BG3 32x32 tilemap (bytes 0-0x7FF; rows 18/19 = the bar, rows 30/31 an off-screen copy of
  the digit table) and tiles $180-$1AF. Labels are 16x16 quads (t, t+1 top; t+10, t+11 bottom).
- Numbers: $02:8000-$02:8110 call the drawer $02:8125 with digits in $F0.., VRAM in $00/$01 ($4A41 month,
  $4A45 day, $4A4A age, $4A4F rank, $4A55 money), count in $02, palette bits in $0B. Values are BCD: month
  $1780, day $1781, age $1782, rank $1784 (hundreds) $1783, money $1787... Digit tiles: table $00:D688 (top),
  $00:D6A0 (bottom), entry $0A = blank, $0B = small 円 (used elsewhere: shop prices? survey).
- Patch (D10): MonthDraw (asm/main.asm) writes 3 month letters (new tiles $1B0-$1D5) over the drawer's buffer;
  day moved to $4A46, rank to $4A51; labels YRS / NO. / YEN in the 才 位 円 quads; file relocated to $5F:A000.
- Other Japanese tiles in this block: circled 優 ($1A0-$1A1/$1AD-$1AE), ▲▼ ($19F/$1AC), small 円 (entry $0B).

## Survey (graphics.md of the skill: every tile-drawn Japanese element)
| Screen | Element | Layer | Source | Status |
|---|---|---|---|---|
| all story screens | HUD 月 日 才 位 円 | BG3 | block 09874C | English (D9) |
| name entry | 削 終 keys | BG3 text | font glyphs 034F/0287 | English (DEL/END) |
| title | logo "ZERO4 R CHAMP", STORY / VS | ? | ? | already English in JP |
| file select | (text) | BG3 text | message 009258 | translated |
| security-job RPG | status labels (LV HP MP 力 体力 早さ 攻撃 防御), party names (あかざわ あかね しょうこ マリアン 無道 銀玉おやじ), buttons 道具 使う 捨てる 説明, tabs 戦闘アイテム 通常アイテム, 何を?, circled equip markers 主 あ マ し 無 銀, more | BG3 2bpp, chr $8000-$97FF | block 0E7011 (408 tiles, all of BG3 on that screen; tour work/qa/tour/security_job, dump work/re/rpg) | TO DO: inventory each word's tile footprint, redraw English, recompress (relocate if bigger) |
| shops (car/parts prices) | small 円 after "…00" | BG3 | HUD block digit entry $0B ($00:ABB3 sets it) | TO DO: ¥ |
| ? | circled 優 | BG3 | HUD block tiles $1A0-$1A1/$1AD-$1AE | find where shown |
| race HUD | km / SEC / gear | | | already English |
| driving school, mahjong select, parking job | | | | no tile Japanese seen (parking HUD "¥00"? check) |
| tank battle (katashina) | | | | black in the tour run: re-check |
| (not reached yet) | RPG battle screen, shop item screens, results/rankings screen, ending and credits, VS mode screens | | | add warps/routes |

Static sweep: `tools/re/blocks.py` -> 563 blocks in work/re/blocks/ (match with `vramfind.py DUMP work/re/blocks`).
