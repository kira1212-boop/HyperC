U0 EmitHyperC {
    inc si;
.slp:
    lodsb;
    cmp al, '"';
    je .done;
    cmp al, 0;
    je .done;
    mov byte [di], 0xB8;
    inc di;
    mov [di], al;
    inc di;
    mov byte [di], 0x0E;
    inc di;
    mov word [di], 0x10CD;
    add di, 2;
    jmp .slp;
.done:
}
