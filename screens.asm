; ============================================================
; screens.asm - start screen, instructions screen, end screen
; (Phase I screens; each one is now a subroutine)
; ============================================================

; ------------------------------------------------------------
; startscreen - big block letters "CATCH / SCORE"
; ------------------------------------------------------------
startscreen:
            call clrscr
            call drawborder

            ; shadow of CATCH (one cell down and right)
            mov ax, 3
            push ax                     ; row
            mov ax, 4
            push ax                     ; column
            mov ax, 0x01
            push ax                     ; dark blue
            mov ax, w_catch
            push ax                     ; word = C A T C H
            mov ax, font
            push ax                     ; letter shapes
            call drawword
            ; CATCH in light blue
            mov ax, 2
            push ax
            mov ax, 3
            push ax
            mov ax, 0x09
            push ax
            mov ax, w_catch
            push ax
            mov ax, font
            push ax
            call drawword
            ; shadow of SCORE
            mov ax, 9
            push ax
            mov ax, 21
            push ax
            mov ax, 0x06
            push ax                     ; brown
            mov ax, w_score
            push ax
            mov ax, font
            push ax
            call drawword
            ; SCORE in yellow
            mov ax, 8
            push ax
            mov ax, 20
            push ax
            mov ax, 0x0E
            push ax
            mov ax, w_score
            push ax
            mov ax, font
            push ax
            call drawword

            ; decoration: falling objects around the title
            mov ax, 3
            push ax
            mov ax, 66
            push ax
            mov ax, star
            push ax
            call drawobj
            mov ax, 3
            push ax
            mov ax, 72
            push ax
            mov ax, coin
            push ax
            call drawobj
            mov ax, 9
            push ax
            mov ax, 6
            push ax
            mov ax, apple
            push ax
            call drawobj
            mov ax, 9
            push ax
            mov ax, 12
            push ax
            mov ax, bomb
            push ax
            call drawobj
            mov ax, 16
            push ax
            mov ax, 10
            push ax
            mov ax, coin
            push ax
            call drawobj
            mov ax, 16
            push ax
            mov ax, 68
            push ax
            mov ax, star
            push ax
            call drawobj
            mov ax, 19
            push ax
            mov ax, 16
            push ax
            mov ax, bomb
            push ax
            call drawobj
            mov ax, 19
            push ax
            mov ax, 60
            push ax
            mov ax, cross
            push ax
            call drawobj
            mov ax, 19
            push ax
            mov ax, 38
            push ax
            mov ax, basket
            push ax
            call drawobj

            ; ground under the basket
            mov ax, 22
            push ax
            mov ax, 1
            push ax
            mov ax, 1
            push ax
            mov ax, 78
            push ax
            mov ax, 0x06DF
            push ax
            call fillrect

            ; tagline
            mov ax, 15
            push ax
            mov ax, (80 - s_sub_len) / 2
            push ax
            mov ax, 0x0B
            push ax
            mov ax, s_sub
            push ax
            call printstr
            ; press enter prompt
            mov ax, 18
            push ax
            mov ax, (80 - s_enter_len) / 2
            push ax
            mov ax, 0x0F
            push ax
            mov ax, s_enter
            push ax
            call printstr

            call waitenter              ; page 1 -> page 2 on Enter
            ret

