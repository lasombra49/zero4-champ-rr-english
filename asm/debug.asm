; Zero4 Champ RR - DEBUG BUILD ONLY (build.py --debug -> build/zero4rr_debug.sfc). Never in the release.
; Scene warp: when a script writes a scene stub address to !warp+1..3 and sets !warp, the event VM's next opcode
; fetch runs that stub as a nested call, exactly like event opcode 04 ($00:8E39) but without advancing the
; current script afterwards, so the hub resumes where it was when the scene ends. docs/re/debug.md
lorom

!warp = $7FFFF8             ; 1 = run the stub at !warp+1 (24-bit) on the next opcode fetch

org $008D4B                 ; opcode fetch: LDA [$5E] / TAX / LDA $8D5B,x (6 bytes)
    jml DebugFetch
    nop
    nop

org $5FB000
DebugFetch:                 ; A8 X8, inside the JSL $008D4B frame from the VM loop at $00:8D32
    lda.l !warp
    bne .warp
    lda [$5E]
    tax
    lda.l $008D5B,x
    jml $008D51
.warp:
    lda #$00
    sta.l !warp
    lda.l !warp+1
    sta $00
    lda.l !warp+2
    sta $01
    lda.l !warp+3
    sta $02
    lda $5E
    pha
    lda $5F
    pha
    lda $60
    pha
    lda $61
    pha
    lda $62
    pha
    lda $63
    pha
    jsl $008E84             ; JML [$0000]: the stub sets the scene, runs its own VM session, RTLs at its end
    pla
    sta $63
    pla
    sta $62
    pla
    sta $61
    pla
    sta $60
    pla
    sta $5F
    pla
    sta $5E
    rtl                     ; back to the VM loop; the interrupted opcode runs on the next fetch
assert pc() <= $5FC000
