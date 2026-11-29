; ============================================================
; game.asm - Phase II gameplay
;   * random numbers, falling objects, collision, scoring
;   * HUD, game setup and the main game loop
; (interrupt routines are in interrupts.asm)
; ============================================================

; ------------------------------------------------------------
; seedrand - seeds the generator from the real time clock
; (ports 70h/71h: command 0 = seconds, command 2 = minutes)
; ------------------------------------------------------------
seedrand:   push ax
            mov al, 0
            out 0x70, al
            jmp sr1                     ; waste one instruction time
sr1:        in al, 0x71
            mov ah, al
            mov al, 2
            out 0x70, al
            jmp sr2
sr2:        in al, 0x71
            xor [seed], ax
            pop ax
            ret

; ------------------------------------------------------------
; random - returns a 16 bit pseudo random number in AX
; seed = seed * 25173 + 13849
; ------------------------------------------------------------
random:     push dx
            mov ax, [seed]
            mov dx, 25173
            mul dx
            add ax, 13849
            mov [seed], ax
            xchg al, ah                 ; return the high byte in AL (better random bits)
            pop dx
            ret

; ------------------------------------------------------------
; spawn - puts object number SI/2 at the top at a random
; column with a random type (coin, apple, star, bomb, cross)
; Parameter: si = object index * 2
; ------------------------------------------------------------
spawn:      push ax
            push bx
            push dx
            call random
            xor dx, dx
            mov bx, 78                  ; columns 0..77
            div bx                      ; dx = remainder = column
            mov [objcol+si], dx
            call random
            xor dx, dx
            mov bx, 10                  ; ten slots in typetab
            div bx
            mov bx, dx
            mov al, [typetab+bx]        ; type offset 0,2,4,6,8
            xor ah, ah
            mov [objtype+si], ax
            mov word [objrow+si], 2     ; top of the play area
            pop dx
            pop bx
            pop ax
            ret

; ------------------------------------------------------------
; drawobjs - draws every falling object
; ------------------------------------------------------------
drawobjs:   push bx
            push si
            xor si, si
do2_next:   push word [objrow+si]
            push word [objcol+si]
            mov bx, [objtype+si]
            push word [spritetab+bx]
            call drawobj
            add si, 2
            cmp si, NOBJ*2
            jb do2_next
            pop si
            pop bx
            ret

; ------------------------------------------------------------
; drawplayer - draws the basket at (PROW, pcol)
; ------------------------------------------------------------
drawplayer: push ax
            mov ax, PROW
            push ax
            push word [pcol]
            mov ax, basket
            push ax
            call drawobj
            pop ax
            ret

; ------------------------------------------------------------
; moveplayer - moves the basket two columns in direction dir
; and keeps it inside the screen (columns 0..77)
; ------------------------------------------------------------
moveplayer: push ax
            cmp word [dir], 0
            je mp_done                  ; not moving
            mov ax, PROW
            push ax
            push word [pcol]
            call eraseobj               ; remove at old position
            mov ax, [dir]
            shl ax, 1                   ; dir * 2 columns
            add [pcol], ax
            cmp word [pcol], 0
            jge mp_right
            mov word [pcol], 0          ; left wall
mp_right:   cmp word [pcol], 77
            jle mp_done
            mov word [pcol], 77         ; right wall
mp_done:    pop ax
            ret

; ------------------------------------------------------------
; fallone - one fall step for the object at index SI
; erase, move one row down, test collection, redraw
; ------------------------------------------------------------
fallone:    push ax
            push bx
            push word [objrow+si]
            push word [objcol+si]
            call eraseobj               ; remove from old position
            inc word [objrow+si]        ; fall one row
            cmp word [objrow+si], 18
            jb fo_draw                  ; not near the basket yet
            cmp word [objrow+si], PROW
            ja fo_miss                  ; went below the basket
            mov ax, [objcol+si]
            add ax, 2
            cmp ax, [pcol]              ; objcol+2 >= pcol ?
            jl fo_draw
            mov ax, [pcol]
            add ax, 2
            cmp ax, [objcol+si]         ; pcol+2 >= objcol ?
            jl fo_draw
            mov bx, [objtype+si]        ; caught: which type?
            cmp bx, 6
            jae fo_bad                  ; bomb or cross
            mov ax, [points+bx]
            add [score], ax             ; add 5 / 10 / 15 points
            call spawn                  ; new object at the top
            jmp fo_done
