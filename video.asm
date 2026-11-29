; ============================================================
; video.asm - screen / drawing subroutines
; (unchanged from Phase I, except printnum now uses DIV and
;  the new eraseobj helper)
; ============================================================

; ------------------------------------------------------------
; fillrect - fills a rectangle of screen cells with one cell
; Parameters (pushed in this order): top, left, height, width,
;   cell (high byte attribute, low byte character).
; height and width must be at least 1.
; ------------------------------------------------------------
fillrect:   push bp
            mov bp, sp                  ; [bp+12]=top  [bp+10]=left
            push ax                     ; [bp+8]=height [bp+6]=width
            push bx                     ; [bp+4]=cell
            push cx
            push dx
            push di
            push es
            mov ax, 0xb800
            mov es, ax                  ; es -> video memory
            mov al, 80                  ; columns per row
            mul byte [bp+12]            ; ax = top * 80
            add ax, [bp+10]             ; + left
            shl ax, 1                   ; two bytes per cell
            mov di, ax                  ; di = offset of first cell
            mov dx, [bp+8]              ; rows left to fill
            mov ax, [bp+4]              ; ax = cell to write
fr_row:     mov cx, [bp+6]              ; columns in this row
            mov bx, di                  ; bx = start of this row
fr_col:     mov [es:bx], ax             ; write one cell
            add bx, 2                   ; next cell
            dec cx
            jnz fr_col
            add di, 160                 ; next screen row
            dec dx
            jnz fr_row
            pop es
            pop di
            pop dx
            pop cx
            pop bx
            pop ax
            mov sp, bp
            pop bp
            ret 10

; ------------------------------------------------------------
; clrscr - clears the whole screen (no parameters)
; ------------------------------------------------------------
clrscr:     push bp
            mov bp, sp
            push ax
            mov ax, 0
            push ax                     ; top = 0
            push ax                     ; left = 0
            mov ax, 25
            push ax                     ; height = 25
            mov ax, 80
            push ax                     ; width = 80
            mov ax, 0x0720              ; space, grey on black
            push ax
            call fillrect
            pop ax
            mov sp, bp
            pop bp
            ret

; ------------------------------------------------------------
; drawborder - double line yellow border around the screen
; (no parameters)
; ------------------------------------------------------------
drawborder: push bp
            mov bp, sp
            push ax
            ; top line
            mov ax, 0
            push ax
            push ax
            mov ax, 1
            push ax
            mov ax, 80
            push ax
            mov ax, 0x0ECD
            push ax
            call fillrect
            ; bottom line
            mov ax, 24
            push ax
            mov ax, 0
            push ax
            mov ax, 1
            push ax
            mov ax, 80
            push ax
            mov ax, 0x0ECD
            push ax
            call fillrect
            ; left line
            mov ax, 1
            push ax
            mov ax, 0
            push ax
            mov ax, 23
            push ax
            mov ax, 1
            push ax
            mov ax, 0x0EBA
            push ax
            call fillrect
            ; right line
            mov ax, 1
            push ax
            mov ax, 79
            push ax
            mov ax, 23
            push ax
            mov ax, 1
            push ax
            mov ax, 0x0EBA
            push ax
            call fillrect
            ; top left corner
            mov ax, 0
            push ax
            push ax
            mov ax, 1
            push ax
            push ax
            mov ax, 0x0EC9
            push ax
            call fillrect
            ; top right corner
            mov ax, 0
            push ax
            mov ax, 79
            push ax
            mov ax, 1
            push ax
            push ax
            mov ax, 0x0EBB
            push ax
            call fillrect
            ; bottom left corner
            mov ax, 24
            push ax
            mov ax, 0
            push ax
            mov ax, 1
            push ax
            push ax
            mov ax, 0x0EC8
            push ax
            call fillrect
            ; bottom right corner
            mov ax, 24
            push ax
            mov ax, 79
            push ax
            mov ax, 1
            push ax
            push ax
            mov ax, 0x0EBC
            push ax
            call fillrect
            pop ax
            mov sp, bp
            pop bp
            ret

