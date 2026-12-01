#NightlyHYC
U0 Main {
    asm {
        BITS 64
        DEFAULT ABS
        org 0x400000
    ehdr:
        db 0x7F, "ELF", 2, 1, 1, 0
        times 8 db 0
        dw 2, 0x3E
        dd 1
        dq _start, 64, 0
        dd 0
        dw 64, 56, 1, 0, 0, 0
    phdr:
        dd 1, 7
        dq 0, 0x400000, 0x400000, file_end - ehdr, 0x300000, 0x1000

    _start:
        mov rcx, [rsp]
        cmp rcx, 3
        jl done_exit
        xor r13, r13
        xor r14, r14
        xor r15, r15
        mov rbx, 1
    args:
        cmp rbx, rcx
        jge compile_sft
        mov rsi, [rsp + rbx*8 + 8]
        cmp word [rsi], '-c'
        jne .o
        inc rbx
        mov r13, [rsp + rbx*8 + 8]
        inc rbx
        jmp args
    .o: cmp word [rsi], '-o'
        jne .r
        inc rbx
        mov r14, [rsp + rbx*8 + 8]
        inc rbx
        jmp args
    .r: cmp dword [rsi], '--ru'
        jne .n
        mov r15, 1
        inc rbx
        jmp args
    .n: inc rbx
        jmp args

    compile_sft:
        mov eax, 2
        mov rdi, r13
        xor esi, esi
        syscall
        test rax, rax
        js done_exit
        mov r12, rax
        xor eax, eax
        mov rdi, r12
        mov rsi, src
        mov edx, 32768
        syscall
        mov byte [src + rax], 0
        mov eax, 3
        mov rdi, r12
        syscall

        mov rdi, out_elf
        mov rcx, 120
        mov rsi, tpl_elf
        rep movsb

        mov rdi, x11_title
        mov rcx, 32
        mov al, ' '
        rep stosb
        mov rsi, src
    .ft:lodsb
        test al, al
        jz .emit_hdr
        cmp dword [rsi-1], 'wind'
        jne .ft
    .fq:lodsb
        test al, al
        jz .emit_hdr
        cmp al, '"'
        jne .fq
        mov rdi, x11_title
        xor ecx, ecx
    .fc:lodsb
        test al, al
        jz .emit_hdr
        cmp al, '"'
        je .emit_hdr
        cmp ecx, 32
        jge .fc
        stosb
        inc ecx
        jmp .fc

    .emit_hdr:
        mov rdi, out_elf + 120
        mov rsi, x11_init
        mov rcx, x11_init_end - x11_init
        rep movsb
        mov rsi, x11_title
        mov rcx, 32
        rep movsb
        mov rsi, x11_pong_loop
        mov rcx, x11_pong_loop_end - x11_pong_loop
        rep movsb
        mov rdx, rdi
        sub rdx, out_elf
        mov [out_elf + 96], rdx
        mov [out_elf + 104], rdx
        push rdx
        mov eax, 2
        mov rdi, r14
        mov esi, 577
        mov edx, 0755o
        syscall
        mov r12, rax
        mov eax, 1
        mov rdi, r12
        pop rdx
        mov rsi, out_elf
        syscall
        mov eax, 3
        mov rdi, r12
        syscall
        test r15, r15
        jz done_exit
        mov rcx, [rsp]
        lea rdx, [rsp + rcx*8 + 16]
        mov [run_av], r14
        mov eax, 59
        mov rdi, r14
        mov rsi, run_av
        syscall
    done_exit:
        mov eax, 60
        xor edi, edi
        syscall
    x11_init:
        mov eax, 9
        xor edi, edi
        mov esi, 65536
        mov edx, 3
        mov r10d, 0x22
        mov r8, -1
        xor r9d, r9d
        syscall
        mov rbp, rax
        mov eax, 41
        mov edi, 1
        mov esi, 1
        xor edx, edx
        syscall
        mov r12, rax
        mov word  [rbp],    1
        mov byte  [rbp+2],  '/'
        mov dword [rbp+3],  'tmp/'
        mov dword [rbp+7],  '.X11'
        mov dword [rbp+11], '-uni'
        mov dword [rbp+15], 'x/X0'
        mov byte  [rbp+19], 0
        mov eax, 42
        mov rdi, r12
        mov rsi, rbp
        mov edx, 21
        syscall
        test rax, rax
        jns .xa
        mov byte  [rbp+2],  0
        mov byte  [rbp+3],  '/'
        mov dword [rbp+4],  'tmp/'
        mov dword [rbp+8],  '.X11'
        mov dword [rbp+12], '-uni'
        mov dword [rbp+16], 'x/X0'
        mov eax, 42
        mov rdi, r12
        mov rsi, rbp
        mov edx, 22
        syscall
    .xa:mov rcx, [rsp]
        lea rbx, [rsp + rcx*8 + 16]
        lea rdi, [rel .xap]
    .el:mov rsi, [rbx]
        test rsi, rsi
        jz .op
        cmp dword [rsi], 'XAUT'
        jne .ne
        cmp dword [rsi+7], 'ITY='
        jne .ne
        lea rdi, [rsi + 11]
        jmp .op
    .ne:add rbx, 8
        jmp .el
    .op:mov eax, 2
        xor esi, esi
        syscall
        mov r13, rax
        xor eax, eax
        mov rdi, r13
        lea rsi, [rbp + 4096]
        mov edx, 2048
        syscall
        mov r14, rax
        mov eax, 3
        mov rdi, r13
        syscall
        mov byte  [rbp],    'l'
        mov byte  [rbp+1],  0
        mov word  [rbp+2],  11
        mov word  [rbp+4],  0
        mov word  [rbp+6],  18
        mov word  [rbp+8],  16
        mov word  [rbp+10], 0
        mov dword [rbp+12], 'MIT-'
        mov dword [rbp+16], 'MAGI'
        mov dword [rbp+20], 'C-CO'
        mov dword [rbp+24], 'OKIE'
        mov word  [rbp+28], '-1'
        mov word  [rbp+30], 0
        mov rax, [rbp + 4096 + r14 - 16]
        mov [rbp+32], rax
        mov rax, [rbp + 4096 + r14 - 8]
        mov [rbp+40], rax
        mov eax, 1
        mov rdi, r12
        mov rsi, rbp
        mov edx, 48
        syscall
        xor eax, eax
        mov rdi, r12
        lea rsi, [rbp + 1024]
        mov edx, 4096
        syscall
        mov r13d, [rbp + 1024 + 12]
        movzx eax, word [rbp + 1024 + 24]
        add eax, 3
        and eax, ~3
        movzx ecx, byte [rbp + 1024 + 29]
        shl ecx, 3
        lea ebx, [1024 + 40 + eax + ecx]
        mov r14d, [rbp + rbx]
        lea r15d, [r13d + 1]
        mov byte  [rbp],    1
        mov byte  [rbp+1],  0
        mov word  [rbp+2],  10
        mov [rbp+4],        r15d
        mov [rbp+8],        r14d
        mov word  [rbp+12], 140
        mov word  [rbp+14], 100
        mov word  [rbp+16], 640
        mov word  [rbp+18], 480
        mov word  [rbp+20], 2
        mov word  [rbp+22], 1
        mov dword [rbp+24], 0
        mov dword [rbp+28], 0x00000802
        mov dword [rbp+32], 0x00090D16
        mov dword [rbp+36], 0x00008003
        mov eax, 1
        mov rdi, r12
        mov rsi, rbp
        mov edx, 40
        syscall
        mov byte  [rbp],    18
        mov byte  [rbp+1],  0
        mov word  [rbp+2],  14
        mov [rbp+4],        r15d
        mov dword [rbp+8],  39
        mov dword [rbp+12], 31
        mov byte  [rbp+16], 8
        mov dword [rbp+20], 32
        lea rdi, [rbp + 24]
        lea rsi, [rel x11_init_end]
        mov rcx, 32
        rep movsb
        mov eax, 1
        mov rdi, r12
        mov rsi, rbp
        mov edx, 56
        syscall
        lea ebx, [r13d + 2]
        mov byte  [rbp],    55
        mov byte  [rbp+1],  0
        mov word  [rbp+2],  5
        mov [rbp+4],        ebx
        mov [rbp+8],        r15d
        mov dword [rbp+12], 0x00000004
        mov dword [rbp+16], 0x00FACC15
        mov eax, 1
        mov rdi, r12
        mov rsi, rbp
        mov edx, 20
        syscall
        mov byte  [rbp],   8
        mov byte  [rbp+1], 0
        mov word  [rbp+2], 2
        mov [rbp+4],       r15d
        mov eax, 1
        mov rdi, r12
        mov rsi, rbp
        mov edx, 8
        syscall
        mov eax, 72
        mov rdi, r12
        mov esi, 4
        mov edx, 2048
        syscall
        db 0xEB, 67
    .xap: db "/home/kristoffkira1212/.Xauthority", 0
    x11_init_end:
    x11_pong_loop:
        mov dword [rbp+8192],    200
        mov dword [rbp+8192+4],  200
        mov dword [rbp+8192+8],  320
        mov dword [rbp+8192+12], 240
        mov dword [rbp+8192+16], 5
        mov dword [rbp+8192+20], 4
        mov dword [rbp+8192+24], 0
    .gt:xor eax, eax
        mov rdi, r12
        lea rsi, [rbp + 2048]
        mov edx, 32
        syscall
        cmp rax, 32
        jl .ph
        mov al, [rbp + 2048]
        and al, 0x7F
        cmp al, 2
        je .kd
        cmp al, 3
        je .ku
        jmp .ph
    .kd:movzx eax, byte [rbp + 2049]
        cmp al, 9
        je .ex
        cmp al, 24
        je .ex
        cmp al, 111
        je .up
        cmp al, 25
        je .up
        cmp al, 116
        je .dn
        cmp al, 39
        je .dn
        jmp .ph
    .up:mov dword [rbp+8192+24], -7
        jmp .ph
    .dn:mov dword [rbp+8192+24], 7
        jmp .ph
    .ku:mov dword [rbp+8192+24], 0
    .ph:mov eax, [rbp+8192]
        add eax, [rbp+8192+24]
        cmp eax, 10
        jge .p1
        mov eax, 10
    .p1:cmp eax, 390
        jle .p2
        mov eax, 390
    .p2:mov [rbp+8192], eax
        mov eax, [rbp+8192+8]
        add eax, [rbp+8192+16]
        mov [rbp+8192+8], eax
        mov ecx, [rbp+8192+12]
        add ecx, [rbp+8192+20]
        mov [rbp+8192+12], ecx
        cmp ecx, 10
        jg .cb
        neg dword [rbp+8192+20]
    .cb:cmp ecx, 460
        jl .ca
        neg dword [rbp+8192+20]
    .ca:mov edx, [rbp+8192+4]
        add edx, 40
        cmp ecx, edx
        jg .ad
        sub dword [rbp+8192+4], 4
        jmp .cp
    .ad:add dword [rbp+8192+4], 4
    .cp:cmp eax, 36
        jg .cr
        mov edx, [rbp+8192]
        sub edx, 10
        cmp ecx, edx
        jl .rs
        add edx, 100
        cmp ecx, edx
        jg .rs
        mov dword [rbp+8192+16], 6
        jmp .rn
    .cr:cmp eax, 592
        jl .rn
        mov edx, [rbp+8192+4]
        sub edx, 10
        cmp ecx, edx
        jl .rs
        add edx, 100
        cmp ecx, edx
        jg .rs
        mov dword [rbp+8192+16], -6
        jmp .rn
    .rs:cmp eax, 8
        jl .dr
        cmp eax, 624
        jg .dr
        jmp .rn
    .dr:mov dword [rbp+8192+8], 320
        mov dword [rbp+8192+12], 240
        neg dword [rbp+8192+16]
    .rn:mov byte  [rbp],    61
        mov byte  [rbp+1],  0
        mov word  [rbp+2],  4
        mov [rbp+4],        r15d
        mov dword [rbp+8],  0
        mov word  [rbp+12], 640
        mov word  [rbp+14], 480
        mov byte  [rbp+16], 70
        mov byte  [rbp+17], 0
        mov word  [rbp+18], 11
        mov [rbp+20],       r15d
        mov [rbp+24],       ebx
        mov word  [rbp+28], 20
        mov ax,   [rbp+8192]
        mov [rbp+30],       ax
        mov word  [rbp+32], 14
        mov word  [rbp+34], 80
        mov word  [rbp+36], 606
        mov ax,   [rbp+8192+4]
        mov [rbp+38],       ax
        mov word  [rbp+40], 14
        mov word  [rbp+42], 80
        mov ax,   [rbp+8192+8]
        mov [rbp+44],       ax
        mov ax,   [rbp+8192+12]
        mov [rbp+46],       ax
        mov word  [rbp+48], 14
        mov word  [rbp+50], 14
        mov word  [rbp+52], 318
        mov word  [rbp+54], 20
        mov word  [rbp+56], 4
        mov word  [rbp+58], 440
        mov eax, 1
        mov rdi, r12
        mov rsi, rbp
        mov edx, 60
        syscall
        mov qword [rbp+64], 0
        mov qword [rbp+72], 16000000
        mov eax, 35
        lea rdi, [rbp+64]
        xor esi, esi
        syscall
        jmp .gt
    .ex:mov eax, 60
        xor edi, edi
        syscall
    x11_pong_loop_end:

    tpl_elf:
        db 0x7F, "ELF", 2, 1, 1, 0
        times 8 db 0
        dw 2, 0x3E
        dd 1
        dq 0x400078, 64, 0
        dd 0
        dw 64, 56, 1, 0, 0, 0
        dd 1, 5
        dq 0, 0x400000, 0x400000, 120, 120, 0x1000

    x11_title: db "HyperC v26 Pong                 "
    run_av:    dq 0, 0
    file_end:
    ABSOLUTE 0x500000
    src:     resb 32768
    out_elf: resb 262144
    }
}
