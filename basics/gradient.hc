#bootloader

U0 Main {
    // 1. Switch to 320x200 256-colour VGA mode
    mov ax, 0x0013;
    int 0x10;

    // 2. Program 64-step Yellow -> Grey DAC palette (indices 0..63)
    // Bright Yellow = (R=63, G=63, B=0) -> Mid Grey = (R=32, G=32, B=32)
    mov dx, 0x03C8;
    xor al, al;
    out dx, al;

    mov dx, 0x03C9;
    xor cx, cx;
.pal_lp:
    // Red & Green = 63 - (CL / 2) -> fades from 63 down to 32
    mov al, cl;
    shr al, 1;
    mov bl, 63;
    sub bl, al;

    mov al, bl;
    out dx, al;         // Red
    out dx, al;         // Green

    // Blue = CL / 2 -> rises from 0 up to 31
    mov al, cl;
    shr al, 1;
    out dx, al;         // Blue

    inc cl;
    cmp cl, 64;
    jl .pal_lp;

    // 3. Draw horizontal gradient across all 320x200 pixels
    mov ax, 0xA000;
    mov es, ax;
    xor di, di;
    mov bx, 200;        // 200 rows
.row_lp:
    xor cx, cx;         // 320 columns
.col_lp:
    mov ax, cx;
    shr ax, 2;          // Map X (0..319) -> colour index (0..79)
    cmp al, 63;
    jle .plot;
    mov al, 63;
.plot:
    stosb;
    inc cx;
    cmp cx, 320;
    jl .col_lp;

    dec bx;
    jnz .row_lp;

    loop {}
}
