#bootloader

U0 Main {
    asm {
        mov ax, 0x0003
        int 0x10
        mov si, msg
        mov ah, 0x0E
    .print:
        lodsb
        test al, al
        jz .done
        int 0x10
        jmp .print
    .done:
        hlt
        jmp .done
    msg: db 'Hello, World!', 0
    }
}
