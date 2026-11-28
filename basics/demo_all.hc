#include <tty.h>
#include <math.h>
#include <cube3d.h>
#include <osfs.h>
#include <ai.h>

U0 Main {
    RetroInit;
    mov si, fname;
    FormatFileName;
    mov si, fname;
    PrintStr;

    // Run AI prediction (X1=4, X2=1)
    mov ax, 4;
    mov bx, 1;
    PredictAI;
    cmp al, 1;
    jne .halt;

    // Switch to 320x200 VGA & render 3D Cube vertices
    mov ax, 0x0013;
    int 0x10;
    DrawCube3D;
    loop {}

fname: db 'my 3d ai game.hc', 13, 10, 0
}
