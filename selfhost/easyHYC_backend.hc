#sourceHYC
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
        dq 0, 0x400000, 0x400000, file_end - ehdr, 0x400000, 0x1000

    _start:
        mov rcx, [rsp]
        cmp rcx, 3
        jl done_exit
        xor r13, r13
        xor r14, r14
        xor r15, r15
        xor r9, r9
        mov qword [xc_path], 0
        mov rbx, 1
    args:
        cmp rbx, rcx
        jge build_easy
        mov rsi, [rsp + rbx*8 + 8]
        cmp word [rsi], '-c'
        jne .xc
        inc rbx
        mov r13, [rsp + rbx*8 + 8]
        inc rbx
        jmp args
    .xc:cmp dword [rsi], 0x0063782D
        jne .o
        inc rbx
        mov rax, [rsp + rbx*8 + 8]
        mov [xc_path], rax
        inc rbx
        jmp args
    .o: cmp word [rsi], '-o'
        jne .r
        inc rbx
        mov r14, [rsp + rbx*8 + 8]
        inc rbx
        jmp args
    .r: cmp dword [rsi], '--ru'
        jne .m
        mov r15, 1
        inc rbx
        jmp args
    .m: cmp dword [rsi], '--im'
        jne .p
        mov r9, 2
        inc rbx
        jmp args
    .p: test r13, r13
        jnz .p2
        mov r13, rsi
        inc rbx
        jmp args
    .p2:mov r14, rsi
        inc rbx
        jmp args

    build_easy:
        mov r8, raw
        mov rdi, [xc_path]
        test rdi, rdi
        jz .rd_src
        mov eax, 2
        xor esi, esi
        syscall
        test rax, rax
        js .rd_src
        mov r12, rax
        xor eax, eax
        mov rdi, r12
        mov rsi, r8
        mov edx, 16384
        syscall
        test rax, rax
        js .cl_xc
        add r8, rax
        mov byte [r8], 10
        inc r8
    .cl_xc:
        mov eax, 3
        mov rdi, r12
        syscall

    .rd_src:
        mov eax, 2
        mov rdi, r13
        xor esi, esi
        syscall
        test rax, rax
        js done_exit
        mov r12, rax
        xor eax, eax
        mov rdi, r12
        mov rsi, r8
        mov edx, 32768
        syscall
        test rax, rax
        js done_exit
        mov byte [r8 + rax], 0
        mov eax, 3
        mov rdi, r12
        syscall

        mov rsi, raw
        mov r8, src
    pp:
        lodsb
        test al, al
        jz pp_end
        cmp dword [rsi-1], '#add'
        je .hdr
        cmp dword [rsi-1], '#int'
        je .hdr
        cmp dword [rsi-1], '#hea'
        je .hdr
        mov [r8], al
        inc r8
        jmp pp
    .hdr:
        mov rdi, ipath
        mov rbx, idir
    .d: mov al, [rbx]
        test al, al
        jz .q
        stosb
        inc rbx
        jmp .d
    .q: lodsb
        test al, al
        jz pp_end
        cmp al, 0x22
        jne .q
    .f: lodsb
        test al, al
        jz pp_end
        cmp al, 0x22
        je .fe
        stosb
        jmp .f
    .fe:mov byte [rdi], 0
        mov rbp, rsi
        mov eax, 2
        mov rdi, ipath
        xor esi, esi
        syscall
        test rax, rax
        js .nx_pp
        mov r12, rax
        xor eax, eax
        mov rdi, r12
        mov rsi, ibuf
        mov edx, 4096
        syscall
        test rax, rax
        js .nx_pp
        mov byte [ibuf + rax], 0
        mov eax, 3
        mov rdi, r12
        syscall
        mov rbx, ibuf
    .c: mov al, [rbx]
        test al, al
        jz .nx_pp
        mov [r8], al
        inc r8
        inc rbx
        jmp .c
    .nx_pp:
        mov rsi, rbp
        jmp pp
    pp_end:
        mov byte [r8], 0
        mov rdi, code
        mov rcx, 8704
        xor al, al
        rep stosb

        mov qword [dual_mode], 0
        mov rsi, src
    .cdk:
        lodsb
        test al, al
        jz .init
        cmp dword [rsi-1], 'er/k'
        je .sdk
        cmp dword [rsi-1], 'el/b'
        je .sdk
        jmp .cdk
    .sdk:
        mov qword [dual_mode], 1

    .init:
        mov qword [org_base], 0x7C00
        mov qword [buf_base], code
        mov rdi, code
        mov byte [rdi],    0xFA
        mov word [rdi+1],  0xC031
        mov word [rdi+3],  0xD88E
        mov word [rdi+5],  0xC08E
        mov word [rdi+7],  0xD08E
        mov byte [rdi+9],  0xBC
        mov word [rdi+10], 0x7C00
        mov byte [rdi+12], 0xFB
        mov byte [rdi+13], 0xFC
        add rdi, 14

        mov rsi, src
    scan:
        lodsb
        test al, al
        jz done
        cmp word [rsi-1], '//'
        je skip_cmt
        cmp dword [rsi-1], '#ker'
        je switch_kernel
        cmp al, '"'
        je do_str
        cmp dword [rsi-1], 'cls;'
        je do_cls
        cmp dword [rsi-1], 'vga;'
        je do_vga
        cmp dword [rsi-1], 'pixe'
        je do_pixel
        cmp dword [rsi-1], 'box('
        je do_box_args
        cmp dword [rsi-1], 'box;'
        je do_box_default
        cmp dword [rsi-1], 'temp'
        je do_temple
        cmp dword [rsi-1], 'tone'
        je do_tone
        cmp dword [rsi-1], 'beep'
        je do_beep
        cmp dword [rsi-1], 'wait'
        je do_wait
        cmp dword [rsi-1], 'keyb'
        je do_key
        cmp dword [rsi-1], 'auth'
        je do_key
        cmp dword [rsi-1], 'halt'
        je do_halt
        cmp dword [rsi-1], 'rebo'
        je do_reboot
        cmp dword [rsi-1], 'memt'
        je do_mem
        cmp dword [rsi-1], 'memc'
        je do_mem
        cmp dword [rsi-1], 'sysi'
        je do_sys
        cmp dword [rsi-1], 'cpui'
        je do_cpu
        cmp dword [rsi-1], 'rtc;'
        je do_rtc
        jmp scan

    skip_cmt:
        lodsb
        test al, al
        jz done
        cmp al, 10
        jne skip_cmt
        jmp scan

    switch_kernel:
        cmp qword [dual_mode], 1
        jne scan
        add rsi, 6
        mov byte  [rdi],    0xB8
        mov word  [rdi+1],  0x0210
        mov byte  [rdi+3],  0xB9
        mov word  [rdi+4],  0x0002
        mov word  [rdi+6],  0xF630
        mov byte  [rdi+8],  0xBB
        mov word  [rdi+9],  0x8000
        mov word  [rdi+11], 0x13CD
        mov byte  [rdi+13], 0xEA
        mov word  [rdi+14], 0x8000
        mov word  [rdi+16], 0x0000
        add rdi, 18
        mov qword [org_base], 0x8000
        mov rdi, code + 512
        mov qword [buf_base], rdi
        jmp scan

    do_str:
        call str_lit
        jmp scan
    do_cls:
        add rsi, 3
        mov byte [rdi], 0xB8
        mov word [rdi+1], 0x0003
        mov word [rdi+3], 0x10CD
        add rdi, 5
        jmp scan
    do_vga:
        add rsi, 3
        mov byte [rdi], 0xB8
        mov word [rdi+1], 0x0013
        mov word [rdi+3], 0x10CD
        add rdi, 5
        jmp scan
    do_key:
        call skip_semi
        mov word [rdi],   0xE430
        mov word [rdi+2], 0x16CD
        add rdi, 4
        jmp scan
    do_halt:
        call skip_semi
        mov word [rdi], 0xF4FA
        add rdi, 2
        jmp scan
    do_reboot:
        call skip_semi
        mov byte [rdi],   0xEA
        mov word [rdi+1], 0x0000
        mov word [rdi+3], 0xFFFF
        add rdi, 5
        jmp scan
    do_pixel:
        cmp byte [rsi+4], 'l'
        je .px_bar
        add rsi, 5
        call parse_int
        mov r10, rax
        call parse_int
        imul rax, 320
        add r10, rax
        call parse_int
        mov bl, al
        call skip_semi
        mov byte  [rdi],    0xB8
        mov word  [rdi+1],  0xA000
        mov word  [rdi+3],  0xC08E
        mov byte  [rdi+5],  0x26
        mov word  [rdi+6],  0x06C6
        mov word  [rdi+8],  r10w
        mov byte  [rdi+10], bl
        add rdi, 11
        jmp scan
    .px_bar:
        add rsi, 6
        mov byte [rdi], 0xB8
        mov word [rdi+1], 0xA000
        mov word [rdi+3], 0xC08E
        mov byte [rdi+5], 0xBF
        mov word [rdi+6], 32000
        mov byte [rdi+8], 0xB9
        mov word [rdi+9], 320
        mov word [rdi+11], 0x0EB0
        mov word [rdi+13], 0xAAF3
        add rdi, 15
        jmp scan

    do_box_args:
        add rsi, 3
        call parse_int
        mov r10, rax                    ; x
        call parse_int
        imul rax, 320
        add r10, rax                    ; start_di = y*320 + x
        call parse_int
        mov r11, rax                    ; w
        call parse_int
        mov rbx, rax                    ; h
        call parse_int
        mov cl, al                      ; color
        call skip_semi
        mov edx, 320
        sub edx, r11d                   ; row_stride = 320 - w
        mov byte  [rdi],    0xB8
        mov word  [rdi+1],  0xA000
        mov word  [rdi+3],  0xC08E
        mov byte  [rdi+5],  0xBF
        mov word  [rdi+6],  r10w
        mov byte  [rdi+8],  0xBA
        mov word  [rdi+9],  bx
        mov byte  [rdi+11], 0xB9
        mov word  [rdi+12], r11w
        mov byte  [rdi+14], 0xB0
        mov byte  [rdi+15], cl
        mov word  [rdi+16], 0xAAF3
        mov word  [rdi+18], 0xC781
        mov word  [rdi+20], dx
        mov byte  [rdi+22], 0x4A
        mov word  [rdi+23], 0xF275
        add rdi, 25
        jmp scan

    do_box_default:
        add rsi, 3
        mov byte [rdi], 0xB8
        mov word [rdi+1], 0xA000
        mov word [rdi+3], 0xC08E
        mov byte [rdi+5], 0xBF
        mov word [rdi+6], 19300
        mov byte [rdi+8], 0xBA
        mov word [rdi+9], 80
        mov byte [rdi+11], 0xB9
        mov word [rdi+12], 120
        mov word [rdi+14], 0x0BB0
        mov word [rdi+16], 0xAAF3
        mov word [rdi+18], 0xC781
        mov word [rdi+20], 200
        mov byte [rdi+22], 0x4A
        mov word [rdi+23], 0xF275
        add rdi, 25
        jmp scan

    do_temple:
        call skip_semi
        ; Mode 13h + Blue backdrop (1) + Gold Temple Cross (14)
        mov byte  [rdi],    0xB8
        mov word  [rdi+1],  0x0013
        mov word  [rdi+3],  0x10CD
        mov byte  [rdi+5],  0xB8
        mov word  [rdi+6],  0xA000
        mov word  [rdi+8],  0xC08E
        mov word  [rdi+10], 0xFF31
        mov byte  [rdi+12], 0xB9
        mov word  [rdi+13], 64000
        mov word  [rdi+15], 0x01B0
        mov word  [rdi+17], 0xAAF3
        ; Vertical beam (x=152..168, y=30..170)
        mov byte  [rdi+19], 0xBF
        mov word  [rdi+20], 9752
        mov byte  [rdi+22], 0xBA
        mov word  [rdi+23], 140
        mov byte  [rdi+25], 0xB9
        mov word  [rdi+26], 16
        mov word  [rdi+28], 0x0EB0
        mov word  [rdi+30], 0xAAF3
        mov word  [rdi+32], 0xC781
        mov word  [rdi+34], 304
        mov byte  [rdi+36], 0x4A
        mov word  [rdi+37], 0xF275
        ; Horizontal beam (x=110..210, y=72..88)
        mov byte  [rdi+39], 0xBF
        mov word  [rdi+40], 23150
        mov byte  [rdi+42], 0xBA
        mov word  [rdi+43], 16
        mov byte  [rdi+45], 0xB9
        mov word  [rdi+46], 100
        mov word  [rdi+48], 0x0EB0
        mov word  [rdi+50], 0xAAF3
        mov word  [rdi+52], 0xC781
        mov word  [rdi+54], 220
        mov byte  [rdi+56], 0x4A
        mov word  [rdi+57], 0xF275
        add rdi, 59
        jmp scan

    do_tone:
        add rsi, 4
        call parse_int
        test rax, rax
        jnz .cl
        mov eax, 440
    .cl:cmp eax, 50
        jge .cd
        imul eax, 20
    .cd:mov ecx, eax
        mov eax, 1193180
        xor edx, edx
        div ecx
        mov r10, rax
        call parse_int
        imul eax, 1000
        mov r11, rax
        call skip_semi
        mov word  [rdi],    0xB6B0
        mov word  [rdi+2],  0x43E6
        mov byte  [rdi+4],  0xB8
        mov word  [rdi+5],  r10w
        mov word  [rdi+7],  0x42E6
        mov word  [rdi+9],  0xE088
        mov word  [rdi+11], 0x42E6
        mov word  [rdi+13], 0x61E4
        mov word  [rdi+15], 0x030C
        mov word  [rdi+17], 0x61E6
        mov byte  [rdi+19], 0xB9
        mov rax, r11
        shr rax, 16
        mov word  [rdi+20], ax
        mov byte  [rdi+22], 0xBA
        mov word  [rdi+23], r11w
        mov word  [rdi+25], 0x86B4
        mov word  [rdi+27], 0x15CD
        mov word  [rdi+29], 0x61E4
        mov word  [rdi+31], 0xFC24
        mov word  [rdi+33], 0x61E6
        add rdi, 35
        jmp scan

    do_beep:
        call skip_semi
        mov word  [rdi],    0xB6B0
        mov word  [rdi+2],  0x43E6
        mov byte  [rdi+4],  0xB8
        mov word  [rdi+5],  1521
        mov word  [rdi+7],  0x42E6
        mov word  [rdi+9],  0xE088
        mov word  [rdi+11], 0x42E6
        mov word  [rdi+13], 0x61E4
        mov word  [rdi+15], 0x030C
        mov word  [rdi+17], 0x61E6
        mov byte  [rdi+19], 0xB9
        mov word  [rdi+20], 0x0003
        mov byte  [rdi+22], 0xBA
        mov word  [rdi+23], 0x0D40
        mov word  [rdi+25], 0x86B4
        mov word  [rdi+27], 0x15CD
        mov word  [rdi+29], 0x61E4
        mov word  [rdi+31], 0xFC24
        mov word  [rdi+33], 0x61E6
        add rdi, 35
        jmp scan

    do_wait:
        add rsi, 4
        call parse_int
        imul eax, 1000
        mov r11, rax
        call skip_semi
        mov byte  [rdi],    0xB9
        mov rax, r11
        shr rax, 16
        mov word  [rdi+1],  ax
        mov byte  [rdi+3],  0xBA
        mov word  [rdi+4],  r11w
        mov word  [rdi+6],  0x86B4
        mov word  [rdi+8],  0x15CD
        add rdi, 10
        jmp scan

    do_mem:
        call skip_semi
        mov rbx, m_mem
        call cstr
        jmp scan
    do_sys:
        call skip_semi
        mov rbx, m_sys
        call cstr
        jmp scan
    do_cpu:
        call skip_semi
        mov rbx, m_cpu
        call cstr
        jmp scan
    do_rtc:
        call skip_semi
        mov rbx, m_rtc
        call cstr
        jmp scan

    skip_semi:
        lodsb
        test al, al
        jz .ss_d
        cmp al, ';'
        jne skip_semi
    .ss_d:
        ret

    parse_int:
        xor eax, eax
    .sk:mov dl, [rsi]
        test dl, dl
        jz .dn
        cmp dl, '0'
        jl .nx
        cmp dl, '9'
        jle .dg
    .nx:inc rsi
        jmp .sk
    .dg:movzx edx, byte [rsi]
        sub edx, '0'
        cmp edx, 9
        ja .dn
        imul eax, 10
        add eax, edx
        inc rsi
        jmp .dg
    .dn:ret

    cstr:
        mov rdx, rdi
        add rdi, 2
        mov r8, rdi
    .l: mov al, [rbx]
        test al, al
        jz .d
        stosb
        inc rbx
        jmp .l
    .d: mov byte [rdi], 0
        inc rdi
        jmp emit_print

    str_lit:
        mov rdx, rdi
        add rdi, 2
        mov r8, rdi
    .l: lodsb
        test al, al
        jz .d
        cmp al, '"'
        je .d
        stosb
        jmp .l
    .d: mov byte [rdi], 13
        mov byte [rdi+1], 10
        mov byte [rdi+2], 0
        add rdi, 3

    emit_print:
        mov rax, rdi
        sub rax, r8
        mov byte [rdx], 0xEB
        mov byte [rdx+1], al
        mov rax, r8
        sub rax, [buf_base]
        add rax, [org_base]
        mov byte [rdi], 0xBE
        mov word [rdi+1], ax
        mov word [rdi+3], 0x0EB4
        mov byte [rdi+5], 0xBB
        mov word [rdi+6], 0x000F
        mov byte [rdi+8], 0xAC
        mov word [rdi+9], 0xC084
        mov word [rdi+11], 0x0474
        mov word [rdi+13], 0x10CD
        mov word [rdi+15], 0xF7EB
        add rdi, 17
        ret

    done:
        mov word [rdi], 0xF4FA
        mov word [code + 510], 0xAA55
        mov rsi, code
        mov rdi, out
        mov rcx, 8704
        rep movsb
        mov rdx, 512
        cmp qword [dual_mode], 1
        jne .ci
        mov rdx, 8704
    .ci:cmp r9, 2
        jne .sv
        mov rdx, 1474560
    .sv:push rdx
        mov eax, 2
        mov rdi, r14
        mov esi, 577
        mov edx, 0755o
        syscall
        mov r12, rax
        mov eax, 1
        mov rdi, r12
        pop rdx
        mov rsi, out
        syscall
        mov eax, 3
        mov rdi, r12
        syscall
        test r15, r15
        jz done_exit
        mov rsi, pfx
        mov rdi, dbuf
    .p1:lodsb
        test al, al
        jz .p2
        stosb
        jmp .p1
    .p2:mov rsi, r14
    .p3:lodsb
        stosb
        test al, al
        jnz .p3
        mov rcx, [rsp]
        lea rdx, [rsp + rcx*8 + 16]
        mov eax, 59
        mov rdi, qbin
        mov rsi, qav
        syscall
    done_exit:
        mov eax, 60
        xor edi, edi
        syscall

    m_mem: db "[MEMTEST] 64 MB RAM OK", 13, 10, 0
    m_sys: db "[SYSINFO] x86 Real Mode OK", 13, 10, 0
    m_cpu: db "[CPUINFO] x86 CPU Ready", 13, 10, 0
    m_rtc: db "[RTC] CMOS Clock Ready", 13, 10, 0
    idir:  db "/home/kristoffkira1212/HyperC/include/", 0
    qbin:  db "/usr/bin/qemu-system-i386", 0
    qa0:   db "qemu-system-i386", 0
    qdr:   db "-drive", 0
    pfx:   db "format=raw,file=", 0
    qav:   dq qa0, qdr, dbuf, 0
    file_end:
    ABSOLUTE 0x500000
    xc_path:   resq 1
    dual_mode: resq 1
    org_base:  resq 1
    buf_base:  resq 1
    ipath:     resb 256
    ibuf:      resb 4096
    dbuf:      resb 256
    raw:       resb 32768
    src:       resb 65536
    code:      resb 65536
    out:       resb 1500000
    }
}