; ------------------------------------------------------------
; printstr - prints a null terminated string
; Parameters: row, column, attribute, address of string
; ------------------------------------------------------------
printstr:   push bp
            mov bp, sp                  ; [bp+10]=row [bp+8]=col
            push ax                     ; [bp+6]=attr [bp+4]=string
            push dx
            push si
            push di
            push es
            mov ax, 0xb800
            mov es, ax
            mov al, 80
            mul byte [bp+10]            ; ax = row * 80
            add ax, [bp+8]              ; + column
            shl ax, 1
            mov di, ax                  ; di = screen offset
            mov si, [bp+4]              ; si = string
            mov dh, [bp+6]              ; dh = attribute
ps_next:    mov dl, [si]                ; next character
            cmp dl, 0
            je ps_done                  ; zero ends the string
            mov [es:di], dx             ; attribute:character
            add di, 2
            add si, 1
            jmp ps_next
ps_done:    pop es
            pop di
            pop si
            pop dx
            pop ax
            mov sp, bp
            pop bp
            ret 8

; ------------------------------------------------------------
; printnum - prints an unsigned decimal number using DIV
; (the number printing algorithm of the book: divide by 10,
;  save the remainder digits on the stack, pop them back in
;  the correct order)
; Parameters: row, column, attribute, value, number of digits
;             (leading zeros are printed)
; ------------------------------------------------------------
printnum:   push bp
            mov bp, sp                  ; [bp+12]=row [bp+10]=col
            push ax                     ; [bp+8]=attr [bp+6]=value
            push bx                     ; [bp+4]=digits
            push cx
            push dx
            push di
            push es
            mov ax, 0xb800
            mov es, ax
            mov al, 80
            mul byte [bp+12]            ; ax = row * 80
            add ax, [bp+10]             ; + column
            shl ax, 1
            mov di, ax                  ; di = screen offset
            mov ax, [bp+6]              ; ax = value
            mov bx, 10                  ; base 10 for division
            mov cx, [bp+4]              ; one loop per digit
pn_div:     mov dx, 0                   ; zero upper half of dividend
            div bx                      ; ax = quotient, dx = remainder
            add dl, 0x30                ; digit -> ASCII
            push dx                     ; save digit on stack
            loop pn_div
            mov cx, [bp+4]              ; digits to show
pn_show:    pop dx                      ; digits come out left to right
            mov dh, [bp+8]              ; attribute
            mov [es:di], dx
            add di, 2
            loop pn_show
            pop es
            pop di
            pop dx
            pop cx
            pop bx
            pop ax
            mov sp, bp
            pop bp
            ret 10

; ------------------------------------------------------------
; drawobj - draws a 3x3 object (9 words, row by row)
; Parameters: row, column (top-left cell), address of sprite
; ------------------------------------------------------------
drawobj:    push bp
            mov bp, sp                  ; [bp+8]=row [bp+6]=col
            push ax                     ; [bp+4]=sprite
            push bx
            push cx
            push dx
            push si
            push di
            push es
            mov ax, 0xb800
            mov es, ax
            mov al, 80
            mul byte [bp+8]             ; ax = row * 80
            add ax, [bp+6]
            shl ax, 1
            mov di, ax                  ; di = offset of top-left
            mov si, [bp+4]              ; si = sprite data
            mov dx, 3                   ; 3 object rows
do_row:     mov cx, 3                   ; 3 object columns
            mov bx, di
do_col:     mov ax, [si]                ; next cell of sprite
            cmp ax, 0
            je do_skip                  ; 0 = transparent
            mov [es:bx], ax
do_skip:    add bx, 2
            add si, 2
            dec cx
            jnz do_col
            add di, 160                 ; next screen row
            dec dx
            jnz do_row
            pop es
            pop di
            pop si
            pop dx
            pop cx
            pop bx
            pop ax
            mov sp, bp
            pop bp
            ret 6

; ------------------------------------------------------------
; eraseobj - blanks the 3x3 space of an object
; Parameters: row, column (top-left cell)
; ------------------------------------------------------------
eraseobj:   push bp
            mov bp, sp                  ; [bp+6]=row [bp+4]=col
            push ax
            push word [bp+6]            ; top
            push word [bp+4]            ; left
            mov ax, 3
            push ax                     ; height = 3
            push ax                     ; width = 3
            mov ax, 0x0720              ; blank, grey on black
            push ax
            call fillrect
            pop ax
            mov sp, bp
            pop bp
            ret 4

