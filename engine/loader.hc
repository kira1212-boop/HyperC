U0 CheckHotkey {
    mov ah, 0x02;
    int 0x16;
    and al, 0x0D;
    cmp al, 0x0D;
    jne .no_hk;
    mov ah, 0x01;
    int 0x16;
    jz .no_hk;
    cmp al, 'c';
    je .trigger;
    cmp al, 'C';
    je .trigger;
    jmp .no_hk;
.trigger:
    xor ah, ah;
    int 0x16;
    call RetroInit;
    mov si, hk_msg;
    call PrintStr;
.no_hk:
}

U0 LoadAsmApp {
    // Load 4 sectors of main app from Sector 6 into RAM at 0x9600
    mov ah, 0x02;
    mov al, 0x04;
    mov ch, 0x00;
    mov cl, 0x06;
    mov dh, 0x00;
    xor bx, bx;
    mov es, bx;
    mov bx, 0x9600;
    int 0x13;

    // Verify 6-byte Signature: "HXASM\x02"
    cmp dword [0x9600], 0x53415848;
    jne .bad_sig;
    cmp word [0x9604], 0x024D;
    jne .bad_sig;

    // Switch to clean 320x200 fullscreen VGA mode before launching
    mov ax, 0x0013;
    int 0x10;

    // Execute payload at 0x9606
    call 0x9606;

    // Restore Hyper X OS SHELL 0.10 fullscreen text UI on exit
    call RetroInit;
    mov si, load_ok;
    call PrintStr;
    ret;

.bad_sig:
    mov si, sig_err;
    call PrintStr;
}
