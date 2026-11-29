#NightlyHYC
// Standalone Native Linux x86-64 ELF64 HyperC Compiler (Zero C, Zero Libc)
// Usage in Linux terminal: ./hypc input.hc output.hcp

U0 Main {
    asm {
        BITS 64
        org 0x400000

    ehdr:
        db 0x7F, "ELF", 2, 1, 1, 0
        times 8 db 0
        dw 2
        dw 0x3E
        dd 1
        dq _start
        dq phdr - $$
        dq 0
        dd 0
        dw 64
        dw 56
        dw 1
        dw 0, 0, 0

    phdr:
        dd 1
        dd 7
        dq 0
        dq $$
        dq $$
        dq file_end - $$
        dq file_end - $$ + 65536
        dq 0x1000

    _start:
        ; argc = [rsp], argv[1] = [rsp+16] (input.hc), argv[2] = [rsp+24] (output.hcp)
        cmp qword [rsp], 3
        jl usage_exit

        ; open(argv[1], O_RDONLY=0)
        mov rax, 2
        mov rdi, [rsp+16]
        xor rsi, rsi
        syscall
        test rax, rax
        js usage_exit
        mov r12, rax

        ; read(fd, src_buf, 16384)
        xor rax, rax
        mov rdi, r12
        mov rsi, src_buf
        mov rdx, 16384
        syscall
        mov byte [src_buf + rax], 0

        ; close(fd)
        mov rax, 3
        mov rdi, r12
        syscall

        ; Compile HyperC source -> 512B x86 boot sector in out_buf
        mov rsi, src_buf
        mov rdi, out_buf
        ; Emit CLI + XOR AX,AX + DS/ES/SS=0 + SP=0x7C00 + STI + CLD
        mov dword [rdi], 0x8EC031FA
        mov dword [rdi+4], 0xD08EC08E
        mov dword [rdi+8], 0xFCFB7C00
        mov byte [rdi+8], 0xBC
        add rdi, 13

    parse_loop:
        lodsb
        test al, al
        jz finish_bin
        cmp al, 'c'
        je chk_cls
        cmp al, 'v'
        je chk_vga
        cmp al, 'b'
        je chk_box
        jmp parse_loop

    chk_cls:
        cmp word [rsi], 'ls'
        jne parse_loop
        add rsi, 2
        mov byte [rdi], 0xB8
        mov word [rdi+1], 0x0003
        mov word [rdi+3], 0x10CD
        add rdi, 5
        jmp parse_loop

    chk_vga:
        cmp word [rsi], 'ga'
        jne parse_loop
        add rsi, 2
        mov byte [rdi], 0xB8
        mov word [rdi+1], 0x0013
        mov word [rdi+3], 0x10CD
        add rdi, 5
        jmp parse_loop

    chk_box:
        cmp word [rsi], 'ox'
        jne parse_loop
        add rsi, 2
        mov byte [rdi], 0xB8
        mov word [rdi+1], 0xA000
        mov word [rdi+3], 0xC08E
        mov word [rdi+5], 0xFF31
        mov byte [rdi+7], 0xB9
        mov word [rdi+8], 64000
        mov word [rdi+10], 0x0BB0
        mov word [rdi+12], 0xAAF3
        add rdi, 14
        jmp parse_loop

    finish_bin:
        mov word [rdi], 0xF4FA
        mov word [out_buf + 510], 0xAA55

        ; open(argv[2], O_WRONLY|O_CREAT|O_TRUNC = 577, 0644)
        mov rax, 2
        mov rdi, [rsp+24]
        mov rsi, 577
        mov rdx, 0644o
        syscall
        mov r12, rax

        ; write(fd, out_buf, 512)
        mov rax, 1
        mov rdi, r12
        mov rsi, out_buf
        mov rdx, 512
        syscall

        ; Print "[hypc] Compiled 512B x86 boot sector!\n"
        mov rax, 1
        mov rdi, 1
        mov rsi, ok_msg
        mov rdx, 39
        syscall

        mov rax, 60
        xor rdi, rdi
        syscall

    usage_exit:
        mov rax, 1
        mov rdi, 1
        mov rsi, use_msg
        mov rdx, 35
        syscall
        mov rax, 60
        mov rdi, 1
        syscall

    ok_msg:  db "[hypc] Compiled 512B x86 boot sector!", 10
    use_msg: db "Usage: hypc <input.hc> <output.hcp>", 10
    file_end:
    src_buf: resb 16384
    out_buf: resb 512
    }
}
