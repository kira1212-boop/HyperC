#bootloader

U0 Main {
    asm {
        xor ax, ax
        mov ds, ax
        mov es, ax

        ; 1. Set 80x25 Text Mode & Retro Blue Screen
        mov ax, 0x0003
        int 0x10
        mov ax, 0x0600
        mov bh, 0x1F          ; White text on Blue background
        xor cx, cx
        mov dx, 0x184F
        int 0x10

        ; 2. Print Test OS Banner
        mov si, banner
        mov ah, 0x0E
    .print:
        lodsb
        test al, al
        jz .input_loop
        int 0x10
        jmp .print

        ; 3. Interactive Keyboard Loop (ESC = Reboot)
    .input_loop:
        xor ah, ah
        int 0x16
        cmp al, 27            ; ESC key
        je .reboot
        cmp al, 13            ; Enter key
        je .newline
        mov ah, 0x0E
        int 0x10
        jmp .input_loop

    .newline:
        mov ah, 0x0E
        mov al, 13
        int 0x10
        mov al, 10
        int 0x10
        jmp .input_loop

    .reboot:
        int 0x19

    banner: db '=== HyperC Mini Test OS ===', 13, 10, 'Type anything (ESC to reboot):', 13, 10, '> ', 0
    }
}
