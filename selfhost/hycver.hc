#NightlyHYC
// Standalone Native HYCVER Utility (Zero Python, Zero C, Zero Libc)

U0 Main {
    asm {
        BITS 64
        org 0x400000
    ehdr:
        db 0x7F, "ELF", 2, 1, 1, 0
        times 8 db 0
        dw 2, 0x3E
        dd 1
        dq _start, phdr - $$, 0
        dd 0
        dw 64, 56, 1, 0, 0, 0
    phdr:
        dd 1, 7
        dq 0, $$, $$, file_end - $$, file_end - $$ + 4096, 0x1000

    _start:
        mov rax, 1
        mov rdi, 1
        mov rsi, ver_msg
        mov rdx, 62
        syscall
        mov rax, 60
        xor rdi, rdi
        syscall

    ver_msg: db "[HyperC Version] EHYC: (26) SHYC: (26) NHYC: (26) SFTHYC: (26)", 10
    file_end:
    }
}