; ------------------------------------------------------------
; drawletter - draws one big 5x5 letter. Every pixel is a full
; block 2 cells wide, so a letter covers 5 rows x 10 columns.
; Parameters: row, column, attribute, address of 5-byte shape
; Local: [bp-2] = pixel rows still to draw
; ------------------------------------------------------------
drawletter: push bp
            mov bp, sp                  ; [bp+10]=row [bp+8]=col
            sub sp, 2                   ; [bp+6]=attr [bp+4]=shape
            push ax
            push bx
            push cx
            push dx
            push si
            push di
            push es
            mov ax, 0xb800
            mov es, ax
            mov al, 80
            mul byte [bp+10]            ; ax = row * 80
            add ax, [bp+8]              ; + column
            shl ax, 1
            mov di, ax                  ; di = start of letter row
            mov si, [bp+4]              ; si = shape bytes
            mov dh, [bp+6]              ; dh = colour
            mov dl, 0xDB                ; dl = full block
            mov word [bp-2], 5          ; 5 pixel rows
dlt_row:    mov al, [si]                ; al = pixels of this row
            mov bx, di                  ; bx = screen pointer
            mov cx, 5                   ; 5 pixels per row
dlt_pix:    test al, 0x10               ; is the left pixel set?
            jz dlt_skip
            mov [es:bx], dx             ; pixel = two block cells
            mov [es:bx+2], dx
dlt_skip:   add bx, 4                   ; next pixel (2 cells)
            shl al, 1                   ; bring next pixel to bit 4
            dec cx
            jnz dlt_pix
            add si, 1                   ; next shape byte
            add di, 160                 ; next screen row
            sub word [bp-2], 1
            jnz dlt_row
            pop es
            pop di
            pop si
            pop dx
            pop cx
            pop bx
            pop ax
            mov sp, bp
            pop bp
            ret 8

; ------------------------------------------------------------
; drawword - draws a word of big letters, left to right
; Parameters: row, column, attribute, address of word,
;             address of font
; The word is a list of letter numbers ended by 0xFF.
; Local: [bp-2] = column of the next letter
; ------------------------------------------------------------
drawword:   push bp
            mov bp, sp                  ; [bp+12]=row [bp+10]=col
            sub sp, 2                   ; [bp+8]=attr [bp+6]=word
            push ax                     ; [bp+4]=font
            push bx
            push si
            mov ax, [bp+10]
            mov [bp-2], ax              ; first letter column
            mov si, [bp+6]              ; si = letter numbers
dw_next:    mov al, [si]
            cmp al, 0xFF
            je dw_done                  ; 0xFF ends the word
            mov ah, 0
            mov bx, ax
            shl bx, 1
            shl bx, 1                   ; bx = number * 4
            add bx, ax                  ; bx = number * 5
            add bx, [bp+4]              ; + font = this letter's shape
            push word [bp+12]           ; row
            push word [bp-2]            ; column
            push word [bp+8]            ; colour
            push bx                     ; shape address
            call drawletter
            add word [bp-2], 11         ; 10 columns + 1 gap
            add si, 1
            jmp dw_next
dw_done:    pop si
            pop bx
            pop ax
            mov sp, bp
            pop bp
            ret 10

; ------------------------------------------------------------
; delay - busy wait, about (count * 65536) loop iterations
; Parameter: count
; ------------------------------------------------------------
delay:      push bp
            mov bp, sp
            push bx
            push cx
            mov bx, [bp+4]              ; outer count
dl_outer:   mov cx, 0                   ; 0 -> 65536 inner rounds
dl_inner:   dec cx
            jnz dl_inner
            dec bx
            jnz dl_outer
            pop cx
            pop bx
            mov sp, bp
            pop bp
            ret 2

; ------------------------------------------------------------
; waitenter - waits until the Enter key (ASCII 13) is pressed
; (uses BIOS keyboard service INT 16h / AH=0)
; ------------------------------------------------------------
waitenter:  push bp
            mov bp, sp
            push ax
we_again:   mov ah, 0
            int 0x16
            cmp al, 13
            jne we_again
            pop ax
            mov sp, bp
            pop bp
            ret