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
- Other Japanese tiles in this block: circled 使 ($1A0-$1A1/$1AD-$1AE, was misread as 優; now ON, D13), ▲▼ ($19F/$1AC), small 円 (entry $0B, now ¥, D12).

## Security-job RPG menus (verified in-game 2026-10-29: status, items, equip, Use prompt; work/play/rpg2)
- Tiles: file $1C:EFEF (0x0E6FEF: u8 ?, u8 palette count 1, 32 B palette) + block 0x0E7011 = 408 BG3 2bpp tiles
  at VRAM $8000 (load lists 0x045B7E/0x045BB9/0x045BF4/0x045C34: {u16 VRAM $4000, 24-bit ptr}). VRAM after
  tile 408 belongs to BG2 (tiles 975+), and VWF text uses BG3 tiles $200+, so the set cannot grow.
- Maps: block 0x0E5224 (one list entry at 0x045C67: {u16 $0000, u8 $7F, ptr} = WRAM $7F:0000) = three 64x32 BG3
  maps uploaded to VRAM $2800: map 0 = 3 status panels + item window, map 1 = item/equip window + the word atlas
  (right half: party names, menu words, buttons, digits, circled owner markers), map 2 = party of six.
  Code copies atlas rectangles by map position, e.g. owner markers $07:AC9F read $7F:1BA0 + 4 * owner
  (owner table $1A44: 0 none, 1-6 party, 7 = 使, which would name the 7th entry of 03F28A, an enemy: unused?).
- `tools/rpgui.py` + `tools/rpgui.json`: redraws each word into its rectangle (fonts in tools/rpgfont.py,
  matching the game's 1 px UI letters), then repacks the tile set (tiles whose every use is inside a word are
  reassigned; identical tiles merge). Budget is tight (244 of 264 reassignable): place text so it touches as
  few tile rows as possible. `python tools/rpgui.py sheet MAP OUT.png --en` previews; `build` -> asm/gen/rpg.asm
  (in place while the recompressed blocks fit, else relocated to $5F:C000 with the load lists repointed).

## Security-job RPG battle (verified in-game 2026-10-29: command panel Attack / Run / Items, party box)
- Tiles: file $1A:BEFF (0x0D3EFF, 2 palettes; load lists 0x045BA3/0x045BDE/0x045C19 -> VRAM $4400) + block
  0x0D3F41 = 310 tiles numbered $80-$1B5. Atlas: block 0x0D3A97 = one 32x32 map, decompressed to WRAM $7F:3000
  when the job starts (list entry 0x045C79); the battle map lives in WRAM $7F:4800 and windows are DMA'd from
  the atlas (e.g. command word: $7F:30A8 -> VRAM $40B8). 36 word slots of 5x2 cells: names, 混乱 盲目 しびれ,
  逃げる 攻げき 道具, 24 arts, 祈る, 死んだふり. LCD style: stroke colour 1 + drop shadow colour 3 (+1,+1).
- Same tool: set "battle" in tools/rpgui.json (214 of 259 reassignable tiles). The atlas block grew a few
  bytes, so build_asm relocates it to $5F:C000 and repoints 0x045C79.
- Checked in-game 2026-10-29 (docs/re/debug.md has the routes): arts icons + LCD art names (Specter), ailment
  words Dazed / Blind / Numb on the command LCD, Mudo and Ball Pops panels, field Arts list (script 03F07C),
  party-of-six pick (map 2). Map 2 had its own copy of the six names (rows 5-6), missed by the first pass: now
  words in rpgui.json; they share the atlas names' English tiles, so the budget did not move.

