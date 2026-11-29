#kernel
#sourceHYC

U0 Main {
    asm {
        mov ax, 0x0013
        int 0x10
        mov ax, 0xA000
        mov es, ax
        xor di, di
        mov cx, 64000
        mov al, 9
        cld
        rep stosb
        ret
    }
}
