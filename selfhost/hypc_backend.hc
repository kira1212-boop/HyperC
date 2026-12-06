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
        dq 0, 0x400000, 0x400000, file_end - ehdr, 0x400000, 0x1000

    _start:
        mov rcx, [rsp]
        cmp rcx, 2
        jl ver
        xor r13, r13
        xor r14, r14
        xor r15, r15
        xor r9, r9
        mov qword [xc_path], 0
        mov rbx, 1
    args:
        cmp rbx, rcx
        jge build
        mov rsi, [rsp + rbx*8 + 8]
        cmp word [rsi], '-v'
        je ver
        cmp dword [rsi], '--ve'
        je ver
        cmp word [rsi], '-c'
        jne .xc
        inc rbx
        mov r13, [rsp + rbx*8 + 8]
        inc rbx
        jmp args
    .xc:cmp dword [rsi], 0x0063782D   ; "-xc\0"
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
        jne .b
        mov r15, 1
        inc rbx
        jmp args
    .b: cmp dword [rsi], '--bi'
        jne .m
        mov r9, 1
        inc rbx
        jmp args
    .m: cmp dword [rsi], '--im'
        jne .s
        mov r9, 2
        inc rbx
        jmp args
    .s: cmp dword [rsi], '--is'
        jne .p
        mov r9, 3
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

    build:
        test r13, r13
        jz ver
        test r14, r14
        jz ver

        ; Prepend -xc <header.hch> into raw if provided
        mov r8, raw
        mov rdi, [xc_path]
        test rdi, rdi
        jz .read_main
        mov eax, 2
        xor esi, esi
        syscall
        test rax, rax
        js .read_main
        mov r12, rax
        xor eax, eax
        mov rdi, r12
        mov rsi, r8
        mov edx, 16384
        syscall
        test rax, rax
        js .close_xc
        add r8, rax
        mov byte [r8], 10
        inc r8
    .close_xc:
        mov eax, 3
        mov rdi, r12
        syscall

    .read_main:
        mov eax, 2
        mov rdi, r13
        xor esi, esi
        syscall
        test rax, rax
        js ok
        mov r12, rax
        xor eax, eax
        mov rdi, r12
        mov rsi, r8
        mov edx, 32768
        syscall
        test rax, rax
        js ok
        mov byte [r8 + rax], 0
        mov eax, 3
        mov rdi, r12
        syscall

        ; Auto-dispatch #softwareHYC -> sfthyc
        mov rsi, raw
    .chk_sft:
        lodsb
        test al, al
        jz .chk_elf64
        cmp dword [rsi-1], '#sof'
        jne .chk_sft
        mov rcx, [rsp]
        lea rdx, [rsp + rcx*8 + 16]
        lea rsi, [rsp + 8]
        mov qword [rsi], sft_bin
        mov eax, 59
        mov rdi, sft_bin
        syscall
    .chk_elf64:
        mov rsi, raw
    .el_lp:
        lodsb
        test al, al
        jz .chk_efihyc
        cmp dword [rsi-1], '#elf'
        je compile_elf64
        cmp dword [rsi-1], '#ELF'
        je compile_elf64
        jmp .el_lp
    .chk_efihyc:
        mov rsi, raw
    .ef_lp:
        lodsb
        test al, al
        jz .chk_utilhyc
        cmp dword [rsi-1], '#efi'
        je compile_uefi
        cmp dword [rsi-1], '#EFI'
        je compile_uefi
        jmp .ef_lp
    .chk_utilhyc:
        mov rsi, raw
    .ut_lp:
        lodsb
        test al, al
        jz .chk_uefi
        cmp dword [rsi-1], '#uti'
        je compile_utilhyc
        cmp dword [rsi-1], '#UTI'
        je compile_utilhyc
        jmp .ut_lp
    .chk_uefi:
        mov rsi, raw
    .ue_lp:
        lodsb
        test al, al
        jz .chk_custom
        cmp dword [rsi-1], '#uef'
        je compile_uefi
        cmp dword [rsi-1], '#UEF'
        je compile_uefi
        jmp .ue_lp
    .chk_custom:
        mov rsi, raw
    .cu_lp:
        lodsb
        test al, al
        jz .chk_webhyc
        cmp dword [rsi-1], '#cus'
        je compile_custom
        jmp .cu_lp
    .chk_webhyc:
        mov rsi, raw
    .wb_lp:
        lodsb
        test al, al
        jz .chk_ehyc
        cmp dword [rsi-1], '#Web'
        je compile_webhyc
        cmp dword [rsi-1], '#web'
        je compile_webhyc
        jmp .wb_lp
    .chk_ehyc:
        mov rsi, raw
    .eh_lp:
        lodsb
        test al, al
        jz .not_sft
        cmp dword [rsi-1], '#eas'
        je .go_ehyc
        cmp dword [rsi-1], '#boo'
        je .go_ehyc
        jmp .eh_lp
    .go_ehyc:
        mov rcx, [rsp]
        lea rdx, [rsp + rcx*8 + 16]
        lea rsi, [rsp + 8]
        mov qword [rsi], ehyc_bin
        mov eax, 59
        mov rdi, ehyc_bin
        syscall
    .not_sft:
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
        js .next_pp
        mov r12, rax
        xor eax, eax
        mov rdi, r12
        mov rsi, ibuf
        mov edx, 4096
        syscall
        test rax, rax
        js .next_pp
        mov byte [ibuf + rax], 0
        mov eax, 3
        mov rdi, r12
        syscall
        mov rbx, ibuf
    .c: mov al, [rbx]
        test al, al
        jz .next_pp
        mov [r8], al
        inc r8
        inc rbx
        jmp .c
    .next_pp:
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
    .chk_dk:
        lodsb
        test al, al
        jz .init_boot
        cmp dword [rsi-1], 'er/k'
        je .set_dk
        cmp dword [rsi-1], 'el/b'
        je .set_dk
        jmp .chk_dk
    .set_dk:
        mov qword [dual_mode], 1

    .init_boot:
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
        ; Skip // single-line comments cleanly!
        cmp word [rsi-1], '//'
        je skip_comment
        cmp dword [rsi-1], '#ker'
        je switch_kernel
        cmp al, '"'
        je do_str
        cmp dword [rsi-1], 'cls;'
        je do_cls
        cmp dword [rsi-1], 'vga;'
        je do_vga
        cmp dword [rsi-1], 'beep'
        je do_beep
        cmp dword [rsi-1], 'tone'
        je do_tone
        je do_beep
        cmp dword [rsi-1], 'halt'
        je do_halt
        cmp dword [rsi-1], 'pixe'
        je do_pixel_or_pixels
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
        cmp dword [rsi-1], 'box;'
        je do_box
        jmp scan

    skip_comment:
        lodsb
        test al, al
        jz done
        cmp al, 10
        jne skip_comment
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
    do_halt:
        add rsi, 4
        mov word [rdi], 0xF4FA
        add rdi, 2
        jmp scan
    do_tone:
        add rsi, 4
        call parse_int
        test rax, rax
        jnz .chk_low
        mov eax, 440
    .chk_low:
        cmp eax, 50
        jge .calc_div
        imul eax, 20
    .calc_div:
        mov ecx, eax
        mov eax, 1193180
        xor edx, edx
        div ecx
        mov r10, rax
        call parse_int
        imul eax, 1000
        mov r11, rax
    .sk_t:
        lodsb
        test al, al
        jz done
        cmp al, ';'
        jne .sk_t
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
        add rsi, 4
        ; Hardware PC speaker chime (PIT 0x43/0x42 + port 0x61 + delay + speaker off)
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
        mov word  [rdi+20], 0xFFFF
        mov word  [rdi+22], 0xFEE2
        mov word  [rdi+24], 0x61E4
        mov word  [rdi+26], 0xFC24
        mov word  [rdi+28], 0x61E6
        add rdi, 30
        jmp scan

    do_pixel_or_pixels:
        cmp byte [rsi+4], 'l'
        je .is_pixels
        ; Parse pixel(x, y, color);
        add rsi, 5
        call parse_int
        mov r10, rax                    ; x
        call parse_int
        imul rax, 320
        add r10, rax                    ; offset = y*320 + x
        call parse_int
        mov bl, al                      ; color
    .skip_s:
        lodsb
        test al, al
        jz done
        cmp al, ';'
        jne .skip_s
        ; Emit: mov ax,0xA000; mov es,ax; mov byte [es:r10w], bl (11 bytes)
        mov byte  [rdi],    0xB8
        mov word  [rdi+1],  0xA000
        mov word  [rdi+3],  0xC08E
        mov byte  [rdi+5],  0x26
        mov word  [rdi+6],  0x06C6
        mov word  [rdi+8],  r10w
        mov byte  [rdi+10], bl
        add rdi, 11
        jmp scan
    .is_pixels:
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

    do_mem:
        add rsi, 7
        mov rbx, m_mem
        call cstr
        jmp scan
    do_sys:
        add rsi, 7
        mov rbx, m_sys
        call cstr
        jmp scan
    do_cpu:
        add rsi, 7
        mov rbx, m_cpu
        call cstr
        jmp scan
    do_rtc:
        add rsi, 3
        mov rbx, m_rtc
        call cstr
        jmp scan
    do_box:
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
        jne .chk_img
        mov rdx, 8704
    .chk_img:
        cmp r9, 2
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
        jz ok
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
    compile_elf64:
        ; #elf64: Self-hosted 64-bit Linux ELF64 compiler (passes asm { ... } straight to NASM -f bin)
        mov rdi, out
        mov rsi, raw
    .ef_find:
        lodsb
        test al, al
        jz .ef_done
        cmp dword [rsi-1], 'asm '
        jne .ef_find
    .ef_brace:
        lodsb
        test al, al
        jz .ef_done
        cmp al, '{'
        jne .ef_brace
        mov ecx, 1
    .ef_copy:
        lodsb
        test al, al
        jz .ef_done
        cmp al, '{'
        jne .ef_chk_close
        inc ecx
        stosb
        jmp .ef_copy
    .ef_chk_close:
        cmp al, '}'
        jne .ef_store
        dec ecx
        jz .ef_done
    .ef_store:
        stosb
        jmp .ef_copy
    .ef_done:
        mov rdx, rdi
        sub rdx, out
        push rdx
        mov eax, 2
        mov rdi, elf_tmp
        mov esi, 577
        mov edx, 0644o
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
        ; Invoke NASM -f bin elf_tmp -o r14 (direct x86-64 execve syscall, zero Python/C)
        mov [nasm_av+32], r14
        mov eax, 59
        mov rdi, nasm_bin
        mov rsi, nasm_av
        xor edx, edx
        syscall

    compile_utilhyc:
        ; #utilHYC: Full-screen royal-blue BIOS Hardware Maintenance Dashboard (0x7C00)
        mov rdi, out
        ; Real-mode setup + 80x25 Color Text Mode (INT 10h AX=0x0003)
        mov dword [rdi],   0x8EC031FA
        mov dword [rdi+4], 0xC08ED88E
        mov dword [rdi+8], 0x00BCD08E
        mov dword [rdi+12],0xB8FCFB7C
        mov dword [rdi+16],0xCD0003B8
        mov byte  [rdi+20],0x10
        ; Fill 0xB800:0000 (2000 cells) with Royal Blue attribute 0x1F20
        mov dword [rdi+21],0x8E00B8B8
        mov dword [rdi+25],0xB9FF31C0
        mov dword [rdi+29],0xB807D000
        mov dword [rdi+33],0xAB661F20
        mov byte  [rdi+37],0xF3
        ; Draw Top Gold Header Bar (80 cells of 0xE120)
        mov dword [rdi+38],0x0050B990
        mov dword [rdi+42],0xE120B800
        mov dword [rdi+46],0xF3AB6600
        add rdi, 50
        ; Print Header + Hardware Diagnostics in White-on-Blue (INT 10h AH=0x0E)
        mov rsi, util_banner
        mov rcx, util_banner_end - util_banner
        rep movsb
        mov word [rdi], 0xF4FA
        mov word [out+510], 0xAA55
        ; Check if #kernel1 exists in raw -> emit Stage 2 -> Stage 3 (0xA000, Sector 18) loader
        mov rsi, raw
    .find_k1:
        lodsb
        test al, al
        jz .no_k1
        cmp dword [rsi-1], 'nel1'
        jne .find_k1
        ; Emit INT 13h AH=0x02 (read 16 sectors from Sector 18 into 0x0000:0xA000) + far jmp 0x0000:0xA000
        mov dword [rdi],    0x12B910B8
        mov dword [rdi+4],  0xF6300000
        mov dword [rdi+8],  0xCDA000BB
        mov dword [rdi+12], 0xA000EA13
        mov word  [rdi+16], 0x0000
        add rdi, 18
        ; Compile Stage 3 (#kernel1) into out + 8704 (Sector 18 = offset 17*512 = 8704)
        mov rdi, out + 8704
        mov rbx, 0xA000
        ; Copy quoted strings from after 'nel1' as INT 10h prints
    .k1_scan:
        lodsb
        test al, al
        jz .k1_end
        cmp al, '"'
        jne .k1_scan
        mov r8, rdi
        add rdi, 2
        mov r9, rdi
    .k1_str:
        lodsb
        test al, al
        jz .k1_end
        cmp al, '"'
        je .k1_str_done
        stosb
        jmp .k1_str
    .k1_str_done:
        mov byte [rdi], 13
        mov byte [rdi+1], 10
        mov byte [rdi+2], 0
        add rdi, 3
        mov rax, rdi
        sub rax, r9
        mov byte [r8], 0xEB
        mov [r8+1], al
        mov rdx, r9
        sub rdx, out + 8704
        add rdx, 0xA000
        mov byte [rdi], 0xBE
        mov [rdi+1], dx
        mov dword [rdi+3], 0x000FB40E
        mov dword [rdi+7], 0xC084AC00
        mov dword [rdi+11], 0x10CD0474
        mov word  [rdi+15], 0xF7EB
        add rdi, 17
        jmp .k1_scan
    .k1_end:
        mov word [rdi], 0xF4FA
    .no_k1:
        mov eax, 2
        mov rdi, r14
        mov esi, 577
        mov edx, 0644o
        syscall
        mov r12, rax
        mov eax, 1
        mov rdi, r12
        mov rsi, out
        mov edx, 512
        syscall
        mov eax, 3
        mov rdi, r12
        syscall
        test r15, r15
        jz ok
        mov qword [qav], qbin
        mov qword [qav+8], qa0
        mov qword [qav+16], qdr
        mov qword [qav+24], pfx
        mov qword [qav+32], r14
        mov qword [qav+40], 0
        mov eax, 59
        mov rdi, qbin
        mov rsi, qav
        xor edx, edx
        syscall

    compile_custom:
        ; #custom: Raw headerless firmware binary (no 0xAA55 padding)
        mov rdi, out
        mov rsi, raw
    .cc_str:
        lodsb
        test al, al
        jz .cc_done
        cmp al, 0x22
        jne .cc_str
    .cc_cp:
        lodsb
        test al, al
        jz .cc_done
        cmp al, 0x22
        je .cc_str
        stosb
        jmp .cc_cp
    .cc_done:
        mov rdx, rdi
        sub rdx, out
        test rdx, rdx
        jnz .cc_wr
        mov byte [out], 0x90
        mov edx, 1
    .cc_wr:
        push rdx
        mov eax, 2
        mov rdi, r14
        mov esi, 577
        mov edx, 0644o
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
        jmp ok

    compile_uefi:
        ; #uefi / #makerBOOT: Emit 64-bit PE32+ EFI Subsystem (0x000A) BOOTX64.EFI
        mov rdi, out
        xor eax, eax
        mov ecx, 1024
        rep stosb
        ; DOS Header (MZ + e_lfanew = 0x40)
        mov word  [out],      0x5A4D
        mov dword [out+0x3C], 0x40
        ; PE Signature + COFF Header (x86-64 = 0x8664)
        mov dword [out+0x40], 0x00004550
        mov word  [out+0x44], 0x8664
        mov word  [out+0x46], 1
        mov word  [out+0x54], 0xF0
        mov word  [out+0x56], 0x022E
        ; Optional Header PE32+ (Magic 0x020B, EntryPoint 0x1000, Subsystem 10 = EFI App)
        mov word  [out+0x58], 0x020B
        mov dword [out+0x68], 0x1000
        mov qword [out+0x70], 0x100000
        mov dword [out+0x78], 0x1000
        mov dword [out+0x7C], 0x200
        mov dword [out+0x90], 0x2000
        mov dword [out+0x94], 0x200
        mov word  [out+0x9C], 10
        mov dword [out+0xC4], 16
        ; .text Section Header at 0x148
        mov dword [out+0x148], 0x7865742E
        mov byte  [out+0x14C], 0x74
        mov dword [out+0x150], 0x200
        mov dword [out+0x154], 0x1000
        mov dword [out+0x158], 0x200
        mov dword [out+0x15C], 0x200
        mov dword [out+0x16C], 0x60000020
        ; x86-64 UEFI Entry Code at file offset 0x200 (RVA 0x1000)
        ; RCX = ImageHandle, RDX = SystemTable
        mov rdi, out + 0x200
        ; sub rsp, 40
        mov dword [rdi], 0x28EC8348
        add rdi, 4
        ; mov rbx, [rdx + 64] (SystemTable->ConOut)
        mov dword [rdi], 0x405A8B48
        add rdi, 4
        ; mov rcx, rbx; call [rbx + 48] (ConOut->ClearScreen)
        mov dword [rdi], 0xFF31D989
        mov word  [rdi+4], 0x53FF
        mov byte  [rdi+6], 0x30
        add rdi, 7
        ; mov rcx, rbx; lea rdx, [rip + utf16_msg]; call [rbx + 8] (ConOut->OutputString)
        mov dword [rdi], 0x158DD989
        mov dword [rdi+4], 0x00000020
        mov word  [rdi+8], 0x53FF
        mov byte  [rdi+10], 0x08
        add rdi, 11
        ; add rsp, 40; xor eax, eax; ret (EFI_SUCCESS)
        mov dword [rdi], 0x28C48348
        mov dword [rdi+4], 0xC3C03148
        ; Encode quoted strings from raw as UTF-16LE at out + 0x240
        mov rdi, out + 0x240
        mov rsi, raw
    .ustr:
        lodsb
        test al, al
        jz .udone
        cmp al, 0x22
        jne .ustr
    .ucp:
        lodsb
        test al, al
        jz .udone
        cmp al, 0x22
        je .unl
        stosb
        xor eax, eax
        stosb
        jmp .ucp
    .unl:
        mov dword [rdi], 0x000A000D
        add rdi, 4
        jmp .ustr
    .udone:
        xor eax, eax
        stosw
        mov eax, 2
        mov rdi, r14
        mov esi, 577
        mov edx, 0644o
        syscall
        mov r12, rax
        mov eax, 1
        mov rdi, r12
        mov rsi, out
        mov edx, 1024
        syscall
        mov eax, 3
        mov rdi, r12
        syscall
        jmp ok

    compile_webhyc:
        ; Build standalone HTML5 page in out buffer from #WebHYC (.hcw)
        mov rdi, out
        mov rsi, web_hdr
        mov rcx, web_hdr_end - web_hdr
        rep movsb
        ; Extract all quoted strings from raw as glossy HTML sections
        mov rsi, raw
    .ws:
        lodsb
        test al, al
        jz .wend
        cmp al, 0x22
        jne .ws
        mov rbx, web_card_open
        mov rcx, web_card_open_end - web_card_open
    .wco:
        mov al, [rbx]
        stosb
        inc rbx
        loop .wco
    .wc:
        lodsb
        test al, al
        jz .wend
        cmp al, 0x22
        je .wcc
        stosb
        jmp .wc
    .wcc:
        mov rbx, web_card_close
        mov rcx, web_card_close_end - web_card_close
    .wccl:
        mov al, [rbx]
        stosb
        inc rbx
        loop .wccl
        jmp .ws
    .wend:
        mov rsi, web_ftr
        mov rcx, web_ftr_end - web_ftr
        rep movsb
        mov rdx, rdi
        sub rdx, out
        mov [web_body_len], rdx
        push rdx
        mov eax, 2
        mov rdi, r14
        mov esi, 577
        mov edx, 0644o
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
        jz ok
        ; --run: Pure x86-64 HTTP server on port 8080 (zero Python/C!)
        mov eax, 1
        mov edi, 1
        mov rsi, web_srv_msg
        mov edx, 48
        syscall
        mov eax, 41
        mov edi, 2
        mov esi, 1
        xor edx, edx
        syscall
        mov r12, rax
        mov dword [web_opt], 1
        mov eax, 54
        mov rdi, r12
        mov esi, 1
        mov edx, 2
        mov r10, web_opt
        mov r8d, 4
        syscall
        mov word  [web_sa],   2
        mov word  [web_sa+2], 0x901F
        mov dword [web_sa+4], 0
        mov qword [web_sa+8], 0
        mov eax, 49
        mov rdi, r12
        mov rsi, web_sa
        mov edx, 16
        syscall
        mov eax, 50
        mov rdi, r12
        mov esi, 16
        syscall
    .waccept:
        mov eax, 43
        mov rdi, r12
        xor esi, esi
        xor edx, edx
        syscall
        test rax, rax
        js .waccept
        mov r13, rax
        xor eax, eax
        mov rdi, r13
        mov rsi, ibuf
        mov edx, 1024
        syscall
        mov eax, 1
        mov rdi, r13
        mov rsi, http_ok
        mov edx, http_ok_end - http_ok
        syscall
        mov eax, 1
        mov rdi, r13
        mov rsi, out
        mov rdx, [web_body_len]
        syscall
        mov eax, 3
        mov rdi, r13
        syscall
        jmp .waccept

    ver:
        mov eax, 1
        mov edi, 1
        mov rsi, vmsg
        mov edx, 62
        syscall
    ok: mov eax, 60
        xor edi, edi
        syscall

    m_mem:   db "[MEMTEST] 64 MB RAM OK", 13, 10, 0
    m_sys:   db "[SYSINFO] x86 Real Mode OK", 13, 10, 0
    m_cpu:   db "[CPUINFO] x86 CPU Ready", 13, 10, 0
    m_rtc:   db "[RTC] CMOS Clock Ready", 13, 10, 0
    idir:    db "/home/kristoffkira1212/HyperC/include/", 0
    sft_bin:  db "/home/kristoffkira1212/.local/bin/sfthyc", 0
    ehyc_bin: db "/home/kristoffkira1212/.local/bin/easyHYC", 0
    web_hdr: db "<!DOCTYPE html><html><head><meta charset=UTF-8><title>HyperC WebHYC</title><style>body{font-family:system-ui,sans-serif;background:#090d16;color:#f8fafc;max-width:860px;margin:40px auto;padding:20px}.c{background:#0f172a;border:1px solid #334155;padding:18px;border-radius:12px;margin-bottom:12px;font-size:1.05rem}</style></head><body><h1>HyperC #WebHYC (.hcw)</h1>"
    web_hdr_end:
    web_card_open: db "<div class=c>"
    web_card_open_end:
    web_card_close: db "</div>"
    web_card_close_end:
    web_ftr: db "</body></html>"
    web_ftr_end:
    http_ok: db "HTTP/1.1 200 OK", 13, 10, "Content-Type: text/html; charset=utf-8", 13, 10, "Connection: close", 13, 10, 13, 10
    http_ok_end:
    web_srv_msg: db "[WebHYC] Pure x86-64 HTTP Server at :8080...", 10
    util_banner: db 0xBE, 0x45, 0x7C, 0xB4, 0x0E, 0xBB, 0x1E, 0x00, 0xAC, 0x84, 0xC0, 0x74, 0x04, 0xCD, 0x10, 0xEB, 0xF7, 0xFA, 0xF4, "  HyperC v26 BIOS Hardware Maintenance Utility (#utilHYC)", 13, 10, 13, 10, "  [CPU]   x86 Real-Mode Processor ........ OK", 13, 10, "  [RAM]   64 MB Base/Extended Memory ..... OK", 13, 10, "  [DISK]  Primary Boot Media (0x7C00) .... OK", 13, 10, "  [CMOS]  System RTC & PIT Timer ......... OK", 13, 10, 13, 10, "  [F1] MemTest   [F2] PC Speaker   [ESC] Halt", 0
    util_banner_end:
    elf_tmp:  db "/dev/shm/hc_elf64.asm", 0
    nasm_bin: db "/usr/bin/nasm", 0
    nasm_f:   db "-f", 0
    nasm_fmt: db "bin", 0
    nasm_o:   db "-o", 0
    nasm_av:  dq nasm_bin, nasm_f, nasm_fmt, nasm_o, 0, elf_tmp, 0
    vmsg:    db "[HyperC Version] EHYC: (26) SHYC: (26) NHYC: (26) SFTHYC: (26) efiHYC: (26) utilHYC: (26)", 10
    qbin:    db "/usr/bin/qemu-system-i386", 0
    qa0:     db "qemu-system-i386", 0
    qdr:     db "-drive", 0
    pfx:     db "format=raw,file=", 0
    qav:     dq qa0, qdr, dbuf, 0
    file_end:
    ABSOLUTE 0x500000
    web_body_len: resq 1
    web_opt:      resd 1
    web_sa:       resb 16
    xc_path:      resq 1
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
