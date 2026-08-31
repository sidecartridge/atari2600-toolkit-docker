; ---------------------------------------------------------------
; Rainbow: the classic "hello world" of the Atari 2600.
; Paints every visible scanline with a different background color.
; Assemble with: vcs2600 dasm (see the Makefile in this folder)
; ---------------------------------------------------------------

        processor 6502
        include "vcs.h"
        include "macro.h"

        seg code
        org $F000

Reset
        CLEAN_START

StartFrame
; Start of vertical sync (3 scanlines)
        lda #2
        sta VSYNC
        REPEAT 3
        sta WSYNC
        REPEND
        lda #0
        sta VSYNC

; Vertical blank (37 scanlines)
        ldx #37
VerticalBlank
        sta WSYNC
        dex
        bne VerticalBlank
        lda #0
        sta VBLANK

; Visible picture (192 scanlines): one color per line
        ldx #192
Visible
        stx COLUBK
        sta WSYNC
        dex
        bne Visible

; Overscan (30 scanlines), with the beam blanked again
        lda #2
        sta VBLANK
        ldx #30
Overscan
        sta WSYNC
        dex
        bne Overscan

        jmp StartFrame

; Interrupt/reset vectors
        org $FFFC
        .word Reset             ; RESET
        .word Reset             ; IRQ/BRK
