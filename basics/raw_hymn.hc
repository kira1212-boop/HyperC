#bootloader

U0 Main {
    asm {
        cli
        xor ax, ax
        mov ds, ax
        mov es, ax
        mov ss, ax
        mov sp, 0x7C00
        sti

        mov ax, 0x0013
        int 0x10

    .restart_song:
        mov si, melody

    .next_note:
        lodsw                     ; Load 16-bit PIT frequency divisor
        test ax, ax
        jz .restart_song          ; Loop song when 0 reached

        ; 1. Program Intel 8253/8254 PIT Channel 2 (Port 0x43 & 0x42)
        push ax
        mov al, 0xB6              ; Channel 2, lobyte/hibyte, square wave mode 3
        out 0x43, al
        pop ax
        out 0x42, al              ; Low byte of frequency divisor
        mov al, ah
        out 0x42, al              ; High byte of frequency divisor

        ; 2. Turn PC Speaker Gate ON (Port 0x61 bits 0 & 1)
        in al, 0x61
        or al, 0x03
        out 0x61, al

        ; Visual pulse on VGA screen synced to the beep
        mov ax, 0xA000
        mov es, ax
        xor di, di
        mov cx, 32000
        mov al, [col]
        mov ah, al
        rep stosw
        inc byte [col]
        and byte [col], 0x0F

        ; 3. Hold note for ~220ms (BIOS int 0x15, ah=0x86)
        mov cx, 0x0003
        mov dx, 0x5B60
        mov ah, 0x86
        int 0x15

        ; 4. Turn PC Speaker Gate OFF (brief clean gap between notes)
        in al, 0x61
        and al, 0xFC
        out 0x61, al

        mov cx, 0x0000
        mov dx, 0x9C40
        mov ah, 0x86
        int 0x15

        jmp .next_note

    col: db 1
    ; Sacred Hymn Arpeggio (PIT Divisors = 1193180 / Frequency_Hz)
    ; C5 (2280), E5 (1809), G5 (1521), C6 (1140), B5 (1207), G5 (1521), E5 (1809), D5 (2031)
    melody: dw 2280, 1809, 1521, 1140, 1207, 1521, 1809, 2031, 2280, 1521, 1140, 0
    }
}
