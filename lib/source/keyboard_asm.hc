#kernel
#sourceHYC

U0 Main {
    asm {
        xor ah, ah
        int 0x16
        mov ah, 0x0E
        mov bx, 0x000F
        int 0x10
        ret
    }
}
