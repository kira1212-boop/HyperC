#bootloader
#NightlyHYC

U0 Main {
    asm {
        cli
        xor ax, ax
        mov ds, ax
        mov es, ax
        mov ss, ax
        mov sp, 0x7C00
        sti

        mov ax, 0x0003
        int 0x10

        mov si, banner
        call prints

        mov di, 0x8000
    read_src:
        xor ah, ah
        int 0x16
        cmp al, 0x1B
        je compile
        cmp al, 0x0D
        je .nl
        stosb
        mov ah, 0x0E
        int 0x10
        jmp read_src
    .nl:
        mov al, 10
        stosb
        mov ax, 0x0E0D
        int 0x10
        mov ax, 0x0E0A
        int 0x10
        jmp read_src

    compile:
        mov byte [di], 0
        mov si, 0x8000
        mov di, 0x9000

    next_tok:
        lodsb
        test al, al
        jz emit_ret
        cmp al, 'c'
        je .chk_cls
        cmp al, 'v'
        je .chk_vga
        cmp al, 'b'
        je .chk_box
        jmp next_tok

    .chk_cls:
        cmp word [si], 'ls'
        jne next_tok
        add si, 2
        mov byte [di], 0xB8
        mov word [di+1], 0x0003
        mov word [di+3], 0x10CD
        add di, 5
        jmp next_tok

    .chk_vga:
        cmp word [si], 'ga'
        jne next_tok
        add si, 2
        mov byte [di], 0xB8
        mov word [di+1], 0x0013
        mov word [di+3], 0x10CD
        add di, 5
        jmp next_tok

    .chk_box:
        cmp word [si], 'ox'
        jne next_tok
        add si, 2
        mov byte [di], 0xB8
        mov word [di+1], 0xA000
        mov word [di+3], 0xC08E
        mov word [di+5], 0xFF31
        mov byte [di+7], 0xB9
        mov word [di+8], 64000
        mov word [di+10], 0x0BB0
        mov word [di+12], 0xAAF3
        add di, 14
        jmp next_tok

    emit_ret:
        mov byte [di], 0xF4
        mov si, ok_msg
        call prints
        jmp 0x0000:0x9000

    prints:
        lodsb
        test al, al
        jz .done
        mov ah, 0x0E
        int 0x10
        jmp prints
    .done:
        ret

    banner: db "HyperC #NightlyHYC Self-Hosted Compiler (Type vga; box; then ESC)", 13, 10, "> ", 0
    ok_msg: db 13, 10, "[NightlyHYC] Compiled to 0x9000! Running...", 13, 10, 0
    }
}
