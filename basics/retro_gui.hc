win_x: dw 45
win_y: dw 24
mx: dw 160
my: dw 100
mbtn: db 0
prev_btn: db 0
drag_on: db 0
drag_ox: dw 0
drag_oy: dw 0
grad_on: db 0
box_col: db 0

U0 FillBox {
    // Inputs: AX=X, BX=Y, CX=W, DX=H, [box_col]=Colour (Draws to Backbuffer ES=0x5000)
    cmp cx, 0; jle .done;
    cmp dx, 0; jle .done;
    imul di, bx, 320;
    add di, ax;
    mov al, [box_col];
.row:
    push di;
    push cx;
    rep stosb;
    pop cx;
    pop di;
    add di, 320;
    dec dx;
    jnz .row;
.done:
}

U0 InitMouse {
    // Flush any pending 8042 buffer bytes first
.flush:
    in al, 0x64;
    test al, 1;
    jz .setup;
    in al, 0x60;
    jmp .flush;
.setup:
    mov al, 0xA8; out 0x64, al;
    mov al, 0x20; out 0x64, al;
.w_stat:
    in al, 0x64;
    test al, 1;
    jz .w_stat;
    in al, 0x60;
    or al, 2;
    and al, 0xDF;
    push ax;
    mov al, 0x60; out 0x64, al;
    pop ax;
    out 0x60, al;

    mov al, 0xD4; out 0x64, al;
    mov al, 0xF4; out 0x60, al;
.w_ack:
    in al, 0x64;
    test al, 1;
    jz .w_ack;
    in al, 0x60;
}

U0 PollInput {
    // 1. Check Keyboard fallback (WASD moves window, 1=Beep, 2=Grad, ESC=Reboot)
    mov ah, 0x01;
    int 0x16;
    jz .chk_mouse;
    xor ah, ah;
    int 0x16;
    cmp al, 27;  je .do_reb;
    cmp al, '1'; je .do_bp;
    cmp al, '2'; je .do_gr;
    cmp al, 'w'; je .mv_u;
    cmp al, 's'; je .mv_d;
    cmp al, 'a'; je .mv_l;
    cmp al, 'd'; je .mv_r;
    jmp .chk_mouse;
.do_reb:
    int 0x19;
.do_bp:
    DoBeep;
    jmp .chk_mouse;
.do_gr:
    xor byte [grad_on], 1;
    jmp .chk_mouse;
.mv_u:
    cmp word [win_y], 4; jle .chk_mouse; sub word [win_y], 4; jmp .chk_mouse;
.mv_d:
    cmp word [win_y], 60; jge .chk_mouse; add word [win_y], 4; jmp .chk_mouse;
.mv_l:
    cmp word [win_x], 4; jle .chk_mouse; sub word [win_x], 4; jmp .chk_mouse;
.mv_r:
    cmp word [win_x], 96; jge .chk_mouse; add word [win_x], 4;

    // 2. Poll PS/2 Mouse with sync-bit (0x08) verification
.chk_mouse:
    in al, 0x64;
    test al, 1;
    jz .done;
    test al, 0x20;
    jz .done;

    in al, 0x60;
    test al, 0x08;       // Verify PS/2 Byte 0 sync bit
    jz .done;
    mov [mbtn], al;

    // Wait for Byte 1 (Delta X) with timeout guard
    mov cx, 2000;
.w1:
    in al, 0x64;
    test al, 1;
    jnz .got_x;
    loop .w1;
    ret;
.got_x:
    in al, 0x60;
    cbw;
    add [mx], ax;
    cmp word [mx], 0; jge .x_hi; mov word [mx], 0;
.x_hi:
    cmp word [mx], 313; jle .wait_y; mov word [mx], 313;

    // Wait for Byte 2 (Delta Y) with timeout guard
.wait_y:
    mov cx, 2000;
.w2:
    in al, 0x64;
    test al, 1;
    jnz .got_y;
    loop .w2;
    ret;
.got_y:
    in al, 0x60;
    cbw;
    sub [my], ax;
    cmp word [my], 0; jge .y_hi; mov word [my], 0;
.y_hi:
    cmp word [my], 192; jle .done; mov word [my], 192;
.done:
}

U0 DoBeep {
    mov al, 0xB6; out 0x43, al;
    mov ax, 1193; out 0x42, al;
    mov al, ah;   out 0x42, al;
    in al, 0x61;  or al, 3; out 0x61, al;
    mov cx, 0x0001; xor dx, dx; mov ah, 0x86; int 0x15;
    in al, 0x61;  and al, 0xFC; out 0x61, al;
}

