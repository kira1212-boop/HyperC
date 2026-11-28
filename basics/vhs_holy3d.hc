#include <hymn.h>

U0 Main {
    asm {
        cli
        xor ax, ax
        mov ds, ax
        mov es, ax
        mov ss, ax
        mov sp, 0x7B00
        sti
        cld

        mov ax, 0x0013
        int 0x10

    .frame:
        ; 1. Advance Sacred PC Speaker Hymn (Non-Blocking)
        call UpdateHymn

        ; 2. Clear Backbuffer (0x7000) to Deep Midnight Temple Blue
        mov ax, 0x7000
        mov es, ax
        xor di, di
        mov cx, 16000
        mov eax, 0x01010101
        rep stosd

        ; 3. Draw Hyper X OS Emblem (4 Splits + Central Vertical Line) at Top-Left
        mov di, 4498
        mov dx, 14
    .hx_top:
        mov dword [es:di], 0x0B0B0B0B
        mov dword [es:di+4], 0x0B0B0B0B
        mov word  [es:di+11], 0x0F0F
        mov dword [es:di+16], 0x0E0E0E0E
        mov dword [es:di+20], 0x0E0E0E0E
        add di, 320
        dec dx
        jnz .hx_top

        add di, 960
        mov dx, 14
    .hx_bot:
        mov dword [es:di], 0x0E0E0E0E
        mov dword [es:di+4], 0x0E0E0E0E
        mov word  [es:di+11], 0x0F0F
        mov dword [es:di+16], 0x0B0B0B0B
        mov dword [es:di+20], 0x0B0B0B0B
        add di, 320
        dec dx
        jnz .hx_bot

        ; 4. Draw Rotating 3D Sacred Golden Cross
        mov word [py], -46
    .v_loop:
        mov word [px], -4
    .vx_loop:
        mov word [pz], -4
        mov byte [col], 6
        call plot_3d
        mov word [pz], 0
        mov byte [col], 14
        call plot_3d
        mov word [pz], 4
        mov byte [col], 15
        call plot_3d
        add word [px], 2
        cmp word [px], 4
        jle .vx_loop

        add word [py], 2
        cmp word [py], 46
        jle .v_loop

        mov word [py], -20
    .hy_loop:
        mov word [px], -32
    .hx_loop:
        mov word [pz], -4
        mov byte [col], 6
        call plot_3d
        mov word [pz], 0
        mov byte [col], 14
        call plot_3d
        mov word [pz], 4
        mov byte [col], 15
        call plot_3d
        add word [px], 2
        cmp word [px], 32
        jle .hx_loop

        add word [py], 2
        cmp word [py], -12
        jle .hy_loop

        ; 5. TempleOS Celestial Halo Ring
        mov cx, 32
    .halo_lp:
        push cx
        mov bx, cx
        shl bx, 1
        add bx, [ang]
        and bx, 63
        movsx ax, byte [cos64 + bx]
        imul ax, 3
        sar ax, 1
        mov [px], ax
        movsx ax, byte [sin64 + bx]
        imul ax, 3
        sar ax, 1
        sub ax, 10
        mov [py], ax
        mov word [pz], 0
        mov byte [col], 11
        call plot_3d
        pop cx
        loop .halo_lp

        ; 6. VHS Scanlines & Rolling Tracking Static Band
        xor di, di
        mov dx, 100
    .scanline:
        mov cx, 320
    .sl_px:
        and byte [es:di], 0x07
        inc di
        loop .sl_px
        add di, 320
        dec dx
        jnz .scanline

        mov ax, [vhs_y]
        imul di, ax, 320
        mov cx, 640
    .vhs_noise:
        mov ax, [seed]
        imul ax, 25173
        add ax, 13849
        mov [seed], ax
        and al, 0x0F
        xor [es:di], al
        inc di
        loop .vhs_noise

        add word [vhs_y], 2
        cmp word [vhs_y], 196
        jl .vsync
        mov word [vhs_y], 0

    .vsync:
        mov dx, 0x03DA
    .vs1:
        in al, dx
        test al, 8
        jnz .vs1
    .vs2:
        in al, dx
        test al, 8
        jz .vs2

        ; Flip Backbuffer -> VGA Screen
        push ds
        mov ax, 0x7000
        mov ds, ax
        mov ax, 0xA000
        mov es, ax
        xor si, si
        xor di, di
        mov cx, 16000
        rep movsd
        pop ds

        ; Check ESC to mute speaker & reboot
        mov ah, 0x01
        int 0x16
        jz .next_f
        xor ah, ah
        int 0x16
        cmp al, 27
        jne .next_f
        call StopHymn
        int 0x19

    .next_f:
        inc word [ang]
        jmp .frame

    plot_3d:
        mov bx, [ang]
        and bx, 63
        movsx si, byte [sin64 + bx]
        movsx di, byte [cos64 + bx]

        mov ax, [px]
        imul di
        mov cx, ax
        mov ax, [pz]
        imul si
        sub cx, ax
        sar cx, 5

        mov ax, [px]
        imul si
        mov bp, ax
        mov ax, [pz]
        imul di
        add bp, ax
        sar bp, 5
        add bp, 100
        cmp bp, 16
        jle .p_end

        mov ax, cx
        imul ax, 110
        cwd
        idiv bp
        add ax, 160
        cmp ax, 1;   jl .p_end
        cmp ax, 317; jg .p_end
        mov bx, ax

        mov ax, [py]
        imul ax, 110
        cwd
        idiv bp
        add ax, 100
        cmp ax, 1;   jl .p_end
        cmp ax, 197; jg .p_end

        imul di, ax, 320
        add di, bx
        mov al, [col]
        mov [es:di], al
        mov [es:di+1], al
        mov [es:di+320], al
        mov [es:di+321], al
    .p_end:
        ret

    ang:   dw 0
    vhs_y: dw 0
    seed:  dw 0xACE1
    px:    dw 0
    py:    dw 0
    pz:    dw 0
    col:   db 14

    sin64: db 0,3,6,9,12,15,18,21,24,26,28,30,31,32,32,32
           db 32,32,31,30,28,26,24,21,18,15,12,9,6,3,0,-3
           db -6,-9,-12,-15,-18,-21,-24,-26,-28,-30,-31,-32,-32,-32,-32,-31
           db -30,-28,-26,-24,-21,-18,-15,-12,-9,-6,-3,0,3,6,9,12

    cos64: db 32,32,32,31,30,28,26,24,21,18,15,12,9,6,3,0
           db -3,-6,-9,-12,-15,-18,-21,-24,-26,-28,-30,-31,-32,-32,-32,-32
           db -31,-30,-28,-26,-24,-21,-18,-15,-12,-9,-6,-3,0,3,6,9
           db 12,15,18,21,24,26,28,30,31,32,32,32,32,31,30,28
    }
}
