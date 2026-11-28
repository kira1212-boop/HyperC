U0 FillBox {
    // Inputs: DI = start offset, BX = width, DX = height, AL = color
.row:
    push di;
    mov cx, bx;
    rep stosb;
    pop di;
    add di, 320;
    dec dx;
    jnz .row;
}

U0 DrawBevelBtn {
    // Draws a classic Win95 3D raised button (DI=pos, BX=w, DX=h)
    push di; push bx; push dx;
    mov al, 0x07;            // Light grey face
    call FillBox;
    pop dx; pop bx; pop di;

    // Top white highlight
    push di;
    mov cx, bx;
    mov al, 0x0F;
    rep stosb;
    pop di;

    // Left white highlight & right dark shadow
    push di;
    mov cx, dx;
.side:
    mov byte [es:di], 0x0F;
    mov si, di;
    add si, bx;
    dec si;
    mov byte [es:si], 0x08;
    add di, 320;
    loop .side;
    pop di;

    // Bottom dark shadow
    mov ax, dx;
    dec ax;
    imul ax, 320;
    add di, ax;
    mov cx, bx;
    mov al, 0x08;
    rep stosb;
}

U0 DrawDesktop {
    mov ax, 0xA000;
    mov es, ax;

    // 1. Classic Win95 Teal Desktop Wallpaper (57,600 px)
    xor di, di;
    mov cx, 57600;
    mov al, 0x03;
    rep stosb;

    // 2. Bottom Taskbar (Y=180..199, 6,400 px)
    mov di, 57600;
    mov cx, 6400;
    mov al, 0x07;
    rep stosb;

    // Taskbar top white highlight line
    mov di, 57600;
    mov cx, 320;
    mov al, 0x0F;
    rep stosb;

    // 3. [Start] Button on Bottom-Left (X=4, Y=183, W=46, H=14)
    mov di, 58564;
    mov bx, 46;
    mov dx, 14;
    call DrawBevelBtn;

    // 4. Main Retro Window Frame (X=50, Y=25, W=220, H=135)
    cmp byte [win_open], 1;
    jne .ui_text;

    mov di, 8050;
    mov bx, 220;
    mov dx, 135;
    call DrawBevelBtn;

    // Navy Blue Window Title Bar (X=53, Y=28, W=214, H=14)
    mov di, 9013;
    mov bx, 214;
    mov dx, 14;
    mov al, 0x01;
    call FillBox;

    // Red [X] Close Button on Title Bar (X=252, Y=30, W=12, H=10)
    mov di, 9852;
    mov bx, 12;
    mov dx, 10;
    mov al, 0x04;
    call FillBox;

    // Inner Button 1: [1: BEEP] (X=75, Y=85, W=75, H=22)
    mov di, 27275;
    mov bx, 75;
    mov dx, 22;
    call DrawBevelBtn;

    // Inner Button 2: [2: THEME] (X=170, Y=85, W=75, H=22)
    mov di, 27370;
    mov bx, 75;
    mov dx, 22;
    call DrawBevelBtn;

.ui_text:
    // Overlay crisp BIOS text labels onto the buttons & title bar
    mov ah, 0x02; xor bh, bh; mov dx, 0x1701; int 0x10;
    mov si, txt_start; call PrintLbl;

    cmp byte [win_open], 1;
    jne .done;
    mov ah, 0x02; xor bh, bh; mov dx, 0x0307; int 0x10;
    mov si, txt_title; call PrintLbl;

    mov ah, 0x02; xor bh, bh; mov dx, 0x0B0A; int 0x10;
    mov si, txt_btn1; call PrintLbl;

    mov ah, 0x02; xor bh, bh; mov dx, 0x0B16; int 0x10;
    mov si, txt_btn2; call PrintLbl;
.done:
}

U0 PrintLbl {
.lp:
    lodsb;
    cmp al, 0;
    je .end;
    mov ah, 0x0E;
    mov bl, 0x0F;
    int 0x10;
    jmp .lp;
.end:
}

U0 Main {
    mov ax, 0x0013;
    int 0x10;

.ui_loop:
    call DrawDesktop;

    // Wait for button shortcut key: [1]=Beep, [2]=Re-open/Close Window, [ESC]=Reboot
    xor ah, ah;
    int 0x16;

    cmp al, '1';
    je .act_beep;
    cmp al, '2';
    je .act_toggle;
    cmp al, 's';
    je .act_open;
    cmp al, 27;
    je .act_reboot;
    jmp .ui_loop;

.act_beep:
    mov al, 0xB6; out 0x43, al;
    mov ax, 1193; out 0x42, al;
    mov al, ah; out 0x42, al;
    in al, 0x61; or al, 3; out 0x61, al;
    mov cx, 0x0001; mov dx, 0x86A0; mov ah, 0x86; int 0x15;
    in al, 0x61; and al, 0xFC; out 0x61, al;
    jmp .ui_loop;

.act_toggle:
    xor byte [win_open], 1;
    jmp .ui_loop;

.act_open:
    mov byte [win_open], 1;
    jmp .ui_loop;

.act_reboot:
    int 0x19;

win_open:  db 1
txt_start: db 'Start', 0
txt_title: db 'HyperX 95 - Control Panel   X', 0
txt_btn1:  db '[1] BEEP', 0
txt_btn2:  db '[2] HIDE', 0
}
