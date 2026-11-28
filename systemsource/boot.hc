#bootloader

U0 Main {
    asm {
        cli
        xor ax, ax
        mov ds, ax
        mov es, ax
        mov ss, ax
        mov sp, 0x7B00
        sti
        cld

        ; Enable Fast A20 Gate
        in al, 0x92
        or al, 2
        out 0x92, al

        ; LBA Read 120 Sectors (60KB) from Sector 1 into 0x0000:0x8000
        mov si, dap
        mov ah, 0x42
        int 0x13
        jc .disk_err

        ; Strict Magic Header Verification ('H','C','D',1)
        cmp dword [0x8000], 0x01444348
        jne .bad_hdr

        ; Clean Jump to Entry Point
        mov ax, 0x8000
        add ax, [0x8006]
        jmp ax

    .disk_err:
        mov si, err_dsk
        jmp .halt_msg
    .bad_hdr:
        mov si, err_hdr
    .halt_msg:
        mov ax, 0x0003; int 0x10
        mov ah, 0x0E
    .p: lodsb; test al, al; jz .h; int 0x10; jmp .p
    .h: cli; hlt; jmp .h

    err_dsk: db '[BOOT PANIC] Disk LBA Read Failed!', 0
    err_hdr: db '[BOOT PANIC] Invalid HCD Signature!', 0

    align 4
    dap:
        db 0x10, 0
        dw 120
        dw 0x8000
        dw 0x0000
        dq 1

    times 445-($-$$) db 0
    db 0
    db 0x80, 0x00, 0x02, 0x00, 0x0C, 0xFE, 0xFF, 0xFF
    dd 1, 8191
    times 47 db 0
    }
}