## Survey (graphics.md of the skill: every tile-drawn Japanese element)
| Screen | Element | Layer | Source | Status |
|---|---|---|---|---|
| all story screens | HUD 月 日 才 位 円 | BG3 | block 09874C | English (D9) |
| name entry | 削 終 keys | BG3 text | font glyphs 034F/0287 | English (DEL/END) |
| title | logo "ZERO4 R CHAMP", STORY / VS | ? | ? | already English in JP |
| file select | (text) | BG3 text | message 009258 | translated |
| security-job RPG | status labels (LV HP MP 力 体力 早さ 攻撃 防御), party names (あかざわ あかね しょうこ マリアン 無道 銀玉おやじ), buttons 道具 使う 捨てる 説明, tabs 戦闘アイテム 通常アイテム, 何を?, circled equip markers 主 あ マ し 無 銀, more | BG3 2bpp, chr $8000-$97FF | block 0E7011 + maps 0E5224 (section above) | English (D11), tools/rpgui.py; battle screen (block 0D3F41 + atlas 0D3A97) English too |
| shops (item/parts price lists) | small 円 after "…00" | BG3 | HUD block digit entry $0B (tiles $19E/$1AB), set in $00:AB68 (callers $00:A19A items, $01:CFD4, $03:D0BB parts) | English (D12): ¥ in front via PriceYen (asm/main.asm), glyph from tools/hudfont.py; checked in-game (boutique, 7-digit and 3-digit cases forced by a hook) |
| story item screen (event opcode 6C, list 0031C7) | circled 使 ("in use": item bit set in $1718) | BG3 | HUD block tiles $1A0-$1A1/$1AD-$1AE, placed by $00:9D10 from table $00:D6B8 | English (D13): circled ON (tools/hudfont.py); checked in-game with tools/debug/items.lua |
| race HUD | km / SEC / gear | | | already English |
| driving school, mahjong select, parking job | | | | no tile Japanese seen (parking HUD "¥00"? check) |
| tank battle (katashina) | | | | black in the tour run: re-check |
| VS tuning points ("YOUR POINT", after VS car select) | 18 part names + 終了 | BG3 2bpp | file 0x19185F / block 0x191881 (map 0x800 + tiles $80-$1BF), list entry 0x036DCB | English (tools/vspoints.py; story part names, Traction C. as in the story list); checked in-game incl. highlight and greyed bought parts |
| VS RANKING | banners 0-400/0-1000 ラップ / 最高速 TOP5, メドレー TOP5; default names チャンプ | BG1 4bpp; text | block 0x076E77 (two prebuilt maps + tiles); default table 0x177BE5 | English: LAP / SPEED / MEDLEY (tools/rankbanner.py), Champ (tools/vsrank.py); all 13 pages checked |
| car spec panel (VS car select) | small 円 after the price | BG1 4bpp | block 0x1B0002 tiles $E4 $E5 / $E8 $E9 | English: YEN (tools/carpanel.py) |
| staff credits (after the win ending; routine $0A:F703, script $0A:F457) | 47 lines of staff / companies, 16 px glyphs | BG3 2bpp (tiles + map at VRAM word $4000) | file 0x1B4DB8 / block 0x1B4DDA (0x1800 B of 64 B tilemap rows, tiles from $100); line list $0A:FA2F (value - $8000 = v, rows at block 2v / 2v+0x40); load list $0A:FE07 (pointer 0x057E09) | English (D16, tools/credits.py; 718 tiles, grown into unused VRAM to $3FF) |
| win ending scenes (finale 1F63EF group 0x11) | crowd, parade car, Media Rings backdrop, "Fin" | | | already English (sponsor logos are real brands) |
| story shop icon (Pro Street shops, sprite 0 at x 216 y 7) | 買う 売る チューン パーツ | OBJ 4bpp, VRAM word $6000 | block 0x1B8189 (64 tiles; four 32x32 icons in a 16-tile-wide sheet) | English: BUY SELL TUNE PARTS (D17, tools/shopicons.py); BUY checked in-game |
| story parts shop / tune shop (Pro Street, shop type $17F9+$17E2 = 3 / 2; route in docs/re/debug.md) | item grid prices, names, descriptions, tune list | | | English; all 12 parts and 6 tunes checked; buy prompt fixed (D17) |
| Tank Battle minigame (warp: `warp.py room --var STUB=0x01F758`; title, attract help, VS.MAN / VS.COM) | logo 戦車対戦; help screens; power-up icons 小 中 大 LIFE, 連 | OBJ 4bpp sprite block 0x1CB0F6 (logo $180 $184 $1C8 $1CC + tops $188 $18C $168-$17F, icons $100-$11F); BG3 maps block 0x1CE26E over font 0x1CDAD4 | English (D18, tools/tanklogo.py + tools/tankhelp.py); title, attract and a VS.MAN game checked |
| Roach Panic minigame (warp: `warp.py room --var STUB=0x01F733`; title, INFORMATION, stage select, play) | logo ゴキブリ; 4 info pages; HUD 新築 築 年 残り 匹; これでいいですか？ はい いいえ | title BG1 block 0x18E366; info BG3 maps block 0x18F0EE (font 0x1CDAD4, bomb icons are sprites); HUD/banners 4bpp block 0x189656 | English (D19); title, 3 info pages, HUD checked in-game; clear message and banner from the generated data only (not reached) |
| VS 2-4 player car setup (TUNE / PARTS panels; debug.md for the multitap setup) | label buttons CPUチューン ポート研磨 ボアアップ 軽量化 エアロチューン, スモール/ミドル/ビッグターボ スーパー/ハイパーチャージャー インタークーラー ノーマル/スリック/レイン/スタッドレスタイヤ オート/マニュアルクラッチ | BG2 block 0x182D29 (file 0x182D27, load list 0x036DB6): 32x32 label sheet + tiles from $40 | English (D21, tools/vsparts.py); checked in game, all modes 2-4 players |
| VS race result sprites | FLYING / WIN! / DRAW, course + RANKING label | OBJ | | already English (OBJ dump in a VS race); the player car never leaves neutral from scripted input, original too |

Static sweep: `tools/re/blocks.py` -> 563 blocks in work/re/blocks/ (match with `vramfind.py DUMP work/re/blocks`).
