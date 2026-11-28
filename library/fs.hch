U0 MakeDir {
    mov si, 0x8E06;
    mov di, [dir_cnt];
    shl di, 4;
    add di, 0x9300;
    mov cx, 15;
.cp:
    lodsb;
    stosb;
    cmp al, 0;
    je .done;
    loop .cp;
.done:
    mov byte [di], 0;
    inc word [dir_cnt];
    mov si, dir_ok;
    call PrintStr;
}

U0 IntoDir {
    mov si, 0x8E05;
    mov di, cur_dir;
    mov cx, 15;
.cp:
    lodsb;
    stosb;
    cmp al, 0;
    je .done;
    loop .cp;
.done:
    mov byte [di], 0;
}

U0 OutDir {
    mov byte [cur_dir], 0;
}

U0 ShowTree {
    mov si, tree_hdr;
    call PrintStr;
    mov si, 0x9300;
    mov cx, [dir_cnt];
    cmp cx, 0;
    je .files;
.d_lp:
    push cx;
    push si;
    mov si, tree_br;
    call PrintStr;
    pop si;
    push si;
    call PrintStr;
    mov si, sl_nl;
    call PrintStr;
    pop si;
    add si, 16;
    pop cx;
    loop .d_lp;
.files:
    mov si, 0x9200;
    mov cx, [file_cnt];
    cmp cx, 0;
    je .done;
.f_lp:
    push cx;
    push si;
    mov si, tree_br;
    call PrintStr;
    pop si;
    push si;
    call PrintStr;
    mov si, nl;
    call PrintStr;
    pop si;
    add si, 16;
    pop cx;
    loop .f_lp;
.done:
}
