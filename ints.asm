; ============================================================
; interrupts.asm - hardware interrupts
;   * timer ISR (INT 8)   : game frames + 2 minute countdown
;   * keyboard ISR (INT 9): left / right arrow keys
;   * hookints / unhookints: install and restore the vectors
; ============================================================

; ------------------------------------------------------------
; timerisr - hooked on INT 8, the PIT is programmed for 60
; ticks per second.
;   every 3 ticks  -> frameflag = 1  (20 game frames / second)
;   every 60 ticks -> timeleft - 1   (one second)
; ------------------------------------------------------------
timerisr:   push ax
            inc word [cs:isrtick]
            cmp word [cs:isrtick], 3
            jb ti_sec
            mov word [cs:isrtick], 0
            mov byte [cs:frameflag], 1  ; time for the next frame
ti_sec:     inc word [cs:secticks]
            cmp word [cs:secticks], 60
            jb ti_done
            mov word [cs:secticks], 0   ; one second has passed
            cmp word [cs:timeleft], 0
            je ti_done
            dec word [cs:timeleft]
            jnz ti_done
            mov byte [cs:endflag], 1    ; time is up
ti_done:    mov al, 0x20
            out 0x20, al                ; EOI to PIC
            pop ax
            iret

; ------------------------------------------------------------
; kbisr - hooked on INT 9. Scan codes: 4B/4D left/right press,
; CB/CD left/right release.  dir = -1, 0 or 1.
; ------------------------------------------------------------
kbisr:      push ax
            in al, 0x60                 ; read scan code
            cmp al, 0x4B                ; left arrow pressed
            jne kb_1
            mov word [cs:dir], -1
            jmp kb_exit
kb_1:       cmp al, 0x4D                ; right arrow pressed
            jne kb_2
            mov word [cs:dir], 1
            jmp kb_exit
kb_2:       cmp al, 0xCB                ; left arrow released
            jne kb_3
            cmp word [cs:dir], -1
            jne kb_exit                 ; only stop if moving left
            mov word [cs:dir], 0
            jmp kb_exit
kb_3:       cmp al, 0xCD                ; right arrow released
            jne kb_exit
            cmp word [cs:dir], 1
            jne kb_exit                 ; only stop if moving right
            mov word [cs:dir], 0
kb_exit:    mov al, 0x20
            out 0x20, al                ; EOI to PIC
            pop ax
            iret

; ------------------------------------------------------------
; hookints - saves old INT 8 / INT 9 vectors, hooks ours and
; programs the PIT for 60 ticks per second (1193180/19886)
; ------------------------------------------------------------
hookints:   push ax
            push es
            xor ax, ax
            mov es, ax                  ; es -> IVT
            mov ax, [es:8*4]
            mov [oldtimer], ax
            mov ax, [es:8*4+2]
            mov [oldtimer+2], ax
            mov ax, [es:9*4]
            mov [oldkb], ax
            mov ax, [es:9*4+2]
            mov [oldkb+2], ax
            cli
            mov word [es:8*4], timerisr
            mov [es:8*4+2], cs
            mov word [es:9*4], kbisr
            mov [es:9*4+2], cs
            mov al, 0x36                ; channel 0, lsb+msb, mode 3
            out 0x43, al
            mov ax, 19886
            out 0x40, al                ; divisor low byte
            mov al, ah
            out 0x40, al                ; divisor high byte
            sti
            pop es
            pop ax
            ret

; ------------------------------------------------------------
; unhookints - restores the vectors and the normal PIT rate
; ------------------------------------------------------------
unhookints: push ax
            push es
            xor ax, ax
            mov es, ax
            cli
            mov ax, [oldtimer]
            mov [es:8*4], ax
            mov ax, [oldtimer+2]
            mov [es:8*4+2], ax
            mov ax, [oldkb]
            mov [es:9*4], ax
            mov ax, [oldkb+2]
            mov [es:9*4+2], ax
            mov al, 0x36
            out 0x43, al
            xor ax, ax                  ; divisor 0 = 65536
            out 0x40, al
            mov al, ah
            out 0x40, al
            sti
            pop es
            pop ax
            ret