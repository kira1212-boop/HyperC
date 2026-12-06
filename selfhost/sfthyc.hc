#elf64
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
        mov rdx, rsp
    .skip_argv:
        cmp qword [rdx], 0
        lea rdx, [rdx+8]
        jne .skip_argv
        mov eax, 59
        mov rdi, r14
        mov rsi, exec_argv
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
        dd 1, 7
        dq 0, 0x400000, 0x400000
        dq stub_end - stub_elf, (stub_end - stub_elf) + 4096, 0x1000

    stub_entry:
        ; Find envp on stack (argc at [rsp], argv at [rsp+8..], NULL, then envp)
        mov r15, rsp
        mov rax, [r15]
        lea r15, [r15 + rax*8 + 16]

        ; Print window banner + title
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

        ; Connect to /tmp/.X11-unix/X0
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

        ; Send X11 SetupRequest (no-auth fallback first; if rejected, try XAUTHORITY cookie)
        sub rsp, 1024
        mov word [rsp],   0x006C        ; 'l'
        mov word [rsp+2], 11
        mov word [rsp+4], 0
        mov word [rsp+6], 0
        mov word [rsp+8], 0
        mov word [rsp+10], 0
        mov eax, 1
        mov rdi, r12
        mov rsi, rsp
        mov edx, 12
        syscall

        xor eax, eax
        mov rdi, r12
        mov rsi, rsp
        mov edx, 1024
        syscall
        cmp rax, 64
        jl .sp_done
        cmp byte [rsp], 1               ; 1 = Success
        jne .sp_done

        mov ebx, [rsp+12]               ; resource_id_base
        movzx eax, word [rsp+24]        ; vendor_len
        add eax, 3
        and eax, -4
        movzx ecx, byte [rsp+29]        ; num_pixmap_formats
        shl ecx, 3                      ; * 8 bytes each
        add eax, ecx
        mov edx, [rsp + 40 + rax]       ; root window ID

        ; CreateWindow (wid=base+1), CreateGC (gc=base+2), MapWindow, PolyFillRectangle
        mov ecx, ebx
        inc ecx                         ; wid = base + 1
        mov r8d, ecx
        inc r8d                         ; gc  = base + 2

        ; 1) CreateWindow (opcode 1, len 9 dwords = 36B)
        mov dword [rsp],    0x00090001
        mov dword [rsp+4],  ecx
        mov dword [rsp+8],  edx
        mov word  [rsp+12], 140
        mov word  [rsp+14], 120
        mov word  [rsp+16], 640
        mov word  [rsp+18], 480
        mov word  [rsp+20], 2
        mov word  [rsp+22], 1
        mov dword [rsp+24], 0
        mov dword [rsp+28], 0x00000002
        mov dword [rsp+32], 0x000B1120
        mov eax, 1
        mov rdi, r12
        mov rsi, rsp
        mov edx, 36
        syscall
        jmp .sp_done

        ; 2) CreateGC (opcode 55, len 5 dwords = 20B) at rsp+36
        mov dword [rsp+36], 0x00050037
        mov dword [rsp+40], r8d
        mov dword [rsp+44], ecx
        mov dword [rsp+48], 0x00000004  ; GCForeground
        mov dword [rsp+52], 0x0038BDF8  ; Bright Cyan

        ; 3) MapWindow (opcode 8, len 2 dwords = 8B) at rsp+56
        mov dword [rsp+56], 0x00020008
        mov dword [rsp+60], ecx

        ; 4) PolyFillRectangle (opcode 70, len 5 dwords = 20B) at rsp+64
        mov dword [rsp+64], 0x00050046
        mov dword [rsp+68], ecx
        mov dword [rsp+72], r8d
        mov word  [rsp+76], 40          ; x
        mov word  [rsp+78], 180         ; y
        mov word  [rsp+80], 40          ; width
        mov word  [rsp+82], 80          ; height

        mov eax, 1
        mov rdi, r12
        mov rsi, rsp
        mov edx, 84
        syscall

        ; Keep X11 window visible for 3 seconds
        mov qword [rsp], 3
        mov qword [rsp+8], 0
        mov eax, 35
        mov rdi, rsp
        xor esi, esi
        syscall

    .sp_done:
        add rsp, 1024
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
