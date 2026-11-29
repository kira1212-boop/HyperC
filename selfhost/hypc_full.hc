#NightlyHYC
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
        dq 0, $$, $$, file_end - $$, file_end - $$ + 65536, 0x1000
    _start:
        cmp qword [rsp], 3
        jl exit_err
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

        mov rsi, src
        mov rdi, out
        mov dword [rdi], 0x8EC031FA
        mov dword [rdi+4], 0xD08EC08E
        mov byte [rdi+8], 0xBC
        mov word [rdi+9], 0x7C00
        mov word [rdi+11], 0xFCFB
        add rdi, 13

    scan:
        lodsb
        test al, al
        jz finish
        cmp dword [rsi-1], 'cls;'
        je emit_cls
        cmp dword [rsi-1], 'vga;'
        je emit_vga
        cmp dword [rsi-1], 'box('
        je emit_box
        cmp dword [rsi-1], 'memt'
        je emit_mem
        cmp dword [rsi-1], 'sysi'
        je emit_sys
        cmp dword [rsi-1], 'cpui'
        je emit_cpu
        cmp dword [rsi-1], 'rebo'
        je emit_reb
        cmp dword [rsi-1], 'halt'
        je emit_hlt
        jmp scan

    emit_cls:
        add rsi, 3
        mov byte [rdi], 0xB8
        mov word [rdi+1], 0x0003
        mov word [rdi+3], 0x10CD
        add rdi, 5
        jmp scan
    emit_vga:
        add rsi, 3
        mov byte [rdi], 0xB8
        mov word [rdi+1], 0x0013
        mov word [rdi+3], 0x10CD
        add rdi, 5
        jmp scan
    emit_box:
        add rsi, 3
        mov byte [rdi], 0xB8
        mov word [rdi+1], 0xA000
        mov word [rdi+3], 0xC08E
        mov word [rdi+5], 0xFF31
        mov byte [rdi+7], 0xB9
        mov word [rdi+8], 64000
        mov word [rdi+10], 0x09B0
        mov word [rdi+12], 0xAAF3
        add rdi, 14
        jmp scan
    emit_mem:
        add rsi, 7
        int3
        nop
        jmp scan
    emit_sys:
        add rsi, 7
        nop
        jmp scan
    emit_cpu:
        add rsi, 7
        nop
        jmp scan
    emit_reb:
        add rsi, 6
        mov byte [rdi], 0xEA
        mov word [rdi+1], 0x0000
        mov word [rdi+3], 0xFFFF
        add rdi, 5
        jmp scan
    emit_hlt:
        add rsi, 4
        mov word [rdi], 0xF4FA
        add rdi, 2
        jmp scan

    finish:
        mov word [rdi], 0xF4FA
        mov word [out + 510], 0xAA55
        mov rax, 2
        mov rdi, [rsp+24]
        mov rsi, 577
        mov rdx, 0644o
        syscall
        mov r12, rax
        mov rax, 1
        mov rdi, r12
        mov rsi, out
        mov rdx, 512
        syscall
        mov rax, 1
        mov rdi, 1
        mov rsi, ok
        mov rdx, 35
        syscall
        mov rax, 60
        xor rdi, rdi
        syscall
    exit_err:
        mov rax, 60
        mov rdi, 1
        syscall
    ok: db "[hypc-native] Compiled 512B .hcp!", 10
    file_end:
    src: resb 32768
    out: resb 512
    }
}
