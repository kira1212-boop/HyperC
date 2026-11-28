#include <text.h>
#include <math_os.h>
#include <ai.h>
#include <cube3d.h>

U0 DrawHudList {
    mov ah, 0x02;
    xor bh, bh;
    xor dx, dx;
    int 0x10;

    mov si, lib_hdr;
    mov bl, 0x0B;
    PrintColor;
    mov si, lib_list;
    mov bl, 0x0F;
    PrintColor;
}

U0 Main {
    Rand16;
    SysInfoOS;

    mov ax, 1;
    mov bx, 1;
    PerceptronPredict;

    InitGfx3D;
.frame:
    ClearGfx3D;
    DrawHudList;
    SpinCubeStep;

    mov cx, 0x0000;
    mov dx, 0x9C40;
    mov ah, 0x86;
    int 0x15;
    jmp .frame;

lib_hdr:  db '=== HYPER-X 3D ENGINE [4 LIBS LINKED] ===', 13, 10, 0
lib_list: db ' text.hc  cube3d.hc  math_os.hc  ai.hc', 0
}
