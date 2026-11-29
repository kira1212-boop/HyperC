#kernel
#sourceHYC

U0 Main {
    asm {
        call get_ip
    get_ip:
        pop bx
        lea si, [bx + (msg - get_ip)]
        mov ah, 0x0E
        mov bx, 0x000F
    str_loop:
        lodsb
        test al, al
        jz str_done
        int 0x10
        jmp str_loop
    msg:
        db "[SourceHYC] Bare-Metal ASM Runtime Ready", 13, 10, 0
    str_done:
        ret
    }
}
