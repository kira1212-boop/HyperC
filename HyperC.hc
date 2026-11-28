// Self-Hosting 64-Bit HyperC Compiler -> Emits 16-Bit Bare-Metal .hcp Binaries
// Usage: hypc [-xc header.hch] -c file.hc -o file.hcp

@mode 64

U0 Main {
    asm {
        mov rax, [rsp]
        cmp rax, 3
        jl .usage

        ; Parse CLI arguments (-c <in.hc>, -o <out.hcp>, -xc <hdr.hch>)
        mov r12, 0                ; r12 = input .hc path
        mov r13, 0                ; r13 = output .hcp path
        mov rbx, 1                ; arg index
    .arg_lp:
        cmp rbx, [rsp]
        jge .args_done
        mov rsi, [rsp + rbx*8 + 8]
        cmp word [rsi], 0x632D    ; "-c"
        jne .chk_o
        inc rbx
        mov r12, [rsp + rbx*8 + 8]
        inc rbx
        jmp .arg_lp
    .chk_o:
        cmp word [rsi], 0x6F2D    ; "-o"
        jne .skip_arg
        inc rbx
        mov r13, [rsp + rbx*8 + 8]
        inc rbx
        jmp .arg_lp
    .skip_arg:
        inc rbx
        jmp .arg_lp

    .args_done:
        test r12, r12
        jz .usage
        test r13, r13
        jz .usage

        ; Allocate 1MB RAM buffer via mmap
        mov rax, 9
        xor rdi, rdi
        mov rsi, 1048576
        mov rdx, 3
        mov r10, 0x22
        mov r8, -1
        xor r9, r9
        syscall
        mov r14, rax              ; r14 = src buffer
        mov r15, rax
        add r15, 524288           ; r15 = 16-bit machine code buffer

        ; Open & read input .hc file
        mov rax, 2
        mov rdi, r12
        xor rsi, rsi
        xor rdx, rdx
        syscall
        test rax, rax
        js .err
        mov rbx, rax

        xor rax, rax
        mov rdi, rbx
        mov rsi, r14
        mov rdx, 520000
        syscall
        mov byte [r14 + rax], 0

        mov rax, 3
        mov rdi, rbx
        syscall

        ; Emit 16-bit Real Mode segment setup: cli; xor ax,ax; mov ds,ax; mov es,ax; mov ss,ax; mov sp,0x7B00; sti
        mov rdi, r15
        mov dword [rdi], 0x8EC031FA
        mov dword [rdi+4], 0x8EC08ED8
        mov dword [rdi+8], 0x7B00BCD0
        mov byte  [rdi+12], 0xFB
        add rdi, 13

        mov rsi, r14
    .scan:
        lodsb
        test al, al
        jz .finish
        cmp al, ' '; je .scan
        cmp al, 10;  je .scan
        cmp al, 13;  je .scan
        cmp al, '#'; je .skip_line
        cmp al, '/'; je .skip_line
        cmp al, 'U'; je .skip_line
        cmp al, '}'; je .scan

        ; 1. String literal: "Hello, World!";
        cmp al, '"'
        je .emit_str

        ; 2. cls;
        cmp dword [rsi-1], 0x3B736C63     ; "cls;"
        jne .chk_vga
        mov dword [rdi], 0xCD0003B8
        mov byte  [rdi+4], 0x10
        add rdi, 5
        jmp .skip_line

    .chk_vga:
        ; 3. vga;
        cmp dword [rsi-1], 0x3B616776     ; "vga;"
        jne .chk_beep
        mov dword [rdi], 0xCD0013B8
        mov dword [rdi+4], 0xA000B810
        mov word  [rdi+8], 0xC08E
        add rdi, 10
        jmp .skip_line

    .chk_beep:
        ; 4. beep;
        cmp dword [rsi-1], 0x70656562     ; "beep"
        jne .skip_line
        mov dword [rdi], 0x43E6B6B0
        mov dword [rdi+4], 0xE605D4B8
        mov dword [rdi+8], 0xE6E08842
        mov dword [rdi+12], 0x0C61E442
        mov dword [rdi+16], 0xB961E603
        mov dword [rdi+20], 0xFEE2FFFF
        mov dword [rdi+24], 0x61E6FC24
        add rdi, 28

    .skip_line:
        lodsb
        test al, al
        jz .finish
        cmp al, 10
        jne .skip_line
        jmp .scan

    .emit_str:
        mov byte [rdi], 0xEB              ; JMP short over string bytes
        mov rbx, rdi
        add rdi, 2
        mov rdx, rdi
    .str_cp:
        lodsb
        test al, al
        jz .str_done
        cmp al, '"'
        je .str_done
        stosb
        jmp .str_cp
    .str_done:
        mov word [rdi], 0x0A0D            ; CR + LF
        mov byte [rdi+2], 0
        add rdi, 3
        mov rcx, rdi
        sub rcx, rdx
        mov [rbx+1], cl

        ; Runtime address = 0x7C00 + (rdx - r15)
        mov rax, rdx
        sub rax, r15
        add rax, 0x7C00

        ; mov si, addr; mov ah, 0x0E; lodsb; test al,al; jz +4; int 0x10; jmp -7
        mov byte [rdi], 0xBE
        mov [rdi+1], ax
        mov dword [rdi+3], 0x84AC0EB4
        mov dword [rdi+7], 0xCD0474C0
        mov dword [rdi+11], 0x00F7EB10
        add rdi, 14
        jmp .skip_line

    .finish:
        ; Emit safe halt: cli; hlt; jmp -3
        mov dword [rdi], 0xFDEBF4FA
        add rdi, 4

        ; Pad to 510 bytes + 0xAA55 boot signature
        mov rcx, r15
        add rcx, 510
        sub rcx, rdi
        jle .sig
        xor al, al
        rep stosb
    .sig:
        mov word [r15 + 510], 0xAA55

        ; Write 512-byte .hcp binary to r13
        mov rax, 2
        mov rdi, r13
        mov rsi, 0x241
        mov rdx, 0x1ED
        syscall
        mov rbx, rax

        mov rax, 1
        mov rdi, rbx
        mov rsi, r15
        mov rdx, 512
        syscall

        mov rax, 3
        mov rdi, rbx
        syscall

        mov rax, 60
        xor rdi, rdi
        syscall

    .usage:
        mov rax, 1; mov rdi, 1; mov rsi, u_msg; mov rdx, 35; syscall
        mov rax, 60; mov rdi, 1; syscall
    .err:
        mov rax, 60; mov rdi, 2; syscall

    u_msg: db "Usage: hypc -c file.hc -o file.hcp", 10, 0
    }
}
