; Zero4 Champ RR English patch - engine changes (asar 1.91). Applied by build.py after text relocation.
; Hook list and reasons: docs/re/hooks.md
lorom

; ---------------------------------------------------------------------------------------------------------------
; RAM ($7F:FFF0-FFFF: only the boot RAM clear writes here; checked with watch.lua, re-check in races)
!px     = $7FFFF0   ; pixel x of the next glyph in the current line
!last43 = $7FFFF1   ; $43 (char counter) after our last draw: a different value means someone moved the cursor
!last44 = $7FFFF2   ; $44 (line) after our last draw
!curw   = $7FFFF3   ; advance of the glyph just rendered by $00:DBC0
!fresh  = $7FFFF4   ; 1 = a glyph was rendered since the last draw (0 = padding call with a blank glyph)
!off    = $7FFFF5   ; draw offset inside a fixed 12 px cell (name-entry keyboard), 0 elsewhere
!ow     = $0C       ; DP scratch: 1 = overwrite the first column instead of OR
!lim    = $0D       ; DP scratch: byte limit inside the 3-column window (clips at the line's last column)

; ---------------------------------------------------------------------------------------------------------------
; Hook 1: $00:DBEC in the glyph fetch ($00:DBC0) - the code is in $00 (low) / $01 (prefix); look up its advance.
org $00DBEC
    jml VwfWidth            ; replaces LDA $5A / ASL A / TAX (4 bytes)

; Hook 2: $00:DC5E, the glyph placement routine (JSR'd). Replaced whole: pixel cursor instead of 12 px cells.
org $00DC5E
    jml VwfDraw

; List item padding $00:D91C: was `while $43 < $56: pad`, which never ran for items of $56+ glyphs (narrow VWF
; text, e.g. "Diamond Ring" in a 8-cell field), so the field's last column kept old pixels. Now it pads at least
; once; VwfDraw's pad path stops at the field end and holds $43 below $56 until then.
org $00D91C
ListPad:                    ; (a numeric branch target, bcc $D91C, assembles as a raw +$1C offset in asar 1.91)
    jsr $DC5E
    lda $43
    cmp $56
    bcc ListPad
    nop
    nop                     ; falls into STZ $42 / RTL at $00:D927

; Save/file slots: the day-count label (日目 -> " days", table 00936F) is drawn once into a template ($01:88B4,
; 2 cells) and its first 3 tilemap columns are copied into each slot line ($01:8BBB loop). English needs 4
; columns (the slot line has blank cells before the window frame): 3 cells, copy 4 columns.
org $0188B5
    db $03
org $018BCA
    db $08
org $018C50
    db $36                  ; slot line recolour loop: 0x34 -> 0x36 bytes (one more column)
org $018C81
    db $36                  ; slot line DMA size, top row: 0x34 -> 0x36 bytes
org $018CB5
    db $36                  ; slot line DMA size, bottom row
org $018B99
    jml SlotDaysBlank       ; was CMP #$00 / BNE $8BCD (empty slot: no label, so blank the extra column)

; Per-character DMA: 3 tile columns (96 bytes) instead of 2, since a shifted glyph can span three.
org $00DBA9
    lda #$60

; ---------------------------------------------------------------------------------------------------------------
incsrc "gen/reloc.asm"

org $5F8000
VwfWidth:                   ; A8 X8
    ; name-entry keyboard (table 009A9D): fixed 12 px cells, so the letters stay on the cursor grid.
    ; Test the text pointer $45-$47 against the keyboard block [!T, !E] ($3F-$41 is not enough: scene
    ; dialogue reads through $5B and leaves $3F pointing at the keyboard after name entry).
    ; The name field under the keyboard prints from RAM $00:1805-$180C (logged at $00:DBC0), so that too.
    lda $47
    bne .kbd
    rep #$20
    lda $45
    cmp.w #$1805
    bcc .vwf16
    cmp.w #$180D
    bcs .vwf16
    bra .fixed
.kbd:
    cmp.b #!T_009A9D>>16
    bne .vwf
    rep #$20
    lda $45
    cmp.w #!T_009A9D&$FFFF
    bcc .vwf16
    cmp.w #(!E_009A9D&$FFFF)+1
    bcs .vwf16
.fixed:
    sep #$20
    lda #$00                ; centre the glyph in its cell: !off = (12 - width) / 2 (1-byte codes only)
    ldx $01
    bne .fxoff
    ldx $00
    lda #12
    sec
    sbc.l Widths,x
    bcs +
    lda #$00
+   lsr a
.fxoff:
    sta.l !off
    lda #12
    bra .set
.vwf16:
    sep #$20
.vwf:
    lda #$00
    sta.l !off
    lda $01
    bne .two
    ldx $00
    lda.l Widths,x
    bra .set
.two:
    cmp #$04
    bne .jp
    lda $00
    sec
    sbc #$76
    bcc .jp
    cmp #$0A
    bcs .jp
    tax
    lda.l Widths2,x
    bra .set
.jp:
    lda #12
.set:
    sta.l !curw
    lda #$01
    sta.l !fresh
    lda $5A                 ; displaced code
    asl a
    tax
    jml $00DBF0

VwfDraw:                    ; A8 X8. In: glyph in $06C0 (left col 32 B) / $06E0 (right col), $43 char, $44 line
    ; cursor sync: if the game moved $43/$44 since our last draw, restart px from the 12 px grid
    stz !ow
    lda $43
    cmp.l !last43
    bne .resync
    lda $44
    cmp.l !last44
    beq .synced
.resync:
    lda $43
    asl a
    clc
    adc $43                 ; *3
    asl a
    asl a                   ; *12
    sta.l !px
    lda #$01
    sta !ow
.synced:
    ; tiles per line in 8x8 units, as the original: (3*$56+1)/2 columns -> *2 units per line... per original
    lda $56
    asl a
    clc
    adc $56
    inc a
    lsr a
    sta $4202               ; columns per line (= 30 for a 20-char box)
    sta $0B
    lda $44
    asl a
    sta $4203               ; product = line * columns * 2 (units of 8x8 tiles)
    lda.l !px
    clc
    adc.l !off              ; centring offset (keyboard cells), 0 elsewhere
    and #$07
    sta $07                 ; shift
    bne +
    lda #$01
    sta !ow                 ; glyph starts on a column boundary: overwrite
+   lda.l !px
    clc
    adc.l !off
    lsr a
    lsr a
    lsr a
    sta $0A                 ; first column
    ; byte limit: (columns - col) * 32, capped at 96
    lda $0B
    sec
    sbc $0A
    cmp #$03
    bcc +
    lda #$03
+   asl a
    asl a
    asl a
    asl a
    asl a
    sta !lim
    rep #$20
    lda $0A
    and #$00FF
    asl a                   ; units
    clc
    adc $4216               ; + line base
    asl a
    asl a
    asl a                   ; VRAM word offset (8 words per 8x8 2bpp tile)
    sta $04
    asl a                   ; bytes
    clc
    adc $57
    sta $00
    sep #$20
    lda $59
    sta $02
    lda.l !fresh
    bne .glyph
    ; padding call (blank glyph after a string ended, e.g. list items at $00:D912): blank this window - the
    ; first column right of the cursor (its left $07 px keep the previous glyph's tail), then the next two
    ; columns - instead of OR-ing a blank glyph, which left old text in the field ("Baton ... rs").
    ; Nothing to clear once px is at the field end ($56 * 12 px): the forced first call from $00:D91C lands here
    ; for items that already fill their field.
    lda $56
    asl a
    clc
    adc $56
    asl a
    asl a
    bcs .padgo              ; field end past 255 px
    cmp.l !px
    beq .padskip
    bcs .padgo
.padskip:
    jmp .padend
.padgo:
    ldx $07
    lda.l KeepMask,x
    sta $08
    ldy #$00
.pad:
    lda [$00],y
    and $08
    sta [$00],y
    tya
    clc
    adc #$20
    cmp !lim
    bcs .padn
    tay
    lda #$00
    sta [$00],y
    tya
    clc
    adc #$20
    cmp !lim
    bcs .padn
    tay
    lda #$00
    sta [$00],y
.padn:
    tya
    and #$1F
    inc a
    tay
    cpy #$20
    bcc .pad
    jmp .padadv
.glyph:
    ; draw: 32 rows-bytes, each shifted right by $07 across up to 3 columns
    ldx #$00
.loop:
    stx $06
    lda $06E0,x
    sta $08
    stz $09
    lda $06C0,x
    ldy $07
    beq .noshift
.sh:
    lsr a
    ror $08
    ror $09
    dey
    bne .sh
.noshift:
    ldy $06
    ldx !ow
    bne .over
    ora [$00],y
.over:
    sta [$00],y
    tya
    clc
    adc #$20
    cmp !lim
    bcs .next
    tay
    lda $08
    sta [$00],y
    tya
    clc
    adc #$20
    cmp !lim
    bcs .next
    tay
    lda $09
    sta [$00],y
.next:
    ldx $06
    inx
    cpx #$20
    bcc .loop
    ; advance
    lda.l !curw
    clc
    adc.l !px
    sta.l !px
    lda #$00
    sta.l !fresh
    bra .count
.padadv:
    ; padding: step 16 px (window = 3 columns, so the windows overlap) and hold $43 until px passes the
    ; field end ($56 * 12 px): VWF text is narrower than the 12 px cells, so the game's own padding count
    ; ($56 - glyphs) stopped short of the field end and its last columns kept old pixels.
    lda.l !px
    clc
    adc #16
    bcs .padend             ; px overflow: stop
    sta.l !px
    lda $56
    asl a
    clc
    adc $56
    asl a
    asl a                   ; field end in px (carry: past 255, valid for $56 <= 42)
    bcs .stamp              ; field ends past 255 px: go on until px overflows
    cmp.l !px
    bcc .padend
    beq .padend
    lda $43                 ; not there yet: the game calls again while $43 < $56; an item with $56 or more
    cmp $56                 ; glyphs (narrow VWF letters) needs $43 held below $56 to keep padding
    bcc .stamp
    lda $56
    dec a
    sta $43
    bra .stamp
.padend:
    lda $56
    sta $43                 ; ends the game's padding loop ($43 >= $56)
    bra .stamp
.count:
    inc $43
.stamp:
    lda $43
    sta.l !last43
    lda $44
    sta.l !last44
    ; DMA window: 3 columns from the first, moved left if it would pass the line's last column
    lda $0B
    sec
    sbc #$03
    bcc .done               ; line shorter than 3 columns: leave as is
    cmp $0A
    bcs .done               ; col <= columns-3: fine
    ; d = col - (columns-3); $04 -= d*16 words, $00 -= d*32 bytes
    sta $08
    lda $0A
    sec
    sbc $08
    rep #$20
    and #$00FF
    asl a
    asl a
    asl a
    asl a
    sta $08
    lda $04
    sec
    sbc $08
    sta $04
    lda $08
    asl a
    sta $08
    lda $00
    sec
    sbc $08
    sta $00
    sep #$20
.done:
    jml $00DCD6             ; an RTS in bank $00 (the routine was JSR'd)

; ---------------------------------------------------------------------------------------------------------------
; HUD month name (D9 revised): the month field calls the game's number drawer $02:8125 with 3 dummy digits at
; columns 2-4, then overwrites the 3x2 tile words it queued in its buffer with the month's letters (digit
; style, palette 0 | $0B like the digits). Buffer = ($2F:$2E before the call) * 2 in bank $7E/$7F: top row,
; then the bottom row count*2 bytes later (docs/re/graphics.md, HUD). Month = BCD $1780 (01-12).
MonthDraw:                  ; A8 X8, called with JSL in place of the month's JSL $028125
    lda $2F
    pha
    lda $2E
    pha
    lda #$42                ; VRAM $4A42: row 18, column 2
    sta $00
    lda #$03
    sta $02
    lda #$01                ; non-zero dummy digits (the drawer blanks leading zeros)
    sta $F0
    sta $F1
    sta $F2
    jsl $028125
    pla
    asl a
    sta $03
    pla
    rol a
    sta $04
    lda #$3F
    rol a
    sta $05                 ; [$03] = top row of this field's buffer
    lda.l $001780           ; BCD month -> 0..11
    and #$0F
    sta $06
    lda.l $001780
    and #$F0
    beq +
    lda #10
+   clc
    adc $06
    dec a
    cmp #12
    bcc +
    lda #$00                ; out of range: show JAN rather than garbage
+   sta $06
    asl a
    adc $06                 ; *3 (carry clear: a <= 22)
    tax
    lda #$21
    ora $0B
    sta $07                 ; high byte: tile bit 8, priority, palette 0 (+4 when the game highlights it)
    ldy #$00
.top:
    lda.l MonthTiles,x
    sta [$03],y
    iny
    lda $07
    sta [$03],y
    iny
    inx
    cpy #$06
    bcc .top
    dex
    dex
    dex
.bot:
    lda.l MonthTiles,x
    inc a                   ; bottom tile = top + 1
    sta [$03],y
    iny
    lda $07
    sta [$03],y
    iny
    inx
    cpy #$0C
    bcc .bot
    rtl

incsrc "gen/hud_months.asm"

; ---------------------------------------------------------------------------------------------------------------
; Shop price lists ($00:AB68, called by the item and parts list drawers): 8 digit cells $F0-$F7 were
; [price/100 as 5 BCD digits][0][0][small 円], leading zeros blanked. English: shift the digits one cell right
; (the 円 cell takes the last 0) and put the ¥ (digit entry $0B, redrawn by tools/hudfont.py) in the cell before
; the first digit; 7-digit prices put it in cell 0, so it always fits and the right edge stays.
PriceYen:                   ; A8 X8, from $00:ABAF; $F0-$F4 hold the digits (F0 = millions)
    ldx #$04
.shift:
    lda $F0,x
    sta $F1,x
    dex
    bpl .shift
    stz $F0
    stz $F6
    stz $F7
    ldx #$00
.lead:
    lda $F0,x
    bne .found
    lda #$0A                ; blank
    sta $F0,x
    inx
    cpx #$06
    bcc .lead
.found:
    lda #$0B                ; ¥ (x >= 1: cell 0 was zero)
    sta $EF,x
    jml $00ABC6             ; the game's draw

; Save slots, empty slot: the " days" label copy (which now also fills column 29, the extra uploaded column) is
; skipped, so that column kept a stale tile (QA tour: marks after "No Data"). Blank it like the digit cells.
SlotDaysBlank:              ; A8 X8, from $01:8B99 with the pulled flag in A; Y = 16, [$00] / [$03] = line rows
    cmp #$00
    bne .empty
    jml $018B9D             ; slot with data: copy the label as before
.empty:
    lda #$80                ; tile $2580, the blank of the digit cells
    sta [$00],y
    sta [$03],y
    iny
    lda #$25
    sta [$00],y
    sta [$03],y
    rtl                     ; was BNE $8BCD (RTL)

KeepMask:                  ; padding: keep the left n px of the first column (n = shift 0-7)
    db $00,$80,$C0,$E0,$F0,$F8,$FC,$FE
Widths:
    incbin "gen/widths.bin"
Widths2:
    incbin "gen/widths2.bin"
assert pc() <= $5F9000

incsrc "gen/font.asm"
incsrc "gen/kbd.asm"        ; name-entry key labels DEL / END (tools/kbdglyphs.py)
incsrc "gen/hud.asm"        ; HUD block (labels YRS / NO. / YEN, month letters), relocated (tools/hudfont.py)
incsrc "gen/rpg.asm"        ; security-job RPG interface words (tools/rpgui.py, tools/rpgui.json)
incsrc "gen/vspoints.asm"   ; VS tuning-points screen part names (tools/vspoints.py)
incsrc "gen/vsmenu.asm"     ; VS menu field widths for the English (tools/vsmenu.py)
incsrc "gen/vsrank.asm"     ; VS ranking default record names (tools/vsrank.py)
incsrc "gen/rankbanner.asm" ; VS ranking banners LAP / SPEED / MEDLEY (tools/rankbanner.py)
incsrc "gen/carpanel.asm"   ; car spec panel price unit YEN (tools/carpanel.py)
incsrc "gen/shortarts.asm"  ; RPG field Arts popups read short art names (tools/shortarts.py)
incsrc "gen/credits.asm"    ; staff credits in English (tools/credits.py)
incsrc "gen/shopicons.asm"  ; story shop icons BUY / SELL / TUNE / PARTS (tools/shopicons.py)
incsrc "gen/tankhelp.asm"   ; Tank Battle help screens (tools/tankhelp.py)
incsrc "gen/tanklogo.asm"   ; Tank Battle title logo, power-up icons (tools/tanklogo.py)
incsrc "gen/roachinfo.asm"  ; Roach Panic INFORMATION pages (tools/roachinfo.py)
incsrc "gen/roachgfx.asm"   ; Roach Panic HUD words and Is this OK? banner (tools/roachgfx.py)
incsrc "gen/roachlogo.asm"  ; Roach Panic title ROACH (tools/roachlogo.py)
incsrc "gen/setupicons.asm" ; race setup icon labels, driving-school pedal labels (tools/setupicons.py)
incsrc "gen/vsparts.asm"    ; VS car setup TUNE / PARTS label buttons (tools/vsparts.py)

org $00ABAF
    jml PriceYen            ; was STZ $F5 / STZ $F6 / LDA #$0B / STA $F7 + the leading-zero loop (to $ABC6)

; HUD layout hooks (D9 revised): month name via MonthDraw, day one column right, rank digits after "NO."
org $028034
    jsl MonthDraw           ; was JSL $028125 for the 2 month digits at $4A41
org $028049
    db $46                  ; day: VRAM $4A45 -> $4A46 (columns 6-7)
org $0280BA
    db $51                  ; rank: VRAM $4A4F -> $4A51 (columns 17-19, after the NO. label at 15-16)
