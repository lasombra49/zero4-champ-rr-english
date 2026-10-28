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
    lda.l !fresh
    bne +
    lda #12                 ; padding call (blank cell): keep the original 12 px step
    bra ++
+   lda.l !curw
++  clc
    adc.l !px
    sta.l !px
    lda #$00
    sta.l !fresh
    inc $43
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

Widths:
    incbin "gen/widths.bin"
Widths2:
    incbin "gen/widths2.bin"
assert pc() <= $5F9000

incsrc "gen/font.asm"
incsrc "gen/kbd.asm"        ; name-entry key labels DEL / END (tools/kbdglyphs.py)
incsrc "gen/hud.asm"        ; HUD labels / YRS RANK YEN, recompressed block $13:874C (tools/hudfont.py)
