seed: dw 0xACE1

U0 Rand16 {
    mov ax, [seed];
    mov dx, 25173;
    mul dx;
    add ax, 13849;
    mov [seed], ax;
}

U0 Abs16 {
    cmp ax, 0;
    jge .ok;
    neg ax;
.ok:
}
