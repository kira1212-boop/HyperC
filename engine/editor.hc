U0 HcEditCompile {
    mov si, 0x8E0A;
    mov di, [file_cnt];
    shl di, 4;
    add di, 0x9200;
    mov cx, 15;
.cp:
    lodsb;
    stosb;
    cmp al, 0;
    je .end_cp;
    loop .cp;
.end_cp:
    mov byte [di], 0;
    inc word [file_cnt];

    call RetroInit;
    mov si, ed_hdr;
    call PrintStr;

    mov dword [0x9500], 0x01444348;
    mov word [0x9504], 0x0002;
    mov word [0x9506], 0x0010;
    mov di, 0x9510;

.line_lp:
    mov si, ed_ln;
    call PrintStr;
    push di;
    call ReadLine;
    pop di;

    mov si, 0x8E00;
    cmp word [si], 0x7572;
    jne .jit_line;
    cmp byte [si+2], 'n';
    je .compile_done;

.jit_line:
    cmp byte [si], '"';
    jne .line_lp;
    inc si;
.s_lp:
    lodsb;
    cmp al, '"';
    je .line_lp;
    cmp al, 0;
    je .line_lp;
    mov byte [di], 0xB8;
    inc di;
    mov [di], al;
    inc di;
    mov byte [di], 0x0E;
    inc di;
    mov word [di], 0x10CD;
    add di, 2;
    jmp .s_lp;

.compile_done:
    mov byte [di], 0xC3;
    mov si, comp_ok;
    call PrintStr;
    call 0x9510;
    mov si, nl;
    call PrintStr;
}
