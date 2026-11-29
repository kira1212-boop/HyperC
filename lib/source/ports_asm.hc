#kernel
#sourceHYC

U0 Main {
    asm {
        mov dx, 0x3F8
        mov al, 'H'
        out dx, al
        in al, 0x92
        or al, 2
        and al, 0xFE
        out 0x92, al
        ret
    }
}