fo_bad:     mov byte [endflag], 1       ; game over
            mov word [reason], 1
            jmp fo_done
fo_miss:    call spawn                  ; missed, new object
            jmp fo_done
fo_draw:    push word [objrow+si]
            push word [objcol+si]
            mov bx, [objtype+si]
            push word [spritetab+bx]
            call drawobj
fo_done:    pop bx
            pop ax
            ret

; ------------------------------------------------------------
; fallall - one fall step for all objects
; ------------------------------------------------------------
fallall:    push si
            xor si, si
fa_next:    cmp byte [endflag], 0       ; game already over? stop moving objects
            jne fa_done
            call fallone
            add si, 2
            cmp si, NOBJ*2
            jb fa_next
fa_done:    pop si
            ret

; ------------------------------------------------------------
; showhud - time (left, 3 digits) and score (top right, 4 digits)
; ------------------------------------------------------------
showhud:    push ax
            mov ax, 0
            push ax                     ; row
            mov ax, 8
            push ax                     ; column
            mov ax, 0x1E
            push ax                     ; attribute
            push word [timeleft]
            mov ax, 3
            push ax                     ; digits
            call printnum
            mov ax, 0
            push ax
            mov ax, 73
            push ax
            mov ax, 0x1E
            push ax
            push word [score]
            mov ax, 4
            push ax
            call printnum
            pop ax
            ret

; ------------------------------------------------------------
; setupgame - draws the static game screen
; ------------------------------------------------------------
setupgame:  call clrscr

            ; blue HUD bar on row 0
            mov ax, 0
            push ax
            push ax
            mov ax, 1
            push ax
            mov ax, 80
            push ax
            mov ax, 0x1F20
            push ax
            call fillrect
            ; "TIME:" label (left)
            mov ax, 0
            push ax
            mov ax, 2
            push ax
            mov ax, 0x1F
            push ax
            mov ax, s_time
            push ax
            call printstr
            ; game name in the middle of the HUD
            mov ax, 0
            push ax
            mov ax, (80 - s_game_len) / 2
            push ax
            mov ax, 0x1E
            push ax
            mov ax, s_game
            push ax
            call printstr
            ; "SCORE:" label (top right)
            mov ax, 0
            push ax
            mov ax, 66
            push ax
            mov ax, 0x1F
            push ax
            mov ax, s_score
            push ax
            call printstr
            ; separator line under the HUD (row 1)
            mov ax, 1
            push ax
            mov ax, 0
            push ax
            mov ax, 1
            push ax
            mov ax, 80
            push ax
            mov ax, 0x07C4
            push ax
            call fillrect
            ; ground (row 23)
            mov ax, 23
            push ax
            mov ax, 0
            push ax
            mov ax, 1
            push ax
            mov ax, 80
            push ax
            mov ax, 0x06DF
            push ax
            call fillrect
            ; legend bar (row 24)
            mov ax, 24
            push ax
            mov ax, 0
            push ax
            mov ax, 1
            push ax
            mov ax, 80
            push ax
            mov ax, 0x7020
            push ax
            call fillrect
            mov ax, 24
            push ax
            mov ax, (80 - s_legend_len) / 2
            push ax
            mov ax, 0x70
            push ax
            mov ax, s_legend
            push ax
            call printstr
            ret

; ------------------------------------------------------------
; playgame - runs one complete game (2 minutes)
; ------------------------------------------------------------
playgame:   push ax
            push si
            call setupgame
            call seedrand
            xor si, si
pg_init:    call spawn                  ; random column and type
            mov ax, [startrow+si]
            mov [objrow+si], ax         ; spread the start heights
            add si, 2
            cmp si, NOBJ*2
            jb pg_init
            call drawobjs
            call drawplayer
            call showhud
            call hookints               ; timer + keyboard start

pg_loop:    cmp byte [endflag], 0
            jne pg_end                  ; time up or bomb caught
            cmp byte [frameflag], 0
            je pg_loop                  ; wait for the next frame
            mov byte [frameflag], 0
            call moveplayer
            inc word [fallcnt]
            cmp word [fallcnt], FALLDELAY
            jb pg_nofall
            mov word [fallcnt], 0
            call fallall                ; objects fall one row
pg_nofall:  call drawplayer             ; basket always on top
            call showhud
            jmp pg_loop

pg_end:     call unhookints             ; give the system back
            pop si
            pop ax
            ret