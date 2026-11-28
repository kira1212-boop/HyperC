ang: dw 0
px:  dw 0
py:  dw 0
pcol: db 15
sin_t: db 0, 12, 22, 29, 32, 29, 22, 12, 0, -12, -22, -29, -32, -29, -22, -12
cos_t: db 32, 29, 22, 12, 0, -12, -22, -29, -32, -29, -22, -12, 0, 12, 22, 29

U0 PutPx {
    // Plots pixel at ([px], [py]) with [pcol] into Backbuffer ES=0x5000
    mov ax, [px];
    cmp ax, 0; jl .skip;
    cmp ax, 319; jg .skip;
    mov bx, [py];
    cmp bx, 0; jl .skip;
    cmp bx, 199; jg .skip;
    imul di, bx, 320;
    add di, ax;
    mov al, [pcol];
    mov [es:di], al;
.skip:
}

U0 FillBox {
    // AX=X, BX=Y, CX=W, DX=H, [pcol]=Color
    imul di, bx, 320;
    add di, ax;
    mov al, [pcol];
.r:
    push di;
    push cx;
    rep stosb;
    pop cx;
    pop di;
    add di, 320;
    dec dx;
    jnz .r;
}

U0 DrawHolyCross3D {
    // Sacred Radiant Halo + Golden Cross on Left Side (Center X=88, Y=100)
    mov cx, 16;
.halo:
    push cx;
    mov bx, cx;
    add bx, [ang];
    and bx, 15;
    movsx ax, byte [cos_t + bx];
    add ax, 88;
    mov [px], ax;

    movsx ax, byte [sin_t + bx];
    add ax, 100;
    mov [py], ax;

    mov byte [pcol], 14;       // Bright Gold Halo
    PutPx;
    inc word [px];
    PutPx;
    pop cx;
    loop .halo;

    // Outer Golden Glow Aura of Cross
    mov byte [pcol], 14;
    mov ax, 84; mov bx, 66; mov cx, 9;  mov dx, 68; FillBox;
    mov ax, 64; mov bx, 84; mov cx, 49; mov dx, 9;  FillBox;

    // Inner Pure White Sacred Cross Core
    mov byte [pcol], 15;
    mov ax, 86; mov bx, 68; mov cx, 5;  mov dx, 64; FillBox;
    mov ax, 66; mov bx, 86; mov cx, 45; mov dx, 5;  FillBox;
}

U0 DrawHyperXLogo3D {
    // Hyper X OS Logo on Right Side (Center X=228, Y=100):
    // Four distinct quadrant splits + one glowing vertical/center line in the middle

    // 1. Top-Left Split (Bright Cyan)
    mov byte [pcol], 11;
    mov ax, 196; mov bx, 70; mov cx, 28; mov dx, 26; FillBox;

    // 2. Top-Right Split (Royal Sky Blue)
    mov byte [pcol], 9;
    mov ax, 233; mov bx, 70; mov cx, 28; mov dx, 26; FillBox;

    // 3. Bottom-Left Split (Royal Sky Blue)
    mov byte [pcol], 9;
    mov ax, 196; mov bx, 104; mov cx, 28; mov dx, 26; FillBox;

    // 4. Bottom-Right Split (Bright Cyan)
    mov byte [pcol], 11;
    mov ax, 233; mov bx, 104; mov cx, 28; mov dx, 26; FillBox;

    // 5. One Crisp Glowing White/Gold Line Right in the Middle (X=227, W=3, Y=64..136)
    mov byte [pcol], 15;
    mov ax, 227; mov bx, 64; mov cx, 3; mov dx, 72; FillBox;
    mov byte [pcol], 14;
    mov ax, 228; mov bx, 64; mov cx, 1; mov dx, 72; FillBox;
}

U0 Draw3DRingParticles {
    // 3D Orbiting Perspective Ring around both emblems
    mov cx, 16;
.orb:
    push cx;
    mov bx, cx;
    add bx, [ang];
    and bx, 15;

    // X = 160 + cos * 4
    movsx ax, byte [cos_t + bx];
    imul ax, 4;
    add ax, 160;
    mov [px], ax;

    // Y = 100 + sin * 2 (3D tilted perspective ellipse)
    movsx ax, byte [sin_t + bx];
    imul ax, 2;
    add ax, 100;
    mov [py], ax;

    mov byte [pcol], 14;
    PutPx;
    inc word [px]; PutPx;
    inc word [py]; PutPx;
    dec word [px]; PutPx;
    pop cx;
    loop .orb;
}

U0 RenderFrame {
    // 1. Clear Backbuffer (0x5000) to Deep Sacred Royal Blue (Color 1)
    mov ax, 0x5000;
    mov es, ax;
    cld;
    xor di, di;
    mov cx, 32000;
    mov ax, 0x0101;
    rep stosw;

    // 2. Top & Bottom Temple-Style Gold/Cyan Pixel Borders
    mov byte [pcol], 14;
    mov ax, 0; mov bx, 6;   mov cx, 320; mov dx, 2; FillBox;
    mov ax, 0; mov bx, 192; mov cx, 320; mov dx, 2; FillBox;
    mov byte [pcol], 11;
    mov ax, 0; mov bx, 10;  mov cx, 320; mov dx, 1; FillBox;
    mov ax, 0; mov bx, 189; mov cx, 320; mov dx, 1; FillBox;

    // 3. Draw Sacred Cross, Hyper X 4-Split Logo, and 3D Orbiting Ring
    DrawHolyCross3D;
    DrawHyperXLogo3D;
    Draw3DRingParticles;

    // 4. Flip Backbuffer (0x5000) -> VGA Screen (0xA000)
    push ds;
    mov ax, 0x5000;
    mov ds, ax;
    mov ax, 0xA000;
    mov es, ax;
    xor si, si;
    xor di, di;
    mov cx, 16000;
    rep movsd;
    pop ds;
}

U0 Main {
    mov ax, 0x0013;
    int 0x10;

.anim_lp:
    RenderFrame;
    inc word [ang];

    // Smooth ~45ms frame pacing + ESC to reboot
    mov cx, 0x0000;
    mov dx, 0xAFC8;
    mov ah, 0x86;
    int 0x15;

    mov ah, 0x01;
    int 0x16;
    jz .anim_lp;
    xor ah, ah;
    int 0x16;
    cmp al, 27;
    jne .anim_lp;
    int 0x19;
}
