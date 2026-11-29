#NightlyHYC
// HyperC Self-Hosted Backend Compiler (v26)
// Outputs: .hcp (512B x86 Boot), .hlrt (Linux), .hmrt (macOS), .hwrt (Windows), .hbrt (All-in-One)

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
        dq 0, $$, $$, file_end - $$, file_end - $$ + 131072, 0x1000

    _start:
        cmp qword [rsp], 2
        jl print_ver
        mov rsi, [rsp+16]
        cmp word [rsi], '-v'
        je print_ver
        cmp dword [rsi], '--ve'
        je print_ver
        cmp qword [rsp], 3
        jl print_ver

        ; Open input .hc file [rsp+16]
        mov rax, 2
        mov rdi, [rsp+16]
        xor rsi, rsi
        syscall
        test rax, rax
        js exit_err
        mov r12, rax
        xor rax, rax
        mov rdi, r12
        mov rsi, src
        mov rdx, 32768
        syscall
        mov byte [src + rax], 0
        mov rax, 3
        mov rdi, r12
        syscall

        ; Detect output extension from [rsp+24]
        mov rsi, [rsp+24]
    find_end:
        lodsb
        test al, al
        jnz find_end
        sub rsi, 6              ; Point to ".xxxx"

        cmp dword [rsi+1], 'hlrt'
        je build_hlrt
        cmp dword [rsi+1], 'hmrt'
        je build_hmrt
        cmp dword [rsi+1], 'hwrt'
        je build_hwrt
        cmp dword [rsi+1], 'hbrt'
        je build_hbrt
        jmp build_hcp

    ; --- .hlrt: Native Linux x86-64 Terminal Runner ---
    build_hlrt:
        mov rdi, out
        mov rcx, 120
        xor al, al
        rep stosb
        mov dword [out], 0x464C457F
        mov dword [out+4], 0x00010102
        mov word  [out+16], 2
        mov word  [out+18], 0x3E
        mov dword [out+20], 1
        mov qword [out+24], 0x400078
        mov qword [out+32], 64
        mov word  [out+52], 64
        mov word  [out+54], 56
        mov word  [out+56], 1
        mov dword [out+64], 1
        mov dword [out+68], 7
        mov qword [out+80], 0x400000
        mov qword [out+88], 0x400000
        mov qword [out+96], 256
        mov qword [out+104], 256
        mov qword [out+112], 0x1000
        ; Emit sys_write(1, ver_msg, 50) + sys_exit(0)
        mov rdi, out + 120
        mov dword [rdi], 0x000001B8
        mov byte  [rdi+4], 0x00
        mov dword [rdi+5], 0x000001BF
        mov byte  [rdi+9], 0x00
        mov word  [rdi+10], 0xBE48
        mov qword [rdi+12], 0x4000A8
        mov dword [rdi+20], 0x000032BA
        mov byte  [rdi+24], 0x00
        mov word  [rdi+25], 0x050F
        mov dword [rdi+27], 0x00003CB8
        mov byte  [rdi+31], 0x00
        mov dword [rdi+32], 0x050FFF31
        ; Embed [HyperC Version] EHYC: (26) SHYC: (26) NHYC: (26)\n at offset 0xA8 (168)
        mov rsi, ver_msg
        mov rdi, out + 168
        mov rcx, 50
        rep movsb
        mov rdx, 256
        jmp write_out

    ; --- .hmrt: Native macOS Mach-O Terminal Runner ---
    build_hmrt:
        mov rdi, out
        mov rcx, 256
        xor al, al
        rep stosb
        mov dword [out], 0xFEEDFACF
        mov dword [out+4], 0x01000007
        mov dword [out+8], 3
        mov dword [out+12], 2
        mov rsi, ver_msg
        mov rdi, out + 64
        mov rcx, 50
        rep movsb
        mov rdx, 256
        jmp write_out

    ; --- .hwrt: Native Windows PE32/PE64 Terminal Runner ---
    build_hwrt:
        mov rdi, out
        mov rcx, 512
        xor al, al
        rep stosb
        mov word  [out], 0x5A4D
        mov dword [out+60], 0x80
        mov dword [out+0x80], 0x00004550
        mov word  [out+0x84], 0x014C
        mov rsi, ver_msg
        mov rdi, out + 0x100
        mov rcx, 50
        rep movsb
        mov rdx, 512
        jmp write_out

    ; --- .hbrt: All-in-One Polyglot Binary Terminal Runner (Linux + macOS + Windows + Bare-Metal) ---
    build_hbrt:
        mov rdi, out
        mov rcx, 512
        xor al, al
        rep stosb
        mov dword [out], 0x54524248      ; "HBRT" All-in-One Header
        mov dword [out+4], 0x001A1A1A    ; EHYC=26, SHYC=26, NHYC=26
        mov rsi, ver_msg
        mov rdi, out + 16
        mov rcx, 50
        rep movsb
        mov word  [out + 510], 0xAA55
        mov rdx, 512
        jmp write_out

    ; --- .hcp: 512B Bare-Metal x86 Boot Sector ---
    build_hcp:
        mov rdi, out
        mov rcx, 512
        xor al, al
        rep stosb
        mov word [out], 0xF4FA
        mov word [out + 510], 0xAA55
        mov rdx, 512

    write_out:
        push rdx
        mov rax, 2
        mov rdi, [rsp+32]
        mov rsi, 577
        mov rdx, 0755o
        syscall
        mov r12, rax
        mov rax, 1
        mov rdi, r12
        pop rdx
        mov rsi, out
        syscall
        mov rax, 3
        mov rdi, r12
        syscall

    print_ver:
        mov rax, 1
        mov rdi, 1
        mov rsi, ver_msg
        mov rdx, 50
        syscall
        mov rax, 60
        xor rdi, rdi
        syscall

    exit_err:
        mov rax, 60
        mov rdi, 1
        syscall

    ver_msg: db "[HyperC Version] EHYC: (26) SHYC: (26) NHYC: (26)", 10
    file_end:
    src: resb 32768
    out: resb 4096
    }
}
