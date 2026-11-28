wx: dw 60
wy: dw 40
mx: dw 160
my: dw 100
btn: db 0
drag: db 0
ox: dw 0
oy: dw 0

U0 MouseIRQ {
    asm {
        push bp
        mov bp, sp
        push ds
        push ax
        push bx
        xor ax, ax
        mov ds, ax

        mov bl, [bp+12]       ; Byte 0: Buttons + Sign bits (0x10=X neg, 0x20=Y neg)
        mov [btn], bl

        ; Delta X (8-bit unsigned in [bp+10], sign in BL bit 4)
        xor ax, ax
        mov al, [bp+10]
        test bl, 0x10
        jz .add_x
        or ax, 0xFF00         ; Sign-extend negative X
    .add_x:
        add [mx], ax
        cmp word [mx], 0;   jge .x2; mov word [mx], 0
    .x2:
        cmp word [mx], 314; jle .y1; mov word [mx], 314

    .y1:
        ; Delta Y (8-bit unsigned in [bp+8], sign in BL bit 5)
        xor ax, ax
        mov al, [bp+8]
        test bl, 0x20
        jz .sub_y
        or ax, 0xFF00         ; Sign-extend negative Y
    .sub_y:
        sub [my], ax
        cmp word [my], 0;   jge .y2; mov word [my], 0
    .y2:
        cmp word [my], 194; jle .done; mov word [my], 194

    .done:
        pop bx
        pop ax
        pop ds
        pop bp
        retf
    }
}

U0 Main {
    asm {
        cli
        xor ax, ax
        mov ds, ax
        mov es, ax
        mov ss, ax
        mov sp, 0x7B00
        sti

        mov ax, 0x0013
        int 0x10

        ; Setup BIOS PS/2 Mouse
        mov ax, 0xC205
        mov bh, 3
        int 0x15
        xor ax, ax
        mov es, ax
        mov bx, MouseIRQ
        mov ax, 0xC207
        int 0x15
        mov ax, 0xC200
        mov bh, 1
        int 0x15

    .loop:
        ; --- 1. DRAG LOGIC ---
        test byte [btn], 1
        jz .no_drag
        cmp byte [drag], 1
        je .move_win

        mov ax, [mx]
        sub ax, [wx]
        cmp ax, 0;   jl .draw
        cmp ax, 120; jg .draw
        mov bx, [my]
        sub bx, [wy]
        cmp bx, 0;   jl .draw
        cmp bx, 80;  jg .draw

        mov byte [drag], 1
        mov [ox], ax
        mov [oy], bx
        jmp .draw

    .move_win:
        mov ax, [mx]
        sub ax, [ox]
        cmp ax, 0;   jge .wx2; xor ax, ax
    .wx2:
        cmp ax, 199; jle .wy1; mov ax, 199
    .wy1:
        mov [wx], ax

        mov ax, [my]
        sub ax, [oy]
        cmp ax, 0;   jge .wy2; xor ax, ax
    .wy2:
        cmp ax, 119; jle .draw; mov ax, 119
    .wy3:
        mov [wy], ax
        jmp .draw

    .no_drag:
        mov byte [drag], 0

    .draw:
        ; --- 2. DRAW TO BUFFER (0x7000) ---
        mov ax, 0x7000
        mov es, ax
        xor di, di
        mov cx, 32000
        mov ax, 0x0303
        rep stosw

        ; Window Body (120x80, Grey)
        imul di, [wy], 320
        add di, [wx]
        mov dx, 80
    .w_row:
        push di
        mov cx, 120
        mov al, 7
        rep stosb
        pop di
        add di, 320
        dec dx
        jnz .w_row

        ; Navy Titlebar (120x12)
        imul di, [wy], 320
        add di, [wx]
        mov dx, 12
    .t_row:
        push di
        mov cx, 120
        mov al, 1
        rep stosb
        pop di
        add di, 320
        dec dx
        jnz .t_row

        ; White Cursor
        imul di, [my], 320
        add di, [mx]
        mov byte [es:di], 15
        mov word [es:di+320], 0x0F0F
        mov word [es:di+640], 0x0F0F
        mov byte [es:di+960], 15

        ; --- 3. FLIP BUFFER TO SCREEN (0xA000) ---
        push ds
        mov ax, 0x7000
        mov ds, ax
        mov ax, 0xA000
        mov es, ax
        xor si, si
        xor di, di
        mov cx, 32000
        rep movsw
        pop ds

        hlt
        jmp .loop
    }
}