U0 HandleMouse {
    mov al, [mbtn];
    and al, 1;
    jz .released;

    // Currently holding left button: check if already dragging
    cmp byte [drag_on], 1;
    jne .fresh_click;

    mov ax, [mx];
    sub ax, [drag_ox];
    cmp ax, 0; jge .dx_ok; xor ax, ax;
.dx_ok:
    cmp ax, 100; jle .dx_hi; mov ax, 100;
.dx_hi:
    mov [win_x], ax;

    mov ax, [my];
    sub ax, [drag_oy];
    cmp ax, 0; jge .dy_ok; xor ax, ax;
.dy_ok:
    cmp ax, 64; jle .dy_hi; mov ax, 64;
.dy_hi:
    mov [win_y], ax;
    jmp .save_btn;

.fresh_click:
    // Only trigger button clicks on rising edge (prev_btn == 0)
    cmp byte [prev_btn], 0;
    jne .save_btn;

    mov ax, [mx];
    sub ax, [win_x];
    cmp ax, 0; jl .save_btn;
    cmp ax, 220; jg .save_btn;
    mov si, ax;

    mov ax, [my];
    sub ax, [win_y];
    cmp ax, 0; jl .save_btn;
    cmp ax, 120; jg .save_btn;
    mov di, ax;

    // Titlebar hit (Y: 0..17) -> [X] Close or Start Drag
    cmp di, 17;
    jg .chk_btns;
    cmp si, 204;
    jl .begin_drag;
    int 0x19;

.begin_drag:
    mov byte [drag_on], 1;
    mov [drag_ox], si;
    mov [drag_oy], di;
    jmp .save_btn;

.chk_btns:
    cmp di, 26; jl .save_btn;
    cmp di, 44; jg .save_btn;
    cmp si, 14; jl .save_btn;
    cmp si, 70; jle .hit_b1;
    cmp si, 82; jl .save_btn;
    cmp si, 138; jle .hit_b2;
    cmp si, 150; jl .save_btn;
    cmp si, 206; jle .hit_b3;
    jmp .save_btn;

.hit_b1:
    DoBeep;
    jmp .save_btn;
.hit_b2:
    xor byte [grad_on], 1;
    jmp .save_btn;
.hit_b3:
    int 0x19;

.released:
    mov byte [drag_on], 0;
.save_btn:
    mov al, [mbtn];
    and al, 1;
    mov [prev_btn], al;
}

U0 RenderFrame {
    // Draw everything to Backbuffer Segment 0x5000 (Zero Flicker!)
    mov ax, 0x5000;
    mov es, ax;

    // 1. Desktop & Taskbar
    mov byte [box_col], 3;
    mov ax, 0; mov bx, 0;   mov cx, 320; mov dx, 184; FillBox;
    mov byte [box_col], 15;
    mov ax, 0; mov bx, 184; mov cx, 320; mov dx, 1;   FillBox;
    mov byte [box_col], 7;
    mov ax, 0; mov bx, 185; mov cx, 320; mov dx, 15;  FillBox;
    mov byte [box_col], 15;
    mov ax, 3; mov bx, 187; mov cx, 44;  mov dx, 11;  FillBox;
    mov byte [box_col], 7;
    mov ax, 4; mov bx, 188; mov cx, 42;  mov dx, 9;   FillBox;

    // 2. Retro 3D Window at ([win_x], [win_y])
    mov byte [box_col], 15;
    mov ax, [win_x]; mov bx, [win_y]; mov cx, 220; mov dx, 120; FillBox;
    mov byte [box_col], 8;
    mov ax, [win_x]; inc ax; mov bx, [win_y]; inc bx; mov cx, 219; mov dx, 119; FillBox;
    mov byte [box_col], 7;
    mov ax, [win_x]; inc ax; mov bx, [win_y]; inc bx; mov cx, 218; mov dx, 118; FillBox;

    // 3. Navy Titlebar & Red [X] Button
    mov byte [box_col], 1;
    mov ax, [win_x]; add ax, 3; mov bx, [win_y]; add bx, 3; mov cx, 214; mov dx, 14; FillBox;
    mov byte [box_col], 4;
    mov ax, [win_x]; add ax, 204; mov bx, [win_y]; add bx, 5; mov cx, 11; mov dx, 10; FillBox;

    // 4. Three Beveled Buttons (Yellow=Beep, Cyan=Grad, Red=Exit)
    mov byte [box_col], 14;
    mov ax, [win_x]; add ax, 14; mov bx, [win_y]; add bx, 26; mov cx, 56; mov dx, 18; FillBox;
    mov byte [box_col], 11;
    mov ax, [win_x]; add ax, 82; mov bx, [win_y]; add bx, 26; mov cx, 56; mov dx, 18; FillBox;
    mov byte [box_col], 12;
    mov ax, [win_x]; add ax, 150; mov bx, [win_y]; add bx, 26; mov cx, 56; mov dx, 18; FillBox;

    // 5. Gradient Viewport Panel inside Window
    cmp byte [grad_on], 1;
    jne .draw_ptr;
    mov byte [box_col], 14;
    mov ax, [win_x]; add ax, 14; mov bx, [win_y]; add bx, 54; mov cx, 96; mov dx, 48; FillBox;
    mov byte [box_col], 8;
    mov ax, [win_x]; add ax, 110; mov bx, [win_y]; add bx, 54; mov cx, 96; mov dx, 48; FillBox;

.draw_ptr:
    // Crisp White Arrow Cursor with Black Shadow
    imul di, [my], 320;
    add di, [mx];
    mov byte [es:di], 15;
    mov word [es:di+320], 0x000F;
    mov word [es:di+640], 0x0F0F;
    mov byte [es:di+642], 0;
    mov word [es:di+960], 0x0F0F;
    mov word [es:di+962], 0x000F;
    mov word [es:di+1280], 0x0F0F;
    mov byte [es:di+1600], 15;

    // Copy completed Backbuffer (0x5000) -> VGA Frontbuffer (0xA000) in one burst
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
    InitMouse;

.main_lp:
    PollInput;
    HandleMouse;
    RenderFrame;
    jmp .main_lp;
}
