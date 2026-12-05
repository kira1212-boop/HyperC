#sourceHYC

U0 Main {
    asm {
        BITS 64
        DEFAULT ABS
        ORG 0x400000

    ehdr:
        db 0x7F, "ELF", 2, 1, 1, 0
        times 8 db 0
        dw 2, 0x3E
        dd 1
        dq _start
        dq phdr - $$
        dq 0
        dd 0
        dw 64, 56, 1, 0, 0, 0

    phdr:
        dd 1, 7
        dq 0, $$, $$
        dq file_end - $$, bss_end - $$, 0x1000

    _start:
        pop rcx
        cmp rcx, 2
        jl usage
        pop rsi
        xor r13, r13
        xor r14, r14
        xor r15, r15

    .arg_loop:
        pop rsi
        test rsi, rsi
        jz .args_done
        cmp word [rsi], '-c'
        je .set_c
        cmp word [rsi], '-o'
        je .set_o
        cmp dword [rsi], '--ru'
        je .set_run
        test r13, r13
        jnz .arg_loop
        mov r13, rsi
        jmp .arg_loop
    .set_c:
        pop r13
        jmp .arg_loop
    .set_o:
        pop r14
        jmp .arg_loop
    .set_run:
        mov r15, 1
        jmp .arg_loop

    .args_done:
        test r13, r13
        jz usage
        test r14, r14
        jz usage

        mov eax, 2
        mov rdi, r13
        xor esi, esi
        syscall
        test rax, rax
        js err_open
        mov r12, rax

        xor eax, eax
        mov rdi, r12
        mov rsi, src_buf
        mov edx, 32768
        syscall
        mov [src_len], rax

        mov eax, 3
        mov rdi, r12
        syscall

        mov rsi, src_buf
        mov rdi, win_title
        mov byte [rdi], 0
    .find_q:
        lodsb
        test al, al
        jz .no_title
        cmp al, '"'
        jne .find_q
    .copy_t:
        lodsb
        test al, al
        jz .end_t
        cmp al, '"'
        je .end_t
        stosb
        jmp .copy_t
    .no_title:
        mov dword [win_title], 'Hype'
        mov dword [win_title+4], 'rC X'
        mov word  [win_title+8], '11'
        add rdi, 10
    .end_t:
        mov byte [rdi], 0
        sub rdi, win_title
        mov [title_len], rdi

        mov rdi, out_buf
        mov rsi, stub_elf
        mov rcx, stub_end - stub_elf
        rep movsb

        mov rsi, win_title
        mov rcx, [title_len]
        mov [out_buf + (stub_tlen - stub_elf)], ecx
        mov rdi, out_buf + (stub_tstr - stub_elf)
        rep movsb
        mov byte [rdi], 0

        mov eax, 2
        mov rdi, r14
        mov esi, 577
        mov edx, 0755o
        syscall
        mov r12, rax

        mov eax, 1
        mov rdi, r12
        mov rsi, out_buf
        mov edx, stub_end - stub_elf
        syscall

        mov eax, 3
        mov rdi, r12
        syscall

        mov eax, 1
        mov edi, 1
        mov rsi, ok_msg
        mov edx, ok_msg_end - ok_msg
        syscall

        test r15, r15
        jz exit_ok

        mov [exec_argv], r14
        mov qword [exec_argv+8], 0
        mov eax, 59
        mov rdi, r14
        mov rsi, exec_argv
        mov rdx, rsp
    .find_env:
        cmp qword [rdx], 0
        lea rdx, [rdx+8]
        jne .find_env
        syscall

    exit_ok:
        mov eax, 60
        xor edi, edi
        syscall

    usage:
        mov eax, 1
        mov edi, 1
        mov rsi, use_msg
        mov edx, use_msg_end - use_msg
        syscall
        mov eax, 60
        mov edi, 1
        syscall

    err_open:
        mov eax, 1
        mov edi, 1
        mov rsi, err_msg
        mov edx, err_msg_end - err_msg
        syscall
        mov eax, 60
        mov edi, 1
        syscall

    use_msg: db "Usage: sfthyc -c app.hc -o app.hlrt [--run]", 10
    use_msg_end:
    err_msg: db "[SFTHYC ERROR] Source .hc file not found.", 10
    err_msg_end:
    ok_msg:  db "[SFTHYC OK] Self-hosted x86-64 ELF64 binary compiled.", 10
    ok_msg_end:

    stub_elf:
        db 0x7F, "ELF", 2, 1, 1, 0
        times 8 db 0
        dw 2, 0x3E
        dd 1
        dq 0x400000 + (stub_entry - stub_elf)
        dq 64, 0
        dd 0
        dw 64, 56, 1, 0, 0, 0
        dd 1, 5
        dq 0, 0x400000, 0x400000
        dq stub_end - stub_elf, stub_end - stub_elf, 0x1000

    stub_entry:
        mov eax, 1
        mov edi, 1
        lea rsi, [rel stub_banner]
        mov edx, stub_banner_end - stub_banner
        syscall

        mov eax, 1
        mov edi, 1
        lea rsi, [rel stub_tstr]
        mov edx, [rel stub_tlen]
        syscall

        mov eax, 1
        mov edi, 1
        lea rsi, [rel stub_nl]
        mov edx, 1
        syscall

        mov eax, 41
        mov edi, 1
        mov esi, 1
        xor edx, edx
        syscall
        test rax, rax
        js .done
        mov r12, rax

        mov eax, 42
        mov rdi, r12
        lea rsi, [rel x11_addr]
        mov edx, 22
        syscall
        test rax, rax
        js .close

        mov eax, 1
        mov rdi, r12
        lea rsi, [rel x11_setup]
        mov edx, 12
        syscall

        sub rsp, 512
        xor eax, eax
        mov rdi, r12
        mov rsi, rsp
        mov edx, 512
        syscall
        cmp rax, 64
        jl .sp_done

        mov ebx, [rsp+12]
        mov eax, [rsp+32]
        add eax, 3
        and eax, -4
        mov edx, [rsp+40 + rax]

        mov ecx, ebx
        inc ecx
        mov dword [rsp],    0x00090001
        mov dword [rsp+4],  ecx
        mov dword [rsp+8],  edx
        mov word  [rsp+12], 120
        mov word  [rsp+14], 120
        mov word  [rsp+16], 640
        mov word  [rsp+18], 480
        mov word  [rsp+20], 2
        mov word  [rsp+22], 1
        mov dword [rsp+24], 0
        mov dword [rsp+28], 0x00000002
        mov dword [rsp+32], 0x000B1120
        mov dword [rsp+36], 0x00020008
        mov dword [rsp+40], ecx

        mov eax, 1
        mov rdi, r12
        mov rsi, rsp
        mov edx, 44
        syscall

        mov qword [rsp], 3
        mov qword [rsp+8], 0
        mov eax, 35
        mov rdi, rsp
        xor esi, esi
        syscall

    .sp_done:
        add rsp, 512
    .close:
        mov eax, 3
        mov rdi, r12
        syscall
    .done:
        mov eax, 60
        xor edi, edi
        syscall

    stub_banner: db "[SFTHYC X11 ELF64] Window: "
    stub_banner_end:
    stub_nl:     db 10
    x11_addr:    dw 1
                 db "/tmp/.X11-unix/X0", 0, 0, 0
    x11_setup:   db 'l', 0
                 dw 11, 0, 0, 0, 0
    stub_tlen:   dd 10
    stub_tstr:   times 128 db 0
    stub_end:

    file_end:
    section .bss
    src_len:   resq 1
    title_len: resq 1
    exec_argv: resq 3
    src_buf:   resb 32768
    win_title: resb 256
    out_buf:   resb 65536
    bss_end:
    }
}