; ------------------------------------------------------------
; instrscreen - how to play
; ------------------------------------------------------------
instrscreen:
            call clrscr
            call drawborder

            ; page heading
            mov ax, 2
            push ax
            mov ax, (80 - s_how_len) / 2
            push ax
            mov ax, 0x0E
            push ax
            mov ax, s_how
            push ax
            call printstr

            ; header: score objects
            mov ax, 5
            push ax
            mov ax, 14
            push ax
            mov ax, 0x0A
            push ax
            mov ax, s_hdr1
            push ax
            call printstr
            ; coin sprite + label
            mov ax, 6
            push ax
            mov ax, 14
            push ax
            mov ax, coin
            push ax
            call drawobj
            mov ax, 7
            push ax
            mov ax, 18
            push ax
            mov ax, 0x0F
            push ax
            mov ax, s_coin
            push ax
            call printstr
            ; apple sprite + label
            mov ax, 6
            push ax
            mov ax, 34
            push ax
            mov ax, apple
            push ax
            call drawobj
            mov ax, 7
            push ax
            mov ax, 38
            push ax
            mov ax, 0x0F
            push ax
            mov ax, s_apple
            push ax
            call printstr
            ; star sprite + label
            mov ax, 6
            push ax
            mov ax, 54
            push ax
            mov ax, star
            push ax
            call drawobj
            mov ax, 7
            push ax
            mov ax, 58
            push ax
            mov ax, 0x0F
            push ax
            mov ax, s_star
            push ax
            call printstr

            ; header: game ending objects
            mov ax, 10
            push ax
            mov ax, 14
            push ax
            mov ax, 0x0C
            push ax
            mov ax, s_hdr2
            push ax
            call printstr
            ; bomb sprite + label
            mov ax, 11
            push ax
            mov ax, 24
            push ax
            mov ax, bomb
            push ax
            call drawobj
            mov ax, 12
            push ax
            mov ax, 28
            push ax
            mov ax, 0x0F
            push ax
            mov ax, s_bomb
            push ax
            call printstr
            ; cross sprite + label
            mov ax, 11
            push ax
            mov ax, 48
            push ax
            mov ax, cross
            push ax
            call drawobj
            mov ax, 12
            push ax
            mov ax, 52
            push ax
            mov ax, 0x0F
            push ax
            mov ax, s_cross
            push ax
            call printstr

            ; player sprite + label
            mov ax, 15
            push ax
            mov ax, 14
            push ax
            mov ax, basket
            push ax
            call drawobj
            mov ax, 16
            push ax
            mov ax, 18
            push ax
            mov ax, 0x0B
            push ax
            mov ax, s_basket
            push ax
            call printstr

            ; instructions
            mov ax, 18
            push ax
            mov ax, (80 - s_inst1_len) / 2
            push ax
            mov ax, 0x07
            push ax
            mov ax, s_inst1
            push ax
            call printstr
            mov ax, 19
            push ax
            mov ax, (80 - s_inst2_len) / 2
            push ax
            mov ax, 0x07
            push ax
            mov ax, s_inst2
            push ax
            call printstr
            mov ax, 20
            push ax
            mov ax, (80 - s_inst3_len) / 2
            push ax
            mov ax, 0x07
            push ax
            mov ax, s_inst3
            push ax
            call printstr

            ; press enter prompt
            mov ax, 22
            push ax
            mov ax, (80 - s_play_len) / 2
            push ax
            mov ax, 0x0A
            push ax
            mov ax, s_play
            push ax
            call printstr

            call waitenter              ; page 2 -> game on Enter
            ret

; ------------------------------------------------------------
; endscreen - game over, reason and final score
; ------------------------------------------------------------
endscreen:  call clrscr
            call drawborder

            ; a bomb above the message
            mov ax, 4
            push ax
            mov ax, 38
            push ax
            mov ax, bomb
            push ax
            call drawobj
            ; GAME OVER
            mov ax, 8
            push ax
            mov ax, (80 - s_over_len) / 2
            push ax
            mov ax, 0x0C
            push ax
            mov ax, s_over
            push ax
            call printstr
            ; reason (time up or bomb / cross caught)
            cmp word [reason], 0
            jne es_hit
            mov ax, 10
            push ax
            mov ax, (80 - s_timeup_len) / 2
            push ax
            mov ax, 0x0E
            push ax
            mov ax, s_timeup
            push ax
            call printstr
            jmp es_score
es_hit:     mov ax, 10
            push ax
            mov ax, (80 - s_hit_len) / 2
            push ax
            mov ax, 0x0E
            push ax
            mov ax, s_hit
            push ax
            call printstr
es_score:   ; FINAL SCORE: label (col 31) and value (col 44)
            mov ax, 13
            push ax
            mov ax, 31
            push ax
            mov ax, 0x0F
            push ax
            mov ax, s_final
            push ax
            call printstr
            mov ax, 13
            push ax
            mov ax, 44
            push ax
            mov ax, 0x0E
            push ax
            push word [score]
            mov ax, 4
            push ax
            call printnum
            ; exit prompt
            mov ax, 17
            push ax
            mov ax, (80 - s_exit_len) / 2
            push ax
            mov ax, 0x0A
            push ax
            mov ax, s_exit
            push ax
            call printstr

            call waitenter
            call clrscr
            ret