U0 Main {
    asm {
        cli
        xor ax, ax
        mov ds, ax
        mov es, ax
        mov ss, ax
        mov sp, 0x7B00
        sti
        cld

    .flush_kbd:
        in al, 0x64
        test al, 1
        jz .init_gfx
        in al, 0x60
        jmp .flush_kbd

    .init_gfx:
        mov ax, 0x0013
        int 0x10

    .main_loop:
        ; 1. Poll Raw Keyboard Port 0x60 (Non-Blocking)
        in al, 0x64
        test al, 1
        jz .render
        test al, 0x20
        jnz .drop_byte

        in al, 0x60
        mov [last_scan], al
        test al, 0x80
        jnz .render

        cmp al, 0x01          ; ESC -> Reboot
        je .reboot
        cmp al, 0x4D          ; Right Arrow -> Next
        je .next_c
        cmp al, 0x20          ; D -> Next
        je .next_c
        cmp al, 0x4B          ; Left Arrow -> Prev
        je .prev_c
        cmp al, 0x1E          ; A -> Prev
        je .prev_c
        cmp al, 0x39          ; SPACE -> Chaos Demo!
        je .chaos
        cmp al, 0x1C          ; ENTER -> Chaos Demo!
        je .chaos
        jmp .render

    .drop_byte:
        in al, 0x60
        jmp .render

    .next_c:
        inc byte [card]
        cmp byte [card], 4
        jl .beep_ok
        mov byte [card], 0
        jmp .beep_ok

    .prev_c:
        cmp byte [card], 0
        jg .dec_c
        mov byte [card], 3
        jmp .beep_ok
    .dec_c:
        dec byte [card]

    .beep_ok:
        mov al, 0xB6; out 0x43, al
        mov ax, 950; out 0x42, al; mov al, ah; out 0x42, al
        in al, 0x61; or al, 3; out 0x61, al
        mov cx, 4000
    .bd: loop .bd
        in al, 0x61; and al, 0xFC; out 0x61, al
        jmp .render

    .chaos:
        call chaos_burst
        mov ax, 0x0013
        int 0x10
        cmp byte [xp], 24
        jge .render
        inc byte [xp]

    .render:
        ; 2. Animated Retro Plasma Background in Backbuffer (0x7000)
        mov ax, 0x7000
        mov es, ax
        xor di, di
        mov bx, [tick]
        mov dx, 200
    .py:
        mov cx, 320
    .px:
        mov ax, cx
        xor ax, dx
        add ax, bx
        shr ax, 3
        and al, 0x0F
        or al, 0x10
        stosb
        loop .px
        dec dx
        jnz .py

        ; 3. XP Energy Bar (Top: Y=6..13)
        mov ax, 20; mov bx, 6; mov cx, 280; mov dx, 8; mov byte [col], 8;  call box
        xor cx, cx; mov cl, [xp]; imul cx, 10; add cx, 16
        mov ax, 22; mov bx, 8; mov dx, 4; mov byte [col], 14; call box

        ; 4. Solid Center Focus Card (X=16..303, Y=22..176)
        mov ax, 14; mov bx, 20; mov cx, 292; mov dx, 158; mov byte [col], 14; call box
        mov ax, 16; mov bx, 22; mov cx, 288; mov dx, 154; mov byte [col], 1;  call box
        mov ax, 16; mov bx, 22; mov cx, 288; mov dx, 14;  mov byte [col], 3;  call box

        ; 5. Live Port 0x60 Visual Meter Bar inside Card (Y=158)
        xor cx, cx; mov cl, [last_scan]; and cx, 0x7F; shl cx, 1; add cx, 8
        mov ax, 24; mov bx, 158; mov dx, 6; mov byte [col], 11; call box

        ; 6. Flip Backbuffer (0x7000) -> VGA Frontbuffer (0xA000)
        push ds
        mov ax, 0x7000; mov ds, ax
        mov ax, 0xA000; mov es, ax
        xor si, si; xor di, di; mov cx, 16000
        rep movsd
        pop ds

        ; 7. Print Short Text Strictly on Rows 3..21 (Never Row 23/24 -> No Scroll!)
        mov ah, 0x02; xor bh, bh; mov dx, 0x0303; int 0x10
        mov bl, [card]; xor bh, bh; shl bx, 1
        mov si, [t_list + bx]
        mov bl, 0x0F; call puts

        mov ah, 0x02; xor bh, bh; mov dx, 0x0603; int 0x10
        mov bl, [card]; xor bh, bh; shl bx, 1
        mov si, [c_list + bx]
        mov bl, 0x0E; call puts

        mov ah, 0x02; xor bh, bh; mov dx, 0x0C03; int 0x10
        mov bl, [card]; xor bh, bh; shl bx, 1
        mov si, [e_list + bx]
        mov bl, 0x0B; call puts

        ; Port 0x60 Hex Readout on Row 18 (0x12)
        mov ah, 0x02; xor bh, bh; mov dx, 0x1203; int 0x10
        mov si, p_lbl
        mov bl, 0x0F; call puts
        mov al, [last_scan]
        call hex8

        ; Compact Footer on Row 21 (0x15) - Fits in 34 columns!
        mov ah, 0x02; xor bh, bh; mov dx, 0x1503; int 0x10
        mov si, f_txt
        mov bl, 0x0F; call puts

        ; VSync Wait
        mov dx, 0x03DA
    .v1: in al, dx; test al, 8; jnz .v1
    .v2: in al, dx; test al, 8; jz .v2

        inc word [tick]
        jmp .main_loop

    .reboot:
        int 0x19

    chaos_burst:
        mov cx, 55
    .cb:
        push cx
        mov ax, [seed]; imul ax, 25173; add ax, 13849; mov [seed], ax
        xor dx, dx; mov bx, 300; div bx; mov [rx], dx
        mov ax, [seed]; imul ax, 25173; add ax, 13849; mov [seed], ax
        xor dx, dx; mov bx, 180; div bx; mov [ry], dx
        mov ax, [seed]; and al, 0x0F; or al, 0x08; mov [col], al

        mov ax, 0xA000; mov es, ax
        mov ax, [rx]; mov bx, [ry]; mov cx, 16; mov dx, 16; call box

        pop cx; push cx
        mov ax, cx; shl ax, 5; add ax, 600
        push ax; mov al, 0xB6; out 0x43, al; pop ax
        out 0x42, al; mov al, ah; out 0x42, al
        in al, 0x61; or al, 3; out 0x61, al

        mov cx, 16000
    .dl: loop .dl
        pop cx
        loop .cb

        in al, 0x61; and al, 0xFC; out 0x61, al
        ret

    box:
        imul di, bx, 320
        add di, ax
        mov al, [col]
    .br:
        push di; push cx; rep stosb; pop cx; pop di
        add di, 320; dec dx; jnz .br
        ret

    puts:
        lodsb
        test al, al
        jz .pd
        cmp al, 10
        jne .pc
        ; On LF, move cursor down 1 row and reset column to 3!
        mov ah, 0x03; xor bh, bh; int 0x10
        inc dh; mov dl, 3; mov ah, 0x02; int 0x10
        jmp puts
    .pc:
        mov ah, 0x0E
        int 0x10
        jmp puts
    .pd:
        ret

    hex8:
        push ax; shr al, 4; call .nb
        pop ax; and al, 0x0F
    .nb:
        cmp al, 9; jle .dg; add al, 7
    .dg:
        add al, '0'; mov ah, 0x0E; mov bl, 0x0E; int 0x10
        ret

    card:      db 0
    xp:        db 2
    last_scan: db 0x39
    tick:      dw 0
    seed:      dw 0xACE1
    rx:        dw 0
    ry:        dw 0
    col:       db 14

    p_lbl: db 'PORT 0x60 KEY HEX: 0x', 0
    f_txt: db '[A/D] Card [SPACE] Chaos! [ESC] Rst', 0

    t_list: dw t0, t1, t2, t3
    c_list: dw c0, c1, c2, c3
    e_list: dw e0, e1, e2, e3

    t0: db '1/4: PORT 0x60 KEYBOARD HARDWARE', 0
    c0: db 'in al, 0x64; test al, 1;', 10
        db 'in al, 0x60; - Reads raw key!', 0
    e0: db 'HOW IT WORKS: Port 0x64 checks', 10
        db 'ready bit; 0x60 grabs key ID.', 0

    t1: db '2/4: VGA CHAOS PIXELS (0xA000)', 0
    c1: db 'mov ax, 0xA000; mov es, ax;', 10
        db 'rep stosb; - Fast pixel fill!', 0
    e1: db 'HOW IT WORKS: 0xA000 is 320x200', 10
        db 'video RAM. 1 byte = 1 pixel.', 0

    t2: db '3/4: DOUBLE BUFFER FLIPPING', 0
    c2: db 'mov ax, 0x7000; mov ds, ax; mov es, 0xA000;', 10
        db 'rep movsd; - Zero flicker!', 0
    e2: db 'HOW IT WORKS: Draws offscreen at', 10
        db '0x7000, then copies in 1 burst.', 0

    t3: db '4/4: SPEAKER SYNTH (PORT 0x42)', 0
    c3: db 'out 0x42, al; - Sets wave pitch', 10
        db 'or al, 3; out 0x61, al; - ON!', 0
    e3: db 'HOW IT WORKS: Timer 0x42 pulses', 10
        db 'speaker gate 0x61 for tones.', 0
    }
}
