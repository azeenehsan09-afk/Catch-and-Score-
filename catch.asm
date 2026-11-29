; ============================================================
; COAL Project - CATCH & SCORE   (Phase II - complete game)
;
; Theme   : Coins / Apples / Stars  -> Basket -> Bombs / Crosses
;
; Files   : catch.asm   (this file - main program)
;           data.asm    (variables, sprites, font, strings)
;           video.asm   (drawing / printing subroutines)
;           screens.asm (start, instructions and end screens)
;           interrupts.asm (timer + keyboard interrupts)
;           game.asm    (falling objects, game loop)
;
; Build   : nasm catch.asm -o catch.com
; ============================================================

[org 0x0100]
 jmp start

%include "data.asm"
%include "video.asm"
%include "screens.asm"
%include "ints.asm"
%include "game.asm"

; ============================================================
; MAIN PROGRAM
; ============================================================
start:      call startscreen            ; page 1 : title, Enter
            call instrscreen            ; page 2 : instructions, Enter
            call playgame               ; the 2 minute game
            call endscreen              ; final score, Enter

            mov ax, 0x4c00              ; terminate program
            int 0x21