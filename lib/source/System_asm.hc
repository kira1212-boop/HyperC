#kernel
#sourceHYC

U0 Main {
    asm {
        cli
        xor ax, ax
        mov ds, ax
        mov es, ax
        mov ss, ax
        mov sp, 0x7C00
        sti
        int 0x12
        ret
    }
}
